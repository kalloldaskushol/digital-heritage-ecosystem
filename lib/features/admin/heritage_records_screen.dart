import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/heritage_theme.dart';
import '../../data/admin_records.dart';
import '../../data/contribution_repository.dart';
import '../../l10n/heritage_localizations.dart';
import '../shared/reference_icon.dart';
import 'admin_widgets.dart';
import 'records_widgets.dart';
import 'connected_record_widgets.dart';
import 'admin_routes.dart';

class HeritageRecordsScreen extends ConsumerStatefulWidget {
  const HeritageRecordsScreen({this.embedded = false, super.key});
  final bool embedded;
  @override
  ConsumerState<HeritageRecordsScreen> createState() =>
      _HeritageRecordsScreenState();
}

class _HeritageRecordsScreenState extends ConsumerState<HeritageRecordsScreen> {
  final _search = TextEditingController();
  final _scroll = ScrollController();
  RecordPillar? _pillar;
  String? _area;
  RecordContentStatus? _status;
  String _feedback = '';
  @override
  void dispose() {
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _clear() => setState(() {
    _search.clear();
    _pillar = null;
    _area = null;
    _status = null;
    _feedback = '';
  });
  void _notice(String message) {
    setState(() => _feedback = message);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) => AdminRecordsGate(
    builder: (context, catalog) {
      final records = catalog.filter(
        RecordFilters(
          search: _search.text,
          pillar: _pillar,
          area: _area,
          status: _status,
        ),
      );
      return AdminScaffold(
        embedded: widget.embedded,
        footer: const RecordsFooter(),
        footerNotice: const RecordsFooterNotice(),
        active: 'Heritage Records',
        scrollController: _scroll,
        onDeferred: (label) => _notice(adminDeferredMessage(label)),
        children: [
          if (!widget.embedded &&
              ref.watch(contributionGatewayProvider) != null)
            const RecordSourceNavigation(account: false),
          if (_feedback.isNotEmpty) AdminFeedback(_feedback),
          const RecordTitlePanel(
            title: 'Heritage Records',
            bangla: 'ঐতিহ্য রেকর্ড',
            eyebrow: 'Pilot archive',
            description: 'Browse the pilot’s Places, Food and Culture records.',
            notice:
                'Local prototype records. Editing opens a preview and does not change published content.',
          ),
          AdminPanel(
            radius: 12,
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  final search = TextField(
                    key: const Key('record-search'),
                    controller: _search,
                    onChanged: (_) => setState(() {}),
                    style: const TextStyle(fontSize: 14, height: 24 / 14),
                    decoration: InputDecoration(
                      labelText: localize(context, 'Search title or location'),
                      hintText: localize(context, 'Search title or location'),
                      floatingLabelBehavior: FloatingLabelBehavior.never,
                      hintStyle: const TextStyle(
                        fontSize: 14,
                        height: 24 / 14,
                        letterSpacing: 0,
                      ),
                      labelStyle: const TextStyle(
                        fontSize: 14,
                        height: 24 / 14,
                        letterSpacing: 0,
                      ),
                      contentPadding: const EdgeInsets.all(12),
                      constraints: const BoxConstraints(minHeight: 50),
                      fillColor: adminBlue,
                      filled: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                      prefixIcon: const Padding(
                        padding: EdgeInsets.all(12),
                        child: ReferenceIcon('search', size: 20),
                      ),
                    ),
                  );
                  final pillars = Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final pillar in <RecordPillar?>[
                        null,
                        ...RecordPillar.values,
                      ])
                        Semantics(
                          selected: pillar == _pillar,
                          child: TextButton(
                            key: Key('record-pillar-${pillar?.name ?? 'all'}'),
                            onPressed: () => setState(() => _pillar = pillar),
                            style: TextButton.styleFrom(
                              minimumSize: const Size(48, 48),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              backgroundColor: _pillar == pillar
                                  ? adminDeep
                                  : adminBlue,
                              foregroundColor: _pillar == pillar
                                  ? Colors.white
                                  : context.heritage.heritage,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ReferenceIcon(
                                  pillar?.icon ?? 'dashboard',
                                  size: 16,
                                ),
                                const SizedBox(width: 6),
                                HeritageText(
                                  pillar?.label ?? 'All Pillars',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    height: 2,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  );
                  return MediaQuery.sizeOf(context).width >= 1280 &&
                          MediaQuery.textScalerOf(context).scale(1) <= 1.3
                      ? Row(
                          children: [
                            Expanded(child: search),
                            const SizedBox(width: 12),
                            pillars,
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            search,
                            const SizedBox(height: 12),
                            pillars,
                          ],
                        );
                },
              ),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, constraints) {
                  final clear = RecordButton(
                    'Clear Filters',
                    key: const Key('record-clear'),
                    icon: 'history',
                    plain: true,
                    onPressed: _clear,
                  );
                  final inline =
                      constraints.maxWidth >= 450 &&
                      MediaQuery.textScalerOf(context).scale(1) <= 1.3;
                  final width = inline
                      ? (constraints.maxWidth - 144 - 24) / 2
                      : constraints.maxWidth >= 270 &&
                            MediaQuery.textScalerOf(context).scale(1) <= 1.3
                      ? (constraints.maxWidth - 12) / 2
                      : constraints.maxWidth;
                  return Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 12,
                    runSpacing: 12,
                    crossAxisAlignment: WrapCrossAlignment.end,
                    children: [
                      SizedBox(
                        width: width,
                        child: _select<String>(
                          label: 'Area',
                          semantics: 'Record area filter',
                          key: ValueKey('record-area-${_area ?? 'all'}'),
                          value: _area,
                          values: {
                            null: 'All Pilot Areas',
                            for (final area in catalog.areas) area: area,
                          },
                          onChanged: (value) => setState(() => _area = value),
                        ),
                      ),
                      SizedBox(
                        width: width,
                        child: _select<RecordContentStatus>(
                          label: 'Record status',
                          semantics: 'Record status filter',
                          key: ValueKey(
                            'record-status-${_status?.name ?? 'all'}',
                          ),
                          value: _status,
                          values: {
                            null: 'All Statuses',
                            for (final status in RecordContentStatus.values)
                              status: status.label,
                          },
                          onChanged: (value) => setState(() => _status = value),
                        ),
                      ),
                      SizedBox(width: 144, child: clear),
                    ],
                  );
                },
              ),
            ],
          ),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const AdminHeading('Records Directory'),
              Semantics(
                liveRegion: true,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFC1ECD4),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: RecordMeta(
                    '${records.length} of ${catalog.records.length} prototype records',
                    color: adminDeep,
                    uppercase: false,
                  ),
                ),
              ),
            ],
          ),
          if (records.isEmpty)
            AdminPanel(
              radius: 12,
              children: [
                const Center(child: ReferenceIcon('search', size: 32)),
                const SizedBox(height: 12),
                const Center(child: AdminHeading('No matching records')),
                const SizedBox(height: 12),
                const AdminCopy(
                  'Try another search or clear your filters.',
                  center: true,
                ),
                const SizedBox(height: 12),
                RecordButton('Clear Filters', onPressed: _clear),
              ],
            )
          else if (MediaQuery.sizeOf(context).width >= 1024)
            _table(context, records)
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final record in records) ...[
                  _card(context, record),
                  const SizedBox(height: 12),
                ],
              ],
            ),
        ],
      );
    },
  );

  Widget _card(BuildContext context, AdminHeritageRecord record) => Semantics(
    container: true,
    explicitChildNodes: true,
    label: localize(context, record.fields[RecordField.title]),
    child: AdminPanel(
      key: ValueKey('record-card-${record.id}'),
      radius: 12,
      children: [
        LayoutBuilder(
          builder: (context, constraints) => Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            children: [
              RecordPillarBadge(record.pillar),
              RecordStatusBadge(record.status),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AdminHeading(record.fields[RecordField.title]),
        if (record.fields[RecordField.titleBangla].isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            record.fields[RecordField.titleBangla],
            style: context.bangla.copyWith(
              fontSize: 14,
              height: 24 / 14,
              color: const Color(0xFF59615C),
            ),
          ),
        ],
        const SizedBox(height: 4),
        _location(record.location),
        const SizedBox(height: 12),
        _actions(context, record),
      ],
    ),
  );

  Widget _location(String text) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Padding(
        padding: EdgeInsets.only(top: 4),
        child: ReferenceIcon('location', size: 16, color: adminCoral),
      ),
      const SizedBox(width: 6),
      Expanded(child: AdminCopy(text)),
    ],
  );

  Widget _actions(BuildContext context, AdminHeritageRecord record) {
    final actions = [
      Semantics(
        label: localize(
          context,
          'View Record: ${record.fields[RecordField.title]}',
        ),
        child: RecordButton(
          'View Record',
          compact: true,
          key: ValueKey('record-view-${record.id}'),
          icon: 'eye',
          onPressed: () => record.href == null
              ? _notice(
                  '${record.fields[RecordField.title]} detail will be available in a later build step. No record was changed.',
                )
              : context.go(recordWorkspacePath(record.id, demo: true)),
        ),
      ),
      Semantics(
        label: localize(
          context,
          'Edit Preview: ${record.fields[RecordField.title]}',
        ),
        child: RecordButton(
          'Edit Preview',
          compact: true,
          key: ValueKey('record-edit-${record.id}'),
          icon: 'edit',
          primary: true,
          onPressed: () => context.go(
            recordWorkspacePath(record.id, demo: true, editing: true),
          ),
        ),
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) =>
          (MediaQuery.sizeOf(context).width >= 1024 &&
                  MediaQuery.sizeOf(context).width < 1280) ||
              (MediaQuery.textScalerOf(context).scale(1) > 1.3 &&
                  constraints.maxWidth < 380)
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                actions.first,
                const SizedBox(height: 8),
                actions.last,
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: actions.first),
                const SizedBox(width: 8),
                Expanded(child: actions.last),
              ],
            ),
    );
  }

  Widget _table(BuildContext context, List<AdminHeritageRecord> records) =>
      Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE5E8EE)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Table(
          columnWidths: const {
            0: FlexColumnWidth(28),
            1: FlexColumnWidth(11),
            2: FlexColumnWidth(18),
            3: FlexColumnWidth(17),
            4: FlexColumnWidth(26),
          },
          border: const TableBorder(
            horizontalInside: BorderSide(color: Color(0xFFE5E8EE)),
          ),
          defaultVerticalAlignment: TableCellVerticalAlignment.top,
          children: [
            TableRow(
              decoration: const BoxDecoration(color: adminBlue),
              children: [
                for (final label in [
                  'Record title',
                  'Pillar',
                  'Geographic location',
                  'Record status',
                  'Actions',
                ])
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: RecordMeta(label, color: context.heritage.heritage),
                  ),
              ],
            ),
            for (final record in records)
              TableRow(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 20,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        HeritageText(
                          record.fields[RecordField.title],
                          style: context.serif.copyWith(
                            fontSize: 16,
                            height: 1.75,
                            fontWeight: FontWeight.w600,
                            color: adminDeep,
                          ),
                        ),
                        if (record.fields[RecordField.titleBangla].isNotEmpty)
                          Text(
                            record.fields[RecordField.titleBangla],
                            style: context.bangla.copyWith(
                              fontSize: 12,
                              height: 2,
                              color: const Color(0xFF59615C),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 20,
                    ),
                    child: RecordPillarBadge(record.pillar),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 20,
                    ),
                    child: AdminCopy(record.location),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 20,
                    ),
                    child: RecordStatusBadge(record.status),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 20,
                    ),
                    child: _actions(context, record),
                  ),
                ],
              ),
          ],
        ),
      );
}

Widget _select<T>({
  required String label,
  required String semantics,
  required Key key,
  required T? value,
  required Map<T?, String> values,
  required ValueChanged<T?> onChanged,
}) => Builder(
  builder: (context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      RecordMeta(label),
      const SizedBox(height: 4),
      DropdownButtonFormField<T>(
        key: key,
        initialValue: value,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: localize(context, semantics),
          floatingLabelBehavior: FloatingLabelBehavior.never,
          fillColor: adminBlue,
          filled: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide.none,
          ),
        ),
        style: const TextStyle(
          fontSize: 12,
          height: 2,
          color: Color(0xFF172019),
        ),
        items: [
          for (final entry in values.entries)
            DropdownMenuItem<T>(
              value: entry.key,
              child: HeritageText(entry.value),
            ),
        ],
        onChanged: onChanged,
      ),
    ],
  ),
);
