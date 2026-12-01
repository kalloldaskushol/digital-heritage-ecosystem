import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/account_repository.dart';
import '../../data/connected_review_repository.dart';
import '../../data/contribution_repository.dart';
import '../../data/public_catalog_repository.dart';
import '../../l10n/heritage_localizations.dart';
import 'admin_widgets.dart';
import 'connected_review_widgets.dart';

class ConnectedSubmissionReviewScreen extends StatelessWidget {
  const ConnectedSubmissionReviewScreen({required this.id, super.key});
  final String id;
  @override
  Widget build(BuildContext context) => ConnectedReviewLayout(
    detail: true,
    child: ReviewAccess(
      next: GoRouterState.of(context).uri.toString(),
      builder: (actor) =>
          _ReviewDetail(key: ValueKey(id), id: id, actor: actor),
    ),
  );
}

class _ReviewDetail extends ConsumerStatefulWidget {
  const _ReviewDetail({required this.id, required this.actor, super.key});
  final String id;
  final AccountIdentity actor;
  @override
  ConsumerState<_ReviewDetail> createState() => _ReviewDetailState();
}

class _ReviewDetailState extends ConsumerState<_ReviewDetail> {
  late final _repository = ref.read(
    connectedReviewRepositoryProvider(widget.actor),
  );
  late final _mutation = ReviewMutation(_repository);
  final _message = TextEditingController(), _note = TextEditingController();
  final _messageFocus = FocusNode();
  ReviewSubmission? _item;
  List<PilotLocation> _locations = [];
  bool _loading = true, _busy = false, _blocked = false, _dialogOpen = false;
  String? _error, _feedback;
  ModalRoute<dynamic>? _dialogRoute;
  bool get _frozen => _loading || _busy || _mutation.uncertain || _blocked;
  @override
  void initState() {
    super.initState();
    _load();
    _loadLocations();
  }

  @override
  void dispose() {
    final dialog = _dialogRoute;
    if (dialog != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (dialog.isActive && dialog.navigator != null) {
          dialog.navigator!.removeRoute(dialog);
        }
      });
    }
    _message.dispose();
    _note.dispose();
    _messageFocus.dispose();
    super.dispose();
  }

  Future<void> _loadLocations() async {
    try {
      final locations = await _repository.locations();
      if (mounted) setState(() => _locations = locations);
    } on Object {
      /* Display canonical area IDs rather than invent names. */
    }
  }

  Future<void> _load() async {
    if (_busy || _mutation.uncertain) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final item = await _repository.read(widget.id);
      if (mounted) {
        setState(() {
          _item = item;
          _blocked = false;
        });
      }
    } on Object catch (e) {
      if (mounted) {
        setState(() {
          _item = null;
          _error = reviewFeedback(e);
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _decide(ReviewAction action) async {
    if (_frozen || _dialogOpen || _item == null) return;
    final command = ReviewCommand(
      revision: _item!.revision,
      action: action,
      message: action == ReviewAction.begin ? '' : _message.text,
      note: _note.text,
    );
    try {
      command.validate();
    } on Object catch (e) {
      setState(() => _feedback = reviewFeedback(e));
      _messageFocus.requestFocus();
      return;
    }
    _dialogOpen = true;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        _dialogRoute = ModalRoute.of(context);
        return Consumer(
          builder: (context, ref, _) {
            final current = ref.watch(accountIdentityProvider).asData?.value;
            if (current?.id != widget.actor.id ||
                current?.role != widget.actor.role ||
                ref.read(contributionGatewayProvider)?.userId !=
                    widget.actor.id) {
              return const SizedBox.shrink();
            }
            return AlertDialog(
              scrollable: true,
              title: HeritageText(action.label),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ReviewLiteral(_item!.content.title, heading: true),
                  const SizedBox(height: 12),
                  const AdminCopy(
                    'Approval publishes the title, category, description, historical context and pilot location, and queues a private certificate. Private evidence, personal details and Admin notes stay private. Approval is not official heritage verification.',
                  ),
                  const SizedBox(height: 12),
                  const AdminCopy('Citizen-visible feedback', bold: true),
                  if (command.message.isEmpty)
                    const AdminCopy('No feedback entered.')
                  else
                    ReviewLiteral(command.message),
                  const SizedBox(height: 12),
                  const AdminCopy('Internal Admin note', bold: true),
                  if (command.note.isEmpty)
                    const AdminCopy('No notes provided.')
                  else
                    ReviewLiteral(command.note),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const HeritageText('Keep reviewing'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const HeritageText('Confirm Review Decision'),
                ),
              ],
            );
          },
        );
      },
    );
    _dialogOpen = false;
    _dialogRoute = null;
    if (confirmed == true && mounted) await _send(command);
  }

  Future<void> _send([ReviewCommand? command]) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _feedback = null;
    });
    try {
      if (command == null) {
        await _mutation.retry();
      } else {
        await _mutation.send(command);
      }
      if (!mounted) return;
      ref.read(publicCatalogEpochProvider.notifier).refresh();
      _message.clear();
      _note.clear();
      setState(
        () => _feedback =
            'Review saved. The citizen can see the new status and citizen feedback. Internal notes remain private to authorized Admins.',
      );
      // Never leave old decision buttons enabled when the write succeeded but
      // the subsequent read fails. Notes clear only after a confirmed write.
      setState(() => _busy = false);
      await _load();
    } on Object catch (e) {
      if (mounted) {
        setState(() {
          _feedback = reviewFeedback(e);
          if (e is ContributionFailure) {
            if (['VERSION_CONFLICT', 'INVALID_TRANSITION'].contains(e.code)) {
              _blocked = true;
            }
            if ([
              'SESSION_REQUIRED',
              'ACCOUNT_UNAVAILABLE',
              'NOT_FOUND',
              'REVIEW_ACCESS_REQUIRED',
            ].contains(e.code)) {
              _item = null;
              _error = _feedback;
            }
          }
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _area(ReviewSubmission item) {
    final id = item.content.geography!['upazilaId']!;
    final location = _locations.where((v) => v.id == id).firstOrNull;
    return location == null
        ? id
        : ref.watch(localeProvider)?.languageCode == 'bn'
        ? location.nameBn
        : location.nameEn;
  }

  Widget _labelValue(String label, String value) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AdminCopy(label, bold: true),
      const SizedBox(height: 6),
      ReviewLiteral(value),
      const SizedBox(height: 14),
    ],
  );
  Widget _details(ReviewSubmission item) => adminStack([
    AdminPanel(
      title: 'Contribution Details',
      icon: 'book-open',
      children: [
        _labelValue(
          'Pillar',
          localize(context, switch (item.content.category) {
            'FOOD' => 'Food',
            'CULTURE' => 'Culture',
            _ => 'Places',
          }),
        ),
        if (item.content.placeType != null)
          _labelValue(
            'Place type',
            localize(
              context,
              item.content.placeType == 'TOURISM' ? 'Tourism' : 'Heritage',
            ),
          ),
        for (final entry in [
          ('Local area', item.content.localArea),
          ('Description & Cultural Lore', item.content.description),
          ('Historical context', item.content.history),
          (
            'Tradition Bearer',
            item.content.hasTraditionBearer ? item.content.traditionBearer : '',
          ),
        ])
          if (entry.$2.isNotEmpty) _labelValue(entry.$1, entry.$2),
      ],
    ),
    AdminPanel(
      title: 'Supporting Evidence',
      icon: 'gallery',
      children: [
        if (item.content.mediaIds.isEmpty)
          const AdminCopy(
            'No uploaded photo, audio or video evidence was included in this submitted snapshot. Local example previews are not evidence.',
          )
        else ...[
          const AdminCopy(
            'Private evidence from the last submitted snapshot. Files are unverified and not publicly published.',
          ),
          const SizedBox(height: 12),
          for (final id in item.content.mediaIds)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ReviewEvidenceCard(
                key: ValueKey('$id:${item.revision.version}'),
                actor: widget.actor,
                submissionId: widget.id,
                mediaId: id,
              ),
            ),
        ],
      ],
    ),
    AdminPanel(
      title: 'Review History',
      icon: 'archive',
      children: [
        if (item.history.isEmpty)
          const AdminCopy('No review decisions have been recorded yet.'),
        for (final entry in item.history)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: AdminPanel(
              color: adminBlue,
              radius: 8,
              children: [
                HeritageText(
                  '${localize(context, entry.from.label)} → ${localize(context, entry.to.label)}',
                ),
                const SizedBox(height: 8),
                const AdminCopy('Citizen-visible feedback', bold: true),
                if (entry.citizenMessage.isEmpty)
                  const AdminCopy('No feedback entered.')
                else
                  ReviewLiteral(entry.citizenMessage),
                const SizedBox(height: 8),
                const AdminCopy('Internal Admin note', bold: true),
                if (entry.internalNote.isEmpty)
                  const AdminCopy('No notes provided.')
                else
                  ReviewLiteral(entry.internalNote),
              ],
            ),
          ),
      ],
    ),
  ]);
  Widget _decision(ReviewSubmission item) => AdminPanel(
    title: 'Review Decision',
    icon: 'check',
    children: [
      const AdminCopy(
        'Citizen feedback is visible to the contributor. Internal notes remain private. Approval publishes only approved public fields and does not grant official heritage verification.',
      ),
      const SizedBox(height: 16),
      TextField(
        key: const Key('live-citizen-feedback'),
        controller: _message,
        focusNode: _messageFocus,
        enabled:
            !_frozen && item.revision.state == ContributionState.underReview,
        minLines: 4,
        maxLines: 7,
        maxLength: 4000,
        decoration: InputDecoration(
          labelText: localize(context, 'Citizen-visible feedback'),
          filled: true,
          fillColor: adminBlue,
        ),
      ),
      const SizedBox(height: 12),
      TextField(
        key: const Key('live-internal-note'),
        controller: _note,
        enabled:
            !_frozen &&
            [
              ContributionState.submitted,
              ContributionState.underReview,
            ].contains(item.revision.state),
        minLines: 3,
        maxLines: 6,
        maxLength: 8000,
        decoration: InputDecoration(
          labelText: localize(context, 'Internal Admin note'),
          filled: true,
          fillColor: adminBlue,
        ),
      ),
      const SizedBox(height: 12),
      for (final action in ReviewAction.values.where(
        (a) => a.allowed(item.revision.state),
      )) ...[
        AdminButton(
          action.label,
          buttonKey: Key('live-decision-${action.name}'),
          primary:
              action == ReviewAction.begin || action == ReviewAction.approve,
          onPressed: _frozen ? null : () => _decide(action),
        ),
        const SizedBox(height: 8),
      ],
      if (![
        ContributionState.submitted,
        ContributionState.underReview,
      ].contains(item.revision.state))
        const AdminCopy(
          'No further review action is available in this state. Requested corrections must be explicitly resubmitted by the citizen.',
        ),
      const SizedBox(height: 8),
      AdminButton(
        'Reload submission',
        onPressed: _busy || _mutation.uncertain ? null : _load,
      ),
    ],
  );
  @override
  Widget build(BuildContext context) {
    final item = _item;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AdminButton(
          'Back to Review Queue',
          icon: 'arrow-left',
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/admin'),
        ),
        const SizedBox(height: 16),
        if (_feedback != null) ...[
          AdminFeedback(_feedback!),
          const SizedBox(height: 12),
        ],
        if (_mutation.uncertain) ...[
          AdminPanel(
            children: [
              AdminCopy(reviewFeedback(const ContributionFailure('UNCERTAIN'))),
              const SizedBox(height: 12),
              AdminButton(
                'Retry pending decision',
                primary: true,
                onPressed: _busy ? null : () => _send(),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
        if (_loading)
          const AdminPanel(children: [AdminCopy('Loading submitted snapshot…')])
        else if (_error != null)
          AdminPanel(
            children: [
              AdminFeedback(_error!),
              const SizedBox(height: 12),
              AdminButton(
                'Reload submission',
                onPressed: _busy || _mutation.uncertain ? null : _load,
              ),
            ],
          )
        else if (item != null) ...[
          AdminPanel(
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  AdminBadge(item.revision.state.label, coral: true),
                  Text(
                    '${localize(context, 'Version')} ${item.revision.version}',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ReviewLiteral(item.content.title, heading: true),
              const SizedBox(height: 8),
              ReviewLiteral(widget.id),
              const SizedBox(height: 8),
              ReviewLiteral(_area(item)),
              const SizedBox(height: 12),
              const AdminNotice(
                'You are reviewing the last explicitly submitted snapshot.',
                'Unfinished citizen corrections are private until resubmitted.',
              ),
            ],
          ),
          const SizedBox(height: 16),
          adminColumns(context, _details(item), _decision(item)),
        ],
      ],
    );
  }
}
