import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/heritage_theme.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../l10n/heritage_localizations.dart';
import '../discovery/discovery_widgets.dart';
import '../shared/app_chrome.dart';
import '../shared/reference_icon.dart';
import 'workspace_widgets.dart';

class MySubmissionsScreen extends ConsumerStatefulWidget {
  const MySubmissionsScreen({super.key});
  @override
  ConsumerState<MySubmissionsScreen> createState() =>
      _MySubmissionsScreenState();
}

class _MySubmissionsScreenState extends ConsumerState<MySubmissionsScreen> {
  int _tab = 0;
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) ref.invalidate(savedDraftProvider);
    });
  }

  void _edit() => context.go('/add');

  @override
  Widget build(BuildContext context) => CatalogGate(
    builder: (context, catalog) {
      final snapshot = ref.watch(savedDraftProvider);
      final draft = snapshot.asData?.value.draft;
      final invalid = snapshot.asData?.value.invalid ?? false;
      final available = snapshot.asData?.value.storageAvailable ?? true;
      return CitizenScaffold(
        title: 'My Submissions',
        activePath: '/add',
        backPath: '/add',
        children: [
          WorkspaceHero(
            title: 'My Submissions',
            eyebrow: 'Contributor workspace',
            description:
                'Continue your heritage draft and follow your contributions.',
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Color(0xA6103828),
                borderRadius: BorderRadius.circular(12),
              ),
              child: WorkspaceCopy(
                'Pilot mode: drafts are saved on this device. Submission tracking is not connected yet.',
                color: Color(0xFFDAF0E3),
              ),
            ),
          ),
          if (!available)
            const WorkspaceNotice(
              'Device storage unavailable',
              'Device storage is unavailable. Saved drafts cannot be read or restored here.',
              warning: true,
            )
          else if (invalid)
            const WorkspaceNotice(
              'Your saved draft needs attention',
              'The saved draft could not be read. Existing data was left untouched. Open Add Heritage to prepare and manually save a replacement.',
              warning: true,
            ),
          WorkspaceTabs(
            labels: ['Drafts (${draft == null ? 0 : 1})', 'Submissions (0)'],
            selected: _tab,
            onSelect: (i) => setState(() => _tab = i),
          ),
          WorkspaceCopy(
            _tab == 1
                ? 'Submission tracking is not connected'
                : snapshot.isLoading
                ? 'Loading your local draft…'
                : !available
                ? 'Device storage unavailable'
                : invalid
                ? 'No readable local draft'
                : draft == null
                ? '0 local drafts stored on this device'
                : '1 local draft stored on this device',
          ),
          if (_tab == 1)
            WorkspaceCard(
              title: 'Submission tracking is coming later',
              description:
                  'This pilot does not send contributions to a server. Your saved draft remains available under Drafts.',
              center: true,
              children: [
                WorkspaceButton(
                  'View Drafts',
                  primary: true,
                  icon: 'edit',
                  onPressed: () => setState(() => _tab = 0),
                ),
                const SizedBox(height: 8),
                WorkspaceButton(
                  'View Submission Status',
                  icon: 'archive',
                  onPressed: () => context.push('/submission-status'),
                ),
              ],
            )
          else if (snapshot.isLoading)
            const WorkspaceCard(
              children: [WorkspaceCopy('Loading your draft…')],
            )
          else if (draft != null)
            WorkspaceCard(
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    StatusBadge(_pillar(catalog, draft)),
                    const StatusBadge('Draft', food: true),
                  ],
                ),
                const SizedBox(height: 16),
                _LiteralDraft(
                  draft.title,
                  fallback: 'Untitled draft',
                  heading: true,
                ),
                const SizedBox(height: 8),
                WorkspaceCopy(_location(catalog, draft)),
                if (draft.landmark.trim().isNotEmpty)
                  _LiteralDraft(draft.landmark),
                const SizedBox(height: 12),
                const WorkspaceCopy('Saved on this device'),
                const SizedBox(height: 20),
                WorkspaceButton(
                  'Continue Editing',
                  buttonKey: const Key('continue-draft'),
                  primary: true,
                  icon: 'edit',
                  onPressed: _edit,
                ),
                const SizedBox(height: 8),
                WorkspaceButton(
                  'View Draft',
                  buttonKey: const Key('view-draft'),
                  icon: 'book-open',
                  onPressed: () => _summary(context, catalog, draft),
                ),
              ],
            )
          else
            WorkspaceCard(
              title: invalid
                  ? 'Your saved draft needs attention'
                  : !available
                  ? 'Drafts are unavailable on this device'
                  : 'No draft saved yet',
              description:
                  'Start a contribution about a place, food, or living tradition in Sylhet.',
              center: true,
              leading: const WorkspaceEmblem('edit'),
              children: [
                WorkspaceButton(
                  'Add Heritage',
                  primary: true,
                  icon: 'plus',
                  onPressed: _edit,
                ),
              ],
            ),
        ],
      );
    },
  );
}

String _pillar(HeritageCatalog catalog, ContributionDraft draft) =>
    catalog.contribution.pillars.firstWhere((p) => p.id == draft.pillar).label;
String _location(HeritageCatalog catalog, ContributionDraft draft) =>
    catalog.contribution.locations
        .where((l) => l.id == draft.location)
        .firstOrNull
        ?.label ??
    'Location';

class _LiteralDraft extends StatelessWidget {
  const _LiteralDraft(
    this.value, {
    this.fallback = 'Not provided yet',
    this.heading = false,
  });
  final String value, fallback;
  final bool heading;
  @override
  Widget build(BuildContext context) => value.trim().isEmpty
      ? HeritageText(fallback)
      : Text(
          value.trim(),
          style: heading
              ? context.serif.copyWith(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  height: 1.5,
                )
              : const TextStyle(fontSize: 12, height: 2),
        );
}

Future<void> _summary(
  BuildContext context,
  HeritageCatalog catalog,
  ContributionDraft draft,
) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (context) => ConstrainedBox(
    constraints: BoxConstraints(
      maxHeight: MediaQuery.sizeOf(context).height * .85,
    ),
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: HeritageText(
                  'Draft Summary',
                  style: context.serif.copyWith(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                tooltip: localize(context, 'Close draft summary'),
                onPressed: () => Navigator.pop(context),
                icon: const ReferenceIcon('x'),
              ),
            ],
          ),
          const WorkspaceCopy('Saved locally'),
          const SizedBox(height: 16),
          _LiteralDraft(draft.title, fallback: 'Untitled draft', heading: true),
          const SizedBox(height: 16),
          const WorkspaceCopy('Location'),
          WorkspaceCopy(_location(catalog, draft)),
          for (final entry in [
            (
              'Village, mauza, or local landmark',
              draft.landmark,
              'Not provided yet',
            ),
            (
              'Description & Cultural Lore',
              draft.description,
              'Not provided yet',
            ),
            (
              'Tradition Bearer',
              draft.hasTraditionBearer ? draft.traditionBearer : '',
              draft.hasTraditionBearer
                  ? 'Name not provided yet'
                  : 'Not included in this draft',
            ),
          ]) ...[
            const SizedBox(height: 16),
            HeritageText(
              entry.$1,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
            ),
            _LiteralDraft(entry.$2, fallback: entry.$3),
          ],
          const SizedBox(height: 20),
          const WorkspaceNotice(
            'Saved locally',
            'Photo and audio attachments are session-only and may need to be reattached.',
          ),
          const SizedBox(height: 12),
          const WorkspaceCopy(
            'This is an unverified local draft, not a submitted or published heritage record.',
          ),
          const SizedBox(height: 12),
          WorkspaceButton(
            'Continue Editing',
            primary: true,
            onPressed: () {
              Navigator.pop(context);
              context.go('/add');
            },
          ),
        ],
      ),
    ),
  ),
);

class SubmissionStatusScreen extends StatefulWidget {
  const SubmissionStatusScreen({super.key});
  @override
  State<SubmissionStatusScreen> createState() => _SubmissionStatusScreenState();
}

class _SubmissionStatusScreenState extends State<SubmissionStatusScreen> {
  int _view = 0;
  @override
  Widget build(BuildContext context) => CitizenScaffold(
    title: 'Submission Status',
    activePath: '/add',
    backPath: '/my-submissions',
    children: [
      WorkspaceTabs(
        labels: const ['Tracking Not Connected', 'Workflow Preview'],
        selected: _view,
        onSelect: (i) => setState(() => _view = i),
      ),
      const WorkspaceHero(
        title: 'Submission Status',
        bangla: 'জমাদানের অবস্থা',
        eyebrow: 'Contributor workspace',
        description:
            'Follow the review and publication journey of your heritage contribution.',
      ),
      if (_view == 0) ...[
        const WorkspaceNotice(
          'Pilot Phase Notice',
          'Pilot mode: submission tracking is not connected. Drafts are saved on this device.',
        ),
        WorkspaceCard(
          title: 'Submission tracking is coming later',
          description:
              'This pilot does not send contributions to a server. Continue working on your saved draft in My Submissions.',
          center: true,
          children: [
            WorkspaceButton(
              'View My Drafts',
              primary: true,
              icon: 'archive',
              onPressed: () => context.push('/my-submissions'),
            ),
            const SizedBox(height: 10),
            WorkspaceButton(
              'Add Heritage',
              icon: 'plus',
              onPressed: () => context.push('/add'),
            ),
            const SizedBox(height: 20),
            const WorkspaceCopy(
              'Local drafts only · Tracking not connected',
              center: true,
            ),
          ],
        ),
        const WorkspaceCopy(
          'Saved drafts are local and unverified. Viewing this screen does not submit or publish them.',
        ),
      ] else ...[
        const WorkspaceNotice(
          'Workflow Preview — Example Only',
          'This is a design preview, not a real submission or review decision.',
          warning: true,
        ),
        const WorkspaceCard(
          title: 'Example heritage contribution',
          children: [
            WorkspaceCopy('Illustrative contribution'),
            SizedBox(height: 12),
            StatusBadge('Under Review — Preview'),
            SizedBox(height: 12),
            WorkspaceCopy('Places · Sylhet pilot'),
          ],
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            final review = _review(context);
            final publication = _publication(context);
            return constraints.maxWidth >= 850
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 135, child: review),
                      const SizedBox(width: 16),
                      Expanded(flex: 100, child: publication),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [review, const SizedBox(height: 16), publication],
                  );
          },
        ),
      ],
    ],
  );
  Widget _review(BuildContext context) => WorkspaceCard(
    title: 'Review Journey',
    description: 'Illustrated stages',
    children: [
      for (final (index, title, detail) in const [
        (1, 'Draft', 'A contribution is prepared before submission.'),
        (
          2,
          'Submitted',
          'A contribution enters review when submission services are connected.',
        ),
        (
          3,
          'Under Review',
          'An authorized reviewer considers the contribution.',
        ),
      ])
        Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: index == 3
                      ? context.heritage.terracotta
                      : context.heritage.heritageSoft,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: ReferenceIcon(
                    index == 3 ? 'archive' : 'check',
                    size: 18,
                    color: index == 3
                        ? Colors.white
                        : context.heritage.heritage,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HeritageText(
                      '$index. $title',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        height: 1.7,
                      ),
                    ),
                    WorkspaceCopy(
                      index == 3
                          ? 'Current in example'
                          : 'Completed in example',
                    ),
                    WorkspaceCopy(detail),
                  ],
                ),
              ),
            ],
          ),
        ),
      const WorkspaceNotice(
        'Possible Review Outcomes',
        'These are alternative outcomes of a review, not consecutive completed stages. Requested changes may return to review.',
      ),
      for (final (title, detail) in const [
        (
          'Changes Requested',
          'The contributor may be asked for clarification or additional information, then return to review.',
        ),
        (
          'Approved',
          'The contribution is approved after review. Publication remains a separate decision.',
        ),
        (
          'Rejected',
          'The contribution is not approved. Reviewer feedback may explain the decision.',
        ),
      ])
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: WorkspaceCard(title: title, children: [WorkspaceCopy(detail)]),
        ),
    ],
  );
  Widget _publication(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const WorkspaceCard(
        title: 'Publication Decision',
        description: 'Only if approved',
        tinted: true,
        children: [
          StatusBadge('Published', neutral: true),
          SizedBox(height: 12),
          WorkspaceCopy(
            'Approval does not automatically publish a record. Public visibility requires a separate authorized decision.',
          ),
        ],
      ),
      const SizedBox(height: 16),
      const WorkspaceCard(
        title: 'Reviewer Feedback',
        children: [
          WorkspaceCopy('Reviewer feedback is not connected in this pilot.'),
        ],
      ),
      const SizedBox(height: 16),
      WorkspaceButton(
        'Back to My Drafts',
        icon: 'arrow-left',
        onPressed: () => context.push('/my-submissions'),
      ),
      const SizedBox(height: 12),
      const WorkspaceCopy(
        'This example is separate from your saved draft. It creates no submission, review decision, or published record.',
      ),
    ],
  );
}
