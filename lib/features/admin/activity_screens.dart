import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/heritage_theme.dart';
import '../../l10n/heritage_localizations.dart';
import 'admin_widgets.dart';
import 'management_widgets.dart';
import 'media_widgets.dart';
import 'records_widgets.dart';

class ActivityAuditScreen extends StatefulWidget {
  const ActivityAuditScreen({super.key});
  @override
  State<ActivityAuditScreen> createState() => _ActivityAuditScreenState();
}

class _ActivityAuditScreenState extends State<ActivityAuditScreen> {
  final _search = TextEditingController();
  final _examplesKey = GlobalKey();
  String _category = 'All';
  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ManagementGate(
    builder: (context, catalog) {
      final examples = catalog.examples.filterActivity(_search.text, _category);
      return ManagementFrame(
        active: 'Activity & Audit',
        children: [
          const ManagementNotice('Active: Activity & Audit', icon: 'history'),
          const ManagementTitle(
            'Activity & Audit',
            'কার্যক্রম ও অডিট',
            green: true,
            copy:
                'Review the history of important administrative actions when activity logging is connected.',
          ),
          MediaPanel(
            color: adminBlueStrong,
            bordered: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: spaced([
                const Align(
                  alignment: Alignment.centerLeft,
                  child: AdminBadge('Disconnected'),
                ),
                const AdminHeading('Activity logging not connected'),
                const ManagementNotice(
                  'Activity logging is not connected. No live administrative history is available.',
                  color: Colors.white,
                ),
                const AdminCopy(
                  'Reviewing a local preview does not create an audit event.',
                ),
                MediaAction(
                  'View Example Activity',
                  key: const Key('activity-examples'),
                  icon: 'eye',
                  background: Colors.white,
                  center: true,
                  onPressed: () => managementReveal(_examplesKey),
                ),
              ], 12),
            ),
          ),
          ManagementSection(
            'Illustrative Activity Examples',
            key: _examplesKey,
            children: [
              const ManagementNotice(
                'These examples explain the planned interface. They are not actual administrative history.',
                color: Color(0xFFFFDBCF),
              ),
              ManagementSearch(
                'Search example activity or heritage record',
                id: 'activity-search',
                controller: _search,
                onChanged: (_) => setState(() {}),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final category in [
                    'All',
                    'Record Edits',
                    'Contribution Reviews',
                  ])
                    ManagementChip(
                      category,
                      key: Key('activity-filter-$category'),
                      selected: _category == category,
                      onPressed: () => setState(() => _category = category),
                    ),
                  RecordButton(
                    'Clear Filters',
                    key: const Key('activity-clear'),
                    plain: true,
                    onPressed: () => setState(() {
                      _search.clear();
                      _category = 'All';
                    }),
                  ),
                ],
              ),
              const RecordMeta(
                'Search and filters apply to examples only.',
                uppercase: false,
              ),
              Semantics(
                liveRegion: true,
                child: RecordMeta(
                  '${examples.length} of ${catalog.examples.activity.length} illustrative examples',
                ),
              ),
              if (examples.isEmpty)
                const ManagementNotice(
                  'Try another search or clear the example filters.',
                  heading: 'No illustrative matches found',
                  color: Colors.white,
                ),
              for (final example in examples)
                MediaPanel(
                  key: Key('activity-card-${example.key}'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: spaced([
                      const AdminBadge('Illustrative example'),
                      AdminHeading(example.action),
                      ManagementValues({
                        example.record
                                ? 'Affected record'
                                : 'Example contribution':
                            example.target['label']!,
                        'Pillar': example.pillar.label,
                        'Actor / Time': 'Example reviewer',
                        'Time': 'Illustrative time',
                      }),
                      MediaAction(
                        'View Example Details',
                        key: Key('activity-open-${example.key}'),
                        icon: 'arrow-right',
                        background: adminCoral,
                        foreground: Colors.white,
                        center: true,
                        semanticLabel:
                            'View Example Details: ${example.action}',
                        onPressed: () => context.push(
                          '/admin/activity-audit/${example.key}',
                        ),
                      ),
                    ], 16),
                  ),
                ),
            ],
          ),
        ],
      );
    },
  );
}

class ActivityDetailScreen extends StatelessWidget {
  const ActivityDetailScreen({required this.exampleKey, super.key});
  final String exampleKey;
  @override
  Widget build(BuildContext context) => ManagementGate(
    builder: (context, catalog) {
      final example = catalog.examples.activity
          .where((e) => e.key == exampleKey)
          .firstOrNull;
      if (example == null) {
        return ManagementFrame(
          active: 'Activity & Audit',
          children: [
            const AdminHeading('Activity example not found'),
            const AdminCopy(
              'This example is not part of the local activity preview. No live audit service is connected.',
            ),
            managementBack(
              context,
              'Back to Activity & Audit',
              '/admin/activity-audit',
            ),
          ],
        );
      }
      return ManagementFrame(
        active: 'Activity & Audit',
        title: 'Activity Detail Preview',
        children: [
          managementBack(
            context,
            'Back to Activity & Audit',
            '/admin/activity-audit',
          ),
          const Align(
            alignment: Alignment.centerLeft,
            child: AdminBadge('Illustrative example', coral: true),
          ),
          const ManagementTitle('Activity Detail Preview', 'কার্যক্রমের বিবরণ'),
          const ManagementNotice(
            'This is an illustrative event, not a saved edit or a live audit entry.',
          ),
          MediaPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: spaced([
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const RecordMeta('Action type'),
                        AdminHeading(example.action),
                      ],
                    ),
                    RecordPillarBadge(example.pillar),
                  ],
                ),
                MediaPanel(
                  color: adminBlue,
                  padding: 12,
                  bordered: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: spaced([
                      RecordMeta(
                        example.record
                            ? 'Target heritage record'
                            : 'Target example contribution',
                      ),
                      AdminHeading(example.target['label']!),
                      if (example.record)
                        Text(
                          example.target['titleBangla'] ?? '',
                          style: context.bangla.copyWith(
                            fontSize: 14,
                            height: 2,
                          ),
                        ),
                      if (example.record)
                        AdminCopy(example.target['location']!),
                    ], 4),
                  ),
                ),
                managementActions([
                  const ManagementValues({'Actor': 'Example reviewer'}),
                  const ManagementValues({'Time': 'Illustrative time'}),
                ]),
              ], 16),
            ),
          ),
          ManagementSection(
            'Example Change Comparison',
            children: [
              const AdminCopy(
                'Read-only example wording, not saved values from a record history.',
              ),
              if (example.changes.isEmpty)
                const ManagementNotice(
                  'No field-level change comparison is included in this review example.',
                  color: Colors.white,
                )
              else
                ManagementChanges(example.changes),
            ],
          ),
          ManagementSection(
            'Example Review Note',
            children: [
              MediaPanel(
                child: HeritageText(
                  example.note,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 2,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ],
          ),
          ManagementSection(
            example.record
                ? 'Connected Pilot Records'
                : 'Related Sample Review',
            children: [
              if (example.record) ...[
                MediaAction(
                  'Open Heritage Record',
                  icon: 'building',
                  background: context.heritage.heritage,
                  foreground: Colors.white,
                  center: true,
                  onPressed: () => context.push(example.target['recordHref']!),
                ),
                MediaAction(
                  'Open Record Edit Preview',
                  icon: 'edit',
                  background: Colors.white,
                  onPressed: () => context.push(example.target['editHref']!),
                ),
              ] else
                MediaAction(
                  'Open Sample Submission Review',
                  icon: 'check',
                  background: context.heritage.heritage,
                  foreground: Colors.white,
                  center: true,
                  onPressed: () => context.push(example.target['sampleHref']!),
                ),
            ],
          ),
          const ManagementNotice(
            'Viewing this example does not update a record, grant permissions or create an audit log.',
          ),
        ],
      );
    },
  );
}
