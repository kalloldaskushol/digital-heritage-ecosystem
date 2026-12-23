import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/account_repository.dart';
import '../../data/contribution_repository.dart';
import '../../l10n/heritage_localizations.dart';
import 'private_audio_controls.dart';
import 'private_video_controls.dart';
import 'approval_certificate_panel.dart';
import '../../data/approval_certificate_repository.dart';
import '../shared/app_chrome.dart' show ContentWidth;
import 'workspace_widgets.dart';

String contributionFeedback(
  Object error,
) => switch (error is ContributionFailure ? error.code : '') {
  'SESSION_REQUIRED' =>
    'Sign in to save or submit to your account. Your offline draft stays on this device.',
  'ACCOUNT_UNAVAILABLE' =>
    'Account access could not be confirmed. Please sign in again or contact the pilot administrator.',
  'NOT_FOUND' =>
    'This contribution is unavailable or does not belong to your account.',
  'VERSION_CONFLICT' =>
    'This contribution changed elsewhere. Reopen it from My Submissions before saving again. Your edits remain here.',
  'INVALID_TRANSITION' =>
    'This contribution cannot be edited or submitted in its current state.',
  'REQUIRED_FIELDS' =>
    'Add a title, description, place type and enabled pilot location before submitting.',
  'INVALID_GEOGRAPHY' =>
    'Choose an enabled pilot location before submitting. Other locations can be saved offline.',
  'MEDIA_LIMIT' =>
    'A maximum of three private evidence items can be attached to a draft.',
  'MEDIA_ACCOUNT_BUDGET' =>
    'This account reached the pilot upload allocation limit. Contact the pilot administrator.',
  'UPLOAD_EXPIRED' =>
    'This upload reservation expired or the draft changed. Reopen the account draft and choose the file again.',
  'INVALID_FILE' || 'FILE_MISMATCH' =>
    'Choose a supported photo, audio or video file, up to 5 MiB, and complete its description and consent.',
  'UNCERTAIN' =>
    'The save result could not be confirmed. Retry the pending request before editing; it will use the same request key.',
  'INVALID_INPUT' => 'Check the contribution fields and try again.',
  _ =>
    'The contribution service is unavailable. Your local draft has not been removed.',
};

/// The identity gate has no cached account content. Children are keyed by owner.
class ContributionAccountGate extends ConsumerWidget {
  const ContributionAccountGate({
    required this.next,
    required this.builder,
    super.key,
  });
  final String next;
  final Widget Function(String owner) builder;
  @override
  Widget build(BuildContext context, WidgetRef ref) => ref
      .watch(accountIdentityProvider)
      .when(
        skipLoadingOnRefresh: true,
        loading: () => const WorkspaceCard(
          children: [WorkspaceCopy('Checking account connection…')],
        ),
        error: (_, _) => WorkspaceCard(
          children: [
            const WorkspaceCopy(
              'Account access could not be confirmed. Please sign in again or contact the pilot administrator.',
            ),
            TextButton(
              onPressed: () => ref.invalidate(accountIdentityProvider),
              child: const HeritageText('Retry account connection'),
            ),
          ],
        ),
        data: (identity) =>
            identity != null &&
                ref.read(contributionGatewayProvider)?.userId != identity.id
            ? const WorkspaceCard(
                children: [WorkspaceCopy('Checking account connection…')],
              )
            : identity == null
            ? WorkspaceCard(
                title: 'Sign in to view account contributions',
                description:
                    'Your offline draft stays on this device. Signing in does not upload it.',
                children: [
                  WorkspaceButton(
                    'Sign In / Register',
                    primary: true,
                    onPressed: () => context.push(
                      Uri(
                        path: '/auth',
                        queryParameters: {'next': next},
                      ).toString(),
                    ),
                  ),
                ],
              )
            : KeyedSubtree(
                key: ValueKey(identity.id),
                child: builder(identity.id),
              ),
      );
}

class ConnectedSubmissionsScreen extends ConsumerWidget {
  const ConnectedSubmissionsScreen({this.submissionId, super.key});
  final String? submissionId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final path = GoRouterState.of(context).uri.path;
    final title = submissionId != null
        ? 'Account Submission Status'
        : path == '/submission-status'
        ? 'Submission Status'
        : 'My Submissions';
    return CitizenScaffold(
      title: title,
      activePath: '/add',
      backPath: submissionId == null ? '/add' : '/my-submissions',
      children: [
        WorkspaceHero(
          title: title,
          eyebrow: 'Contributor workspace',
          description:
              'Account drafts and submissions are private to your signed-in account. Offline drafts remain separate.',
        ),
        ContributionAccountGate(
          next: submissionId == null
              ? path
              : '/submission-status?id=$submissionId',
          builder: (owner) => submissionId == null
              ? _AccountList(owner: owner)
              : _AccountDetail(owner: owner, id: submissionId!),
        ),
      ],
    );
  }
}

class _AccountList extends ConsumerStatefulWidget {
  const _AccountList({required this.owner});
  final String owner;
  @override
  ConsumerState<_AccountList> createState() => _AccountListState();
}

class _AccountListState extends ConsumerState<_AccountList> {
  final _cursors = <ContributionCursor?>[null];
  late Future<ContributionPage> _page;
  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _page = ref
        .read(contributionRepositoryProvider(widget.owner))
        .list(_cursors.last);
  }

  void _refresh() => setState(_load);
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      WorkspaceButton('Refresh contributions', onPressed: _refresh),
      FutureBuilder<ContributionPage>(
        future: _page,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const WorkspaceCopy('Loading account contributions…');
          }
          if (snapshot.hasError) {
            return WorkspaceCopy(contributionFeedback(snapshot.error!));
          }
          final page = snapshot.data!;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (page.items.isEmpty)
                ContentWidth(
                  maxWidth: 560,
                  child: WorkspaceCard(
                    title: 'Start your first submission',
                    description: 'Add a place, food, or tradition to begin.',
                    leading: const WorkspaceEmblem('archive', size: 48),
                    backgroundColor: const Color(0xFFFAF5EA),
                    center: true,
                    children: [
                      const SizedBox(height: 16),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 280),
                        child: WorkspaceButton(
                          'Add Heritage',
                          primary: true,
                          icon: 'arrow-right',
                          onPressed: () => context.push('/add'),
                        ),
                      ),
                    ],
                  ),
                ),
              for (final item in page.items)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: WorkspaceCard(
                    children: [
                      HeritageText(
                        item.submission.revision.state.label,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      LiteralContributionText(
                        item.submission.content.title,
                        heading: true,
                      ),
                      LiteralContributionText(item.submission.revision.id),
                      const SizedBox(height: 12),
                      WorkspaceButton(
                        'View Submission Status',
                        primary: true,
                        onPressed: () => context.push(
                          '/submission-status?id=${item.submission.revision.id}',
                        ),
                      ),
                      if (item.submission.revision.state.editable)
                        WorkspaceButton(
                          'Edit account draft',
                          onPressed: () => context.push(
                            '/add?submission=${item.submission.revision.id}',
                          ),
                        ),
                    ],
                  ),
                ),
              if (page.items.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: WorkspaceButton(
                    'Continue Editing',
                    onPressed: () => context.push('/add'),
                  ),
                ),
              if (_cursors.length > 1 || page.cursor != null)
                Row(
                  spacing: 12,
                  children: [
                    Expanded(
                      child: _cursors.length == 1
                          ? const SizedBox.shrink()
                          : WorkspaceButton(
                              'Previous contributions',
                              icon: 'arrow-left',
                              onPressed: () => setState(() {
                                _cursors.removeLast();
                                _load();
                              }),
                            ),
                    ),
                    Expanded(
                      child: page.cursor == null
                          ? const SizedBox.shrink()
                          : WorkspaceButton(
                              'Next contributions',
                              trailingIcon: 'arrow-right',
                              onPressed: () => setState(() {
                                _cursors.add(page.cursor);
                                _load();
                              }),
                            ),
                    ),
                  ],
                ),
            ],
          );
        },
      ),
    ],
  );
}

class _AccountDetail extends ConsumerStatefulWidget {
  const _AccountDetail({required this.owner, required this.id});
  final String owner, id;
  @override
  ConsumerState<_AccountDetail> createState() => _AccountDetailState();
}

class _AccountDetailState extends ConsumerState<_AccountDetail> {
  late Future<OwnSubmission> _item;
  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _item = ref
        .read(contributionRepositoryProvider(widget.owner))
        .read(widget.id);
  }

  @override
  Widget build(BuildContext context) => WorkspaceCard(
    children: [
      WorkspaceButton('Refresh status', onPressed: () => setState(_load)),
      FutureBuilder<OwnSubmission>(
        future: _item,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const WorkspaceCopy('Loading contribution…');
          }
          if (snapshot.hasError) {
            return WorkspaceCopy(contributionFeedback(snapshot.error!));
          }
          final item = snapshot.data!;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              HeritageText(
                item.revision.state.label,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              LiteralContributionText(item.content.title, heading: true),
              LiteralContributionText(item.revision.id),
              LiteralContributionText(item.content.description),
              LiteralContributionText(item.content.localArea),
              if (item.content.history.isNotEmpty)
                LiteralContributionText(item.content.history),
              WorkspaceNotice('Account Submission Status', switch (item
                  .revision
                  .state) {
                ContributionState.draft =>
                  'This account draft has not been submitted for review.',
                ContributionState.changesRequested =>
                  'Changes were requested. Edit your account draft and explicitly resubmit it for review.',
                ContributionState.approved =>
                  'Approved by an Admin. New approvals publish approved public fields; private evidence stays private. This is not official heritage verification.',
                ContributionState.rejected =>
                  'This contribution was not approved. Read any citizen-visible feedback below.',
                _ =>
                  'This contribution is waiting for or undergoing review. It is not verified or published.',
              }),
              const HeritageText(
                'Admin Feedback',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              if (item.citizenMessages.isEmpty)
                const WorkspaceCopy('No citizen-visible Admin feedback yet.'),
              for (final message in item.citizenMessages)
                LiteralContributionText(message),
              if (item.revision.state == ContributionState.approved &&
                  ref.watch(approvalCertificateRepositoryProvider) != null) ...[
                const SizedBox(height: 12),
                ApprovalCertificatePanel(
                  owner: widget.owner,
                  submissionId: widget.id,
                ),
                const SizedBox(height: 12),
              ],
              if (item.revision.state.editable)
                WorkspaceButton(
                  'Edit account draft',
                  primary: true,
                  onPressed: () =>
                      context.push('/add?submission=${item.revision.id}'),
                ),
              const HeritageText(
                'Private account evidence',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              AccountEvidenceList(
                owner: widget.owner,
                submissionId: widget.id,
                attachedIds: item.content.mediaIds,
              ),
            ],
          );
        },
      ),
    ],
  );
}

class LiteralContributionText extends StatelessWidget {
  const LiteralContributionText(this.text, {this.heading = false, super.key});
  final String text;
  final bool heading;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Text(
      text.isEmpty ? localize(context, 'Untitled draft') : text,
      style: TextStyle(
        fontSize: heading ? 21 : 13,
        height: 1.7,
        fontWeight: heading ? FontWeight.bold : FontWeight.normal,
      ),
    ),
  );
}

class AccountEvidenceList extends ConsumerStatefulWidget {
  const AccountEvidenceList({
    required this.owner,
    required this.submissionId,
    required this.attachedIds,
    this.onRemove,
    super.key,
  });
  final String owner, submissionId;
  final List<String> attachedIds;
  final ValueChanged<PrivateEvidence>? onRemove;
  @override
  ConsumerState<AccountEvidenceList> createState() =>
      _AccountEvidenceListState();
}

class _AccountEvidenceListState extends ConsumerState<AccountEvidenceList> {
  late Future<List<PrivateEvidence>> _items;
  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _items = ref
        .read(contributionRepositoryProvider(widget.owner))
        .evidence(widget.submissionId);
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<PrivateEvidence>>(
    future: _items,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const WorkspaceCopy('Loading private evidence…');
      }
      if (snapshot.hasError) {
        return Column(
          children: [
            WorkspaceCopy(contributionFeedback(snapshot.error!)),
            TextButton(
              onPressed: () => setState(_load),
              child: const HeritageText('Retry evidence details'),
            ),
          ],
        );
      }
      final items = snapshot.data!
          .where(
            (v) => widget.attachedIds.contains(v.id) || v.state == 'RESERVED',
          )
          .toList();
      if (items.isEmpty) {
        return const WorkspaceCopy(
          'No uploaded evidence is attached to this account contribution.',
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final media in items)
            _EvidenceCard(
              key: ValueKey('${media.id}:${media.version}'),
              owner: widget.owner,
              media: media,
              onRemove: widget.onRemove,
            ),
        ],
      );
    },
  );
}

class _EvidenceCard extends ConsumerStatefulWidget {
  const _EvidenceCard({
    required this.owner,
    required this.media,
    this.onRemove,
    super.key,
  });
  final String owner;
  final PrivateEvidence media;
  final ValueChanged<PrivateEvidence>? onRemove;
  @override
  ConsumerState<_EvidenceCard> createState() => _EvidenceCardState();
}

class _EvidenceCardState extends ConsumerState<_EvidenceCard> {
  Uint8List? _bytes;
  bool _loading = false;
  String? _error;
  Future<void> _open() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final bytes = await ref
          .read(contributionRepositoryProvider(widget.owner))
          .download(widget.media);
      if (mounted) setState(() => _bytes = bytes);
    } on Object catch (e) {
      if (mounted) setState(() => _error = contributionFeedback(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => WorkspaceCard(
    children: [
      LiteralContributionText(widget.media.name),
      LiteralContributionText(widget.media.description),
      if (widget.media.creator.isNotEmpty)
        LiteralContributionText(widget.media.creator),
      const WorkspaceCopy(
        'Private prototype evidence · Unverified · Rights review pending',
      ),
      if (widget.media.state == 'RESERVED')
        const WorkspaceCopy(
          'Unfinished upload. The selected file is not restored after reload. Remove this reservation before choosing a replacement.',
        )
      else if (_bytes == null)
        TextButton(
          onPressed: _loading ? null : _open,
          child: HeritageText(
            _loading ? 'Loading private file…' : 'Open private evidence',
          ),
        )
      else if (widget.media.mime.startsWith('image/'))
        Image.memory(
          _bytes!,
          height: 240,
          fit: BoxFit.contain,
          semanticLabel: widget.media.description,
          errorBuilder: (_, _, _) =>
              const WorkspaceCopy('The private file could not be displayed.'),
        )
      else if (widget.media.mime.startsWith('video/'))
        PrivateVideoControls(
          bytes: _bytes!,
          mime: widget.media.mime,
          description: widget.media.description,
        )
      else
        PrivateAudioControls(bytes: _bytes!, mime: widget.media.mime),
      if (_error != null) WorkspaceCopy(_error!),
      if (widget.onRemove != null)
        TextButton(
          onPressed: () => widget.onRemove!(widget.media),
          child: const HeritageText('Remove from account draft'),
        ),
    ],
  );
}
