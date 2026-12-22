import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/account_repository.dart';
import '../../data/admin_dashboard_repository.dart';
import '../../data/connected_review_repository.dart';
import '../../data/contribution_repository.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/heritage_localizations.dart';
import '../workspace/private_audio_controls.dart';
import '../workspace/private_video_controls.dart';
import 'admin_widgets.dart';
import 'connected_admin_counts.dart';
import 'connected_review_queue_screen.dart' show ConnectedReviewQueuePanel;
import 'staff_approval_certificates.dart';

String reviewFeedback(Object error) => switch (error is ContributionFailure
    ? error.code
    : '') {
  'SESSION_REQUIRED' => 'Sign in to open the live review queue.',
  'REVIEW_ACCESS_REQUIRED' =>
    'Review access requires an active Admin or Super Admin account. Opening this page does not grant access.',
  'NOT_FOUND' =>
    'This submission is unavailable, outside your review area, or belongs to your own account.',
  'ACCOUNT_UNAVAILABLE' =>
    'Account access could not be confirmed. Refresh account access or contact the pilot administrator.',
  'VERSION_CONFLICT' =>
    'This submission changed elsewhere. Reload the submission and review its latest version before deciding again. Your notes remain here.',
  'INVALID_TRANSITION' =>
    'This decision is not available in the submission\'s current state. Reload before continuing.',
  'INVALID_INPUT' =>
    'Check the decision and feedback fields. Corrections and rejection require an explanation for the citizen.',
  'UNCERTAIN' =>
    'The review result could not be confirmed. Retry the pending decision with the same request key before making another decision.',
  'FILE_MISMATCH' =>
    'The private evidence did not pass file checks. No file was opened.',
  _ =>
    'The review service is temporarily unavailable. No successful decision has been confirmed.',
};

class ReviewAccess extends ConsumerWidget {
  const ReviewAccess({required this.builder, required this.next, super.key});
  final Widget Function(AccountIdentity) builder;
  final String next;
  @override
  Widget build(BuildContext context, WidgetRef ref) => ref
      .watch(accountIdentityProvider)
      .when(
        skipLoadingOnRefresh: true,
        loading: () =>
            const AdminPanel(children: [AdminCopy('Checking Admin access…')]),
        error: (_, _) => AdminPanel(
          title: 'Account access unavailable',
          children: [
            AdminCopy(
              reviewFeedback(const ContributionFailure('ACCOUNT_UNAVAILABLE')),
            ),
            AdminButton(
              'Refresh account access',
              onPressed: () => ref.invalidate(accountIdentityProvider),
            ),
          ],
        ),
        data: (actor) {
          if (actor == null) {
            return AdminPanel(
              title: 'Sign in to review',
              children: [
                AdminCopy(
                  reviewFeedback(const ContributionFailure('SESSION_REQUIRED')),
                ),
                const SizedBox(height: 12),
                AdminButton(
                  'Sign In',
                  primary: true,
                  onPressed: () => context.push(
                    Uri(
                      path: '/auth',
                      queryParameters: {'next': next},
                    ).toString(),
                  ),
                ),
                const SizedBox(height: 8),
                AdminButton(
                  'Refresh account access',
                  onPressed: () => ref.invalidate(accountIdentityProvider),
                ),
              ],
            );
          }
          if (ref.read(contributionGatewayProvider)?.userId != actor.id) {
            return const AdminPanel(
              children: [AdminCopy('Checking Admin access…')],
            );
          }
          if (!['ADMIN', 'SUPER_ADMIN'].contains(actor.role)) {
            return AdminPanel(
              title: 'Admin access required',
              children: [
                AdminCopy(
                  reviewFeedback(
                    const ContributionFailure('REVIEW_ACCESS_REQUIRED'),
                  ),
                ),
                const SizedBox(height: 12),
                AdminButton(
                  'Refresh account access',
                  onPressed: () => ref.invalidate(accountIdentityProvider),
                ),
                const SizedBox(height: 8),
                AdminButton(
                  'Open citizen profile',
                  onPressed: () => context.go('/profile'),
                ),
              ],
            );
          }
          return KeyedSubtree(
            key: ValueKey('${actor.id}:${actor.role}'),
            child: builder(actor),
          );
        },
      );
}

class ConnectedReviewLayout extends StatefulWidget {
  const ConnectedReviewLayout({
    required this.child,
    this.detail = false,
    super.key,
  });
  final Widget child;
  final bool detail;
  @override
  State<ConnectedReviewLayout> createState() => _ConnectedReviewLayoutState();
}

class _ConnectedReviewLayoutState extends State<ConnectedReviewLayout> {
  String _feedback = '';
  @override
  Widget build(BuildContext context) => AdminScaffold(
    connected: true,
    active: 'Review Queue',
    onDeferred: (label) =>
        setState(() => _feedback = adminDeferredMessage(label)),
    children: [
      const Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          AdminBadge('Sylhet Pilot'),
          AdminBadge('Server-enforced review access'),
        ],
      ),
      AdminHero(
        title: widget.detail ? 'Submission Review' : 'Dashboard & Review Queue',
        description:
            'Review contributions before they become heritage records.',
      ),
      const AdminNotice(
        'Only submissions in your assigned review area are available. You cannot review your own submissions.',
        'Approval publishes approved public fields and queues a private applicant certificate. Evidence and Admin notes remain private; official verification is not granted.',
      ),
      widget.child,
      if (_feedback.isNotEmpty) AdminFeedback(_feedback),
      const AdminPanel(
        title: 'Admin Guidelines & Protocol',
        icon: 'shield',
        color: adminNoticeBlue,
        children: [
          AdminCopy(
            'Approval publishes public fields, not private evidence or official verification.',
          ),
          SizedBox(height: 12),
          AdminCopy('Review access depends on assigned scope and permissions.'),
          SizedBox(height: 12),
          AdminCopy(
            'Sensitive cultural information may require restricted visibility.',
          ),
        ],
      ),
    ],
  );
}

class ReviewLiteral extends StatelessWidget {
  const ReviewLiteral(this.value, {this.heading = false, super.key});
  final String value;
  final bool heading;
  @override
  Widget build(BuildContext context) => Text(
    value,
    style: TextStyle(
      fontSize: heading ? 22 : 13,
      height: 1.8,
      fontFamily: heading ? 'NotoSerif' : null,
      fontFamilyFallback: const ['NotoSerifBengali'],
      fontWeight: heading ? FontWeight.bold : FontWeight.normal,
    ),
  );
}

class ReviewEvidenceCard extends ConsumerStatefulWidget {
  const ReviewEvidenceCard({
    required this.actor,
    required this.submissionId,
    required this.mediaId,
    super.key,
  });
  final AccountIdentity actor;
  final String submissionId, mediaId;
  @override
  ConsumerState<ReviewEvidenceCard> createState() => _ReviewEvidenceCardState();
}

class _ReviewEvidenceCardState extends ConsumerState<ReviewEvidenceCard> {
  late final _repository = ref.read(
    connectedReviewRepositoryProvider(widget.actor),
  );
  late Future<PrivateEvidence> _media;
  Uint8List? _bytes;
  String? _error;
  bool _loading = false;
  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _bytes = null;
    _error = null;
    _media = _repository.evidence(widget.submissionId, widget.mediaId);
  }

  Future<void> _open() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final bytes = await _repository.download(
        widget.submissionId,
        widget.mediaId,
      );
      if (mounted) setState(() => _bytes = bytes);
    } on Object catch (e) {
      if (mounted) setState(() => _error = reviewFeedback(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => AdminPanel(
    radius: 12,
    color: adminBlue,
    children: [
      FutureBuilder<PrivateEvidence>(
        future: _media,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const AdminCopy('Loading private evidence…');
          }
          if (snapshot.hasError) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AdminCopy(reviewFeedback(snapshot.error!)),
                const SizedBox(height: 8),
                AdminButton(
                  'Retry evidence details',
                  onPressed: () => setState(_load),
                ),
              ],
            );
          }
          final media = snapshot.data!;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ReviewLiteral(media.name, heading: true),
              const SizedBox(height: 8),
              ReviewLiteral(media.description),
              if (media.creator.isNotEmpty) ...[
                const SizedBox(height: 8),
                const AdminCopy('Creator:', bold: true),
                ReviewLiteral(media.creator),
              ],
              const SizedBox(height: 12),
              const AdminCopy(
                'Private prototype evidence · Unverified · Rights review pending',
              ),
              const SizedBox(height: 12),
              if (_bytes == null)
                AdminButton(
                  _loading ? 'Loading private file…' : 'Open private evidence',
                  onPressed: _loading ? null : _open,
                )
              else if (media.mime.startsWith('image/'))
                Image.memory(
                  _bytes!,
                  height: 240,
                  fit: BoxFit.contain,
                  semanticLabel: media.description,
                  errorBuilder: (_, _, _) => const AdminCopy(
                    'The private file could not be displayed.',
                  ),
                )
              else if (media.mime.startsWith('video/'))
                PrivateVideoControls(
                  bytes: _bytes!,
                  mime: media.mime,
                  description: media.description,
                )
              else
                PrivateAudioControls(bytes: _bytes!, mime: media.mime),
              if (_error != null) AdminFeedback(_error!),
            ],
          );
        },
      ),
    ],
  );
}

class ConnectedAdminHome extends StatelessWidget {
  const ConnectedAdminHome({super.key});
  @override
  Widget build(BuildContext context) => AdminScaffold(
    connected: true,
    active: 'Dashboard',
    onDeferred: (label) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: HeritageText(adminDeferredMessage(label))),
      );
    },
    children: [
      const AdminHero(
        title: 'Dashboard & Review Queue',
        description:
            'Review contributions and maintain heritage information within assigned permissions.',
      ),
      const AdminNotice(
        'Account review is connected',
        'Review access depends on assigned scope and permissions.',
      ),
      ReviewAccess(
        next: '/admin',
        builder: (actor) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ConnectedAdminCounts(actor: actor),
            StaffApprovalCertificatesButton(actor: actor),
            const SizedBox(height: 16),
            ConnectedReviewQueuePanel(actor: actor),
            const SizedBox(height: 16),
            _AdminGeographicScopeCard(actor: actor),
          ],
        ),
      ),
      AdminPanel(
        title: 'Account Heritage Records',
        children: [
          const AdminCopy(
            'An active Admin assignment for the record area is required to maintain heritage records.',
          ),
          const SizedBox(height: 12),
          AdminButton(
            'Open Account Records',
            primary: true,
            onPressed: () => context.push('/admin/heritage-records'),
          ),
        ],
      ),
    ],
  );
}

class _AdminGeographicScopeCard extends ConsumerWidget {
  const _AdminGeographicScopeCard({required this.actor});
  final AccountIdentity actor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = adminGeographicScopeProvider(actor);
    return AdminPanel(
      key: const Key('admin-geographic-scope'),
      title: 'Geographic Scope',
      icon: 'compass',
      children: ref
          .watch(provider)
          .when(
            skipLoadingOnRefresh: false,
            loading: () => const [AdminCopy('Checking Admin access…')],
            error: (_, _) => [
              const AdminFeedback('Assigned areas could not be loaded.'),
              const SizedBox(height: 8),
              AdminButton(
                'Refresh assigned areas',
                onPressed: () => ref.invalidate(provider),
              ),
            ],
            data: (scope) {
              if (scope.allPilotAreas) {
                return const [AdminCopy('All pilot areas', bold: true)];
              }
              if (scope.areas.isEmpty) {
                return [Text(AppLocalizations.of(context).superNoAreas)];
              }
              return [
                for (final area in scope.areas)
                  ReviewLiteral(
                    preferredLocalizedText(context, area.nameEn, area.nameBn),
                    heading: true,
                  ),
              ];
            },
          ),
    );
  }
}
