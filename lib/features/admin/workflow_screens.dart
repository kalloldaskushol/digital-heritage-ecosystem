import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/heritage_theme.dart';
import '../../data/administration.dart';
import '../../data/admin_records.dart';
import '../../l10n/heritage_localizations.dart';
import '../shared/reference_icon.dart';
import 'admin_widgets.dart';
import 'management_widgets.dart';
import 'media_widgets.dart';
import 'records_widgets.dart';

class WorkflowDirectoryScreen extends StatefulWidget {
  const WorkflowDirectoryScreen({required this.kind, super.key});
  final WorkflowKind kind;
  @override
  State<WorkflowDirectoryScreen> createState() =>
      _WorkflowDirectoryScreenState();
}

class _WorkflowDirectoryScreenState extends State<WorkflowDirectoryScreen> {
  final _search = TextEditingController();
  RecordPillar? _pillar;
  RecordContentStatus? _status;
  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() => setState(() {
    _search.clear();
    _pillar = null;
    _status = null;
  });
  @override
  Widget build(BuildContext context) => ManagementGate(
    builder: (context, catalog) {
      final verification = widget.kind == WorkflowKind.verification;
      final records = catalog.filtered(
        RecordFilters(search: _search.text, pillar: _pillar, status: _status),
      );
      return ManagementFrame(
        active: widget.kind.title,
        children: [
          if (verification)
            const ManagementNotice(
              'Active: Verification Manager',
              icon: 'check',
            ),
          if (verification)
            MediaPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: ManagementTitle(
                          widget.kind.title,
                          'যাচাই ব্যবস্থাপনা',
                        ),
                      ),
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE6F3EC),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: ReferenceIcon(
                            'check',
                            size: 24,
                            color: context.heritage.heritage,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const AdminCopy(
                    'Review pilot records and supporting information before recommending verification.',
                  ),
                ],
              ),
            )
          else
            ManagementTitle(
              widget.kind.title,
              verification
                  ? 'যাচাই ব্যবস্থাপনা'
                  : 'স্থিতি ও প্রকাশনা ব্যবস্থাপনা',
              copy: verification
                  ? 'Review pilot records and supporting information before recommending verification.'
                  : 'Review record status and preview publication visibility.',
              inlineBangla: true,
            ),
          if (verification)
            ManagementNotice(
              verification
                  ? 'Browse local pilot records. No live verification queue or saved decisions are available.'
                  : 'This screen shows local pilot records.',
              heading: verification
                  ? 'Verification service not connected'
                  : 'Publication workflow not connected',
              icon: 'shield',
              iconColor: context.heritage.heritage,
            ),
          if (!verification)
            MediaPanel(
              color: adminBlueStrong,
              bordered: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const AdminCopy(
                    'Publication workflow not connected',
                    bold: true,
                  ),
                  const AdminCopy('This screen shows local pilot records.'),
                  const SizedBox(height: 8),
                  const ManagementNotice(
                    'Contribution approval, verification and publication are separate decisions. Source Reviewed does not mean officially verified.',
                    color: Colors.white,
                  ),
                ],
              ),
            ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: spaced([
              ManagementSearch(
                'Search pilot records',
                fill: verification ? Colors.white : adminBlue,
                id: 'workflow-search',
                controller: _search,
                onChanged: (_) => setState(() {}),
              ),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  RecordMeta(
                    verification ? 'Heritage Pillar' : 'Pillar Filter',
                  ),
                  TextButton(
                    key: const Key('workflow-clear'),
                    onPressed: _clear,
                    child: const HeritageText(
                      'Clear Filters',
                      style: TextStyle(
                        fontSize: 12,
                        decoration: TextDecoration.underline,
                        color: adminCoral,
                      ),
                    ),
                  ),
                ],
              ),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final pillar in [null, ...RecordPillar.values])
                    ManagementChip(
                      pillar?.label ?? 'All Pillars',
                      key: Key('workflow-pillar-${pillar?.name ?? 'all'}'),
                      selected: _pillar == pillar,
                      icon: verification ? pillar?.icon ?? 'dashboard' : null,
                      onPressed: () => setState(() => _pillar = pillar),
                    ),
                ],
              ),
              RecordMeta(
                verification ? 'Content Status' : 'Current Content Status',
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final status in [null, ...RecordContentStatus.values])
                    ManagementChip(
                      status?.label ?? 'All Statuses',
                      key: Key('workflow-status-${status?.name ?? 'all'}'),
                      selected: _status == status,
                      strong: false,
                      onPressed: () => setState(() => _status = status),
                    ),
                ],
              ),
            ], 12),
          ),
          ManagementSection(
            'Pilot Records',
            trailing: Semantics(
              liveRegion: true,
              child: RecordMeta(
                '${records.length} of ${catalog.records.records.length} local pilot records',
              ),
            ),
            children: [
              AdminCopy(
                verification
                    ? 'Content status is not the same as official verification.'
                    : 'Content status comes from existing prototype fixtures. Publication metadata is not connected.',
              ),
              if (records.isEmpty)
                const ManagementNotice(
                  'Try another search or clear the filters.',
                  heading: 'No matching pilot records',
                  color: Colors.white,
                )
              else
                for (final record in records)
                  ManagementRecordCard(
                    record,
                    catalog,
                    key: Key('workflow-card-${record.id}'),
                    description: verification,
                    overlayBadges: verification,
                    publication: !verification,
                    action: verification
                        ? 'Open Verification Preview'
                        : 'Open Publication Preview',
                    route: widget.kind.detailRoute(record.id),
                  ),
            ],
          ),
        ],
      );
    },
  );
}

class WorkflowDetailScreen extends StatefulWidget {
  const WorkflowDetailScreen({
    required this.kind,
    required this.recordId,
    super.key,
  });
  final WorkflowKind kind;
  final String recordId;
  @override
  State<WorkflowDetailScreen> createState() => _WorkflowDetailScreenState();
}

class _WorkflowDetailScreenState extends State<WorkflowDetailScreen> {
  final _notes = TextEditingController();
  final _summaryKey = GlobalKey(), _optionKey = GlobalKey();
  String? _selection;
  final Set<int> _checks = {};
  String _error = '', _feedback = '';
  WorkflowPreview? _preview;
  bool _completed = false;
  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  void _open(AdminExamples examples) {
    FocusManager.instance.primaryFocus?.unfocus();
    if (_selection == null) {
      setState(
        () => _error = widget.kind == WorkflowKind.verification
            ? 'Choose a proposed review outcome for this preview.'
            : 'Choose a proposed publication visibility for this preview.',
      );
      managementReveal(_optionKey);
      return;
    }
    setState(() {
      _error = '';
      _completed = false;
      _preview = WorkflowPreview(
        widget.kind,
        widget.recordId,
        _selection!,
        List.generate(examples.checklist.length, _checks.contains),
        _notes.text,
      );
    });
    managementReveal(_summaryKey);
  }

  @override
  Widget build(BuildContext context) => ManagementGate(
    builder: (context, catalog) {
      final verification = widget.kind == WorkflowKind.verification;
      final record = catalog.records.find(widget.recordId);
      if (record == null) {
        return ManagementFrame(
          active: widget.kind.title,
          children: [
            const AdminHeading('Pilot record not available'),
            AdminCopy(
              verification
                  ? 'This record is not part of the local verification preview. No live verification service is connected.'
                  : 'This record is not part of the local publication preview. No live publication workflow is connected.',
            ),
            managementBack(
              context,
              verification
                  ? 'Back to Verification Manager'
                  : 'Back to Status Manager',
              widget.kind.route,
            ),
          ],
        );
      }
      final examples = catalog.examples;
      return ManagementFrame(
        active: widget.kind.title,
        title: widget.kind.detailTitle,
        actions: _preview == null
            ? SafeArea(
                top: false,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  color: context.heritage.parchment,
                  child: MediaAction(
                    widget.kind.action,
                    key: const Key('workflow-preview'),
                    icon: 'eye',
                    background: adminCoral,
                    foreground: Colors.white,
                    center: true,
                    onPressed: () => _open(examples),
                  ),
                ),
              )
            : null,
        children: [
          managementBack(
            context,
            verification
                ? 'Back to Verification Manager'
                : 'Back to Status Manager',
            widget.kind.route,
          ),
          ManagementTitle(
            widget.kind.detailTitle,
            verification ? 'যাচাইয়ের প্রিভিউ' : 'প্রকাশনা প্রিভিউ',
          ),
          ManagementNotice(
            verification
                ? 'This preview does not officially verify or publish a record.'
                : 'Local preview only — no visibility changes will be saved or published.',
            icon: 'shield',
          ),
          ManagementRecordCard(
            record,
            catalog,
            inset: !verification,
            overlayBadges: !verification,
            showStatus: verification,
            bodyNote: verification
                ? null
                : 'Local pilot record — no official registry designation, publication state or reviewer permissions are established by this preview.',
          ),
          if (verification)
            ManagementSection(
              'Supporting Information',
              children: [
                ManagementNotice(
                  record.fields[RecordField.description],
                  heading: 'Existing Record Description',
                  icon: 'book-open',
                  color: adminBlue,
                ),
                const ManagementNotice(
                  'The photograph shown above is the existing local pilot image. It does not establish verification.',
                  heading: 'Existing Record Photograph',
                  icon: 'gallery',
                  color: adminBlue,
                ),
                ManagementNotice(
                  record.href == null
                      ? 'A public heritage dossier is not available for this pilot record yet.'
                      : 'Supporting information is available through the heritage dossier. Source review remains separate from official verification.',
                  heading: 'Supporting References',
                  icon: 'book-open',
                  color: adminBlue,
                ),
                const ManagementNotice(
                  'Further local evidence may still be required.',
                  heading: 'Local Verification Note',
                  icon: 'check',
                  color: adminBlue,
                ),
                MediaAction(
                  'Open Heritage Record',
                  icon: 'building',
                  onPressed: () {
                    if (record.href != null) {
                      context.push(record.href!);
                    } else {
                      setState(
                        () => _feedback =
                            '${record.fields[RecordField.title]} detail will be available in a later build step. No record was changed.',
                      );
                    }
                  },
                ),
                MediaAction(
                  'Open Record Edit Preview',
                  icon: 'edit',
                  onPressed: () => context.push(record.editRoute),
                ),
                if (_feedback.isNotEmpty)
                  Semantics(
                    liveRegion: true,
                    child: ManagementNotice(_feedback),
                  ),
              ],
            )
          else
            MediaPanel(
              color: adminBlue,
              bordered: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: spaced([
                  const AdminCopy('Current content status'),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: RecordStatusBadge(record.status),
                  ),
                  const RecordMeta(
                    'Publication workflow: Not connected',
                    uppercase: false,
                  ),
                  const AdminCopy(
                    'Source review does not establish official verification. Contribution approval, verification and publication are separate decisions.',
                  ),
                ], 8),
              ),
            ),
          if (_preview == null) ...[
            if (verification)
              ManagementSection(
                'Review Checklist',
                children: [
                  const AdminCopy(
                    'Checklist selections are for this local preview only.',
                  ),
                  for (var i = 0; i < examples.checklist.length; i++)
                    ManagementChoice(
                      examples.checklist[i],
                      key: Key('verification-check-$i'),
                      selected: _checks.contains(i),
                      checkbox: true,
                      onChanged: () => setState(() {
                        if (!_checks.add(i)) _checks.remove(i);
                      }),
                    ),
                ],
              ),
            if (verification)
              ManagementSection(
                'Review Notes',
                children: [
                  ManagementField(
                    'Review Notes',
                    id: 'workflow-notes',
                    controller: _notes,
                    lines: 5,
                    hint:
                        'Explain your review or identify information still needed.',
                  ),
                  const AdminCopy(
                    'Optional notes remain in memory and are discarded when you leave or reload.',
                  ),
                ],
              ),
            if (verification)
              const ManagementNotice(
                'Contribution approval, verification and publication are separate decisions.',
                color: Color(0xFFFFDBCF),
                icon: 'shield',
              ),
            ManagementSection(
              verification
                  ? 'Proposed Review Outcome'
                  : 'Proposed publication visibility',
              key: _optionKey,
              children: [
                AdminCopy(
                  verification
                      ? 'Proposed review outcomes, not changes to the record’s current status.'
                      : 'Select a publication visibility level for this local preview. No option is selected initially.',
                ),
                for (final (index, option)
                    in (verification
                            ? examples.outcomes
                                  .map((o) => LabeledValue(o, ''))
                                  .toList()
                            : examples.visibility)
                        .indexed)
                  ManagementChoice(
                    option.label,
                    key: Key('workflow-choice-$index'),
                    description: option.description.isEmpty
                        ? null
                        : option.description,
                    selected: _selection == option.label,
                    onChanged: () => setState(() {
                      _selection = option.label;
                      _error = '';
                    }),
                  ),
                if (_error.isNotEmpty) managementError(_error),
                if (!verification)
                  const RecordMeta(
                    'Choosing an option does not configure real access permissions or server rules.',
                    uppercase: false,
                  ),
              ],
            ),
            if (!verification) ...[
              ManagementSection(
                'Publication notes (optional)',
                children: [
                  ManagementField(
                    'Publication notes (optional)',
                    id: 'workflow-notes',
                    controller: _notes,
                    lines: 3,
                    hint: 'Add context, restrictions or pilot remarks…',
                  ),
                  const AdminCopy(
                    'Notes stay in memory and are discarded when you leave or reload.',
                  ),
                ],
              ),
              const ManagementNotice(
                'Consider community consent, private residences, sensitive locations and media permission before public release.',
                heading: 'Responsible Publication Guidance',
                color: Color(0xFFFFEDE5),
                icon: 'shield',
              ),
              const RecordMeta(
                'Prototype-only media must be licensed or replaced before public production release.',
                uppercase: false,
              ),
            ],
          ] else
            MediaPanel(
              key: _summaryKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: spaced([
                  AdminHeading(
                    _completed
                        ? 'Local preview completed.'
                        : widget.kind.summary,
                  ),
                  const RecordMeta('Preview only'),
                  ManagementValues(
                    {
                      'Record': record.fields[RecordField.title],
                      if (verification)
                        'Selected Outcome': _preview!.selection
                      else
                        'Proposed Visibility': _preview!.selection,
                      'Current Content Status (Unchanged)': record.status.label,
                      if (verification)
                        'Checklist Selections':
                            '${_preview!.checks.where((v) => v).length} of ${examples.checklist.length} selected in this preview'
                      else
                        'Publication Workflow (Unchanged)': 'Not connected',
                      'Entered Notes': _preview!.notes.isEmpty
                          ? 'No notes entered.'
                          : _preview!.notes,
                    },
                    literalKeys: _preview!.notes.isEmpty
                        ? {}
                        : {'Entered Notes'},
                  ),
                  if (verification)
                    for (var i = 0; i < examples.checklist.length; i++)
                      AdminCopy(
                        '${_preview!.checks[i] ? 'Selected: ' : 'Not selected: '}${examples.checklist[i]}',
                      ),
                  ManagementNotice(
                    verification
                        ? (_completed
                              ? 'Nothing was saved, published or sent to a server. The record’s status is unchanged.'
                              : 'This is a local review outcome preview. Confirming does not verify, publish or change the record.')
                        : 'Nothing was saved, published or sent to a server. Existing records and public pages remain unchanged.',
                  ),
                  managementActions([
                    RecordButton(
                      'Edit Preview',
                      key: const Key('workflow-edit'),
                      onPressed: () {
                        setState(() {
                          _preview = null;
                          _completed = false;
                        });
                        managementReveal(_optionKey);
                      },
                    ),
                    if (!_completed)
                      RecordButton(
                        'Confirm Local Preview',
                        key: const Key('workflow-confirm'),
                        green: true,
                        onPressed: () => setState(() => _completed = true),
                      )
                    else
                      RecordButton(
                        verification
                            ? 'Return to Verification Manager'
                            : 'Return to Status Manager',
                        green: true,
                        onPressed: () => context.go(widget.kind.route),
                      ),
                  ]),
                ], 16),
              ),
            ),
        ],
      );
    },
  );
}
