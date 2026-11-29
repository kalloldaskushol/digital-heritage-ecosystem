import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/heritage_theme.dart';
import '../../data/admin_review.dart';
import '../../l10n/heritage_localizations.dart';
import '../shared/app_chrome.dart';
import '../shared/reference_icon.dart';
import 'admin_widgets.dart';

class ReviewQueueScreen extends StatefulWidget {
  const ReviewQueueScreen({
    this.samplePreview = false,
    this.embedded = false,
    super.key,
  });
  final bool samplePreview;
  final bool embedded;
  @override
  State<ReviewQueueScreen> createState() => _ReviewQueueScreenState();
}

class _ReviewQueueScreenState extends State<ReviewQueueScreen> {
  final _search = TextEditingController();
  ReviewPillar? _pillar;
  ReviewStatus? _status;
  String _area = 'all', _feedback = '';
  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() => setState(() {
    _search.clear();
    _pillar = null;
    _status = null;
    _area = 'all';
    _feedback = '';
  });
  @override
  Widget build(BuildContext context) => AdminCatalogGate(
    builder: (context, admin) => CatalogGate(
      builder: (context, catalog) {
        final samples = filterReviewQueue(
          widget.samplePreview ? admin.samples : [],
          ReviewQueueFilters(
            search: _search.text,
            pillar: _pillar,
            status: _status,
            area: _area,
          ),
        );
        return AdminScaffold(
          embedded: widget.embedded,
          active: 'Review Queue',
          onDeferred: (label) =>
              setState(() => _feedback = adminDeferredMessage(label)),
          children: [
            if (!widget.embedded)
              const Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  AdminBadge('Sylhet Pilot · Prototype workspace'),
                  AdminBadge('No scope assigned'),
                ],
              ),
            if (!widget.embedded)
              const AdminHero(
                title: 'Review Queue',
                bangla: 'পর্যালোচনা তালিকা',
                description:
                    'Review contributions before they become heritage records.',
              ),
            AdminNotice(
              widget.samplePreview
                  ? 'Sample contributions — preview only'
                  : 'Prototype workspace — no live submissions or administrative permissions are connected.',
              widget.samplePreview
                  ? 'Illustrative preview of incoming contributions. No real contributor identities, tracking numbers, dates or reviewer decisions are shown. These are not your saved drafts or actual submissions.'
                  : 'Contributions will appear when submission services are connected. Viewing this workspace does not grant review access.',
              warning: widget.samplePreview,
              footer: LayoutBuilder(
                builder: (context, constraints) {
                  const scope = AdminCopy('Sylhet Pilot · No scope assigned.');
                  if (!widget.samplePreview) return scope;
                  final back = TextButton.icon(
                    onPressed: () => context.go('/admin/review-queue'),
                    style: TextButton.styleFrom(
                      foregroundColor: adminCoral,
                      minimumSize: const Size(48, 48),
                      padding: EdgeInsets.zero,
                    ),
                    icon: const ReferenceIcon('arrow-left', size: 16),
                    label: const HeritageText(
                      'Back to disconnected queue',
                      style: TextStyle(fontSize: 12),
                    ),
                  );
                  return Wrap(
                    spacing: 16,
                    runSpacing: 4,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [scope, back],
                  );
                },
              ),
            ),
            AdminPanel(
              children: [
                TextField(
                  key: const Key('queue-search'),
                  controller: _search,
                  onChanged: (_) => setState(() => _feedback = ''),
                  style: const TextStyle(fontSize: 14),
                  decoration: InputDecoration(
                    labelText: localize(context, 'Search contributions'),
                    floatingLabelBehavior: FloatingLabelBehavior.never,
                    hintText: localize(context, 'Search contributions…'),
                    filled: true,
                    fillColor: adminBlue,
                    prefixIcon: const Padding(
                      padding: EdgeInsets.all(14),
                      child: ReferenceIcon('search', size: 20),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final pillar in <ReviewPillar?>[
                      null,
                      ReviewPillar.food,
                      ReviewPillar.places,
                      ReviewPillar.culture,
                    ])
                      ChoiceChip(
                        key: Key('queue-pillar-${pillar?.name ?? 'all'}'),
                        selected: _pillar == pillar,
                        onSelected: (_) => setState(() {
                          _pillar = pillar;
                          _feedback = '';
                        }),
                        showCheckmark: false,
                        side: BorderSide.none,
                        selectedColor: adminDeep,
                        backgroundColor: adminBlue,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 10,
                        ),
                        avatar: pillar == null
                            ? null
                            : ReferenceIcon(
                                switch (pillar) {
                                  ReviewPillar.food => 'bowl',
                                  ReviewPillar.places => 'building',
                                  ReviewPillar.culture => 'community',
                                },
                                size: 16,
                                color: _pillar == pillar
                                    ? Colors.white
                                    : context.heritage.heritage,
                              ),
                        label: HeritageText(
                          pillar?.label ?? 'All',
                          style: TextStyle(
                            fontSize: 12,
                            height: 2,
                            fontWeight: FontWeight.w600,
                            color: _pillar == pillar
                                ? Colors.white
                                : context.heritage.heritage,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth >= 380
                        ? (constraints.maxWidth - 12) / 2
                        : constraints.maxWidth;
                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        SizedBox(
                          width: width,
                          child: _select<ReviewStatus?>(
                            key: ValueKey('queue-status-${_status?.name}'),
                            label: 'Status filter',
                            value: _status,
                            items: [
                              const DropdownMenuItem(
                                value: null,
                                child: HeritageText('All statuses'),
                              ),
                              for (final status in ReviewStatus.values)
                                DropdownMenuItem(
                                  value: status,
                                  child: HeritageText(status.label),
                                ),
                            ],
                            onChanged: (value) =>
                                setState(() => _status = value),
                          ),
                        ),
                        SizedBox(
                          width: width,
                          child: _select<String>(
                            key: ValueKey('queue-area-$_area'),
                            label: 'Area filter',
                            value: _area,
                            items: [
                              const DropdownMenuItem(
                                value: 'all',
                                child: HeritageText('All pilot areas'),
                              ),
                              const DropdownMenuItem(
                                value: 'sylhet-pilot',
                                child: HeritageText('Sylhet Pilot'),
                              ),
                              for (final location in catalog.locations)
                                DropdownMenuItem(
                                  value: location.id,
                                  child: HeritageText(location.area),
                                ),
                            ],
                            onChanged: (value) =>
                                setState(() => _area = value ?? 'all'),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: AdminButton(
                    'Clear Filters',
                    icon: 'history',
                    buttonKey: const Key('queue-clear'),
                    onPressed: _clear,
                  ),
                ),
              ],
            ),
            if (_feedback.isNotEmpty) AdminFeedback(_feedback),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 12,
              runSpacing: 4,
              children: [
                AdminHeading(
                  widget.samplePreview
                      ? 'Sample contributions'
                      : 'Contribution Queue',
                ),
                Semantics(
                  liveRegion: true,
                  child: AdminCopy(
                    widget.samplePreview
                        ? 'Showing ${samples.length} of 3 sample contributions'
                        : 'Queue disconnected · Count unavailable',
                  ),
                ),
              ],
            ),
            if (!widget.samplePreview)
              AdminPanel(
                children: [
                  const Center(child: ReferenceIcon('archive', size: 64)),
                  const SizedBox(height: 16),
                  const AdminHeading('No live review queue is connected.'),
                  const SizedBox(height: 12),
                  const AdminCopy(
                    'Citizen contributions will appear here when submission services are connected. Review access depends on assigned scope and permissions.',
                  ),
                  const SizedBox(height: 16),
                  AdminButton(
                    'View illustrative samples',
                    buttonKey: const Key('queue-show-samples'),
                    icon: 'arrow-right',
                    onPressed: () =>
                        context.go('/admin/review-queue?preview=samples'),
                  ),
                ],
              )
            else if (samples.isEmpty)
              AdminPanel(
                title: 'No matching sample contributions',
                children: [
                  const AdminCopy(
                    'Try another search or clear your filters. Sample locations are regional placeholders, not assigned local areas.',
                  ),
                  const SizedBox(height: 16),
                  AdminButton('Clear Filters', onPressed: _clear),
                ],
              )
            else if (MediaQuery.sizeOf(context).width >= 1024)
              _table(context, samples)
            else
              adminStack([
                for (final sample in samples) _sampleCard(context, sample),
              ]),
            if (widget.samplePreview)
              const AdminCopy(
                'Review decisions belong in the individual review screen. No review or publication actions are connected here.',
                center: true,
              ),
            const AdminPanel(
              title: 'Reviewer Guidelines & Protocol',
              icon: 'shield',
              color: adminNoticeBlue,
              children: [
                AdminCopy('Approval and publication are separate decisions.'),
                SizedBox(height: 12),
                AdminCopy(
                  'Review access depends on assigned scope and permissions.',
                ),
                SizedBox(height: 12),
                AdminCopy(
                  'Sensitive cultural information may require restricted visibility.',
                ),
                SizedBox(height: 12),
                AdminCopy(
                  'Only Super Admin can assign geographic scope and permissions.',
                ),
              ],
            ),
          ],
        );
      },
    ),
  );
  Widget _sampleCard(
    BuildContext context,
    ReviewQueueSample sample,
  ) => AdminPanel(
    children: [
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: 8,
        runSpacing: 8,
        children: [
          AdminBadge(sample.pillar.label),
          AdminBadge(
            sample.status.label,
            coral:
                sample.status == ReviewStatus.underReview ||
                sample.status == ReviewStatus.changesRequested,
          ),
        ],
      ),
      const SizedBox(height: 12),
      AdminCopy(
        '${localize(context, 'Sample contribution ·')} ${localize(context, sample.location)}',
      ),
      const SizedBox(height: 4),
      AdminHeading(sample.title),
      const SizedBox(height: 4),
      AdminCopy(sample.description),
      const SizedBox(height: 12),
      AdminPanel(
        radius: 8,
        color: adminBlue,
        children: [AdminCopy(sample.note)],
      ),
      const SizedBox(height: 12),
      _action(context, sample),
    ],
  );
  Widget _action(BuildContext context, ReviewQueueSample sample) => Semantics(
    label: localize(context, 'Review Contribution: ${sample.title}'),
    child: AdminButton(
      'Review Contribution',
      primary: true,
      icon: 'arrow-right',
      buttonKey: Key('review-${sample.key}'),
      onPressed: () => context.push('/admin/review-queue/${sample.key}'),
    ),
  );
  Widget _table(BuildContext context, List<ReviewQueueSample> samples) =>
      AdminPanel(
        radius: 12,
        children: [
          Table(
            columnWidths: const {
              0: FlexColumnWidth(31),
              1: FlexColumnWidth(12),
              2: FlexColumnWidth(14),
              3: FlexColumnWidth(18),
              4: FlexColumnWidth(25),
            },
            defaultVerticalAlignment: TableCellVerticalAlignment.top,
            border: const TableBorder(
              horizontalInside: BorderSide(color: Color(0xFFE5E8EE)),
            ),
            children: [
              TableRow(
                decoration: const BoxDecoration(color: adminBlue),
                children: [
                  for (final label in [
                    'Contribution title',
                    'Pillar',
                    'Location',
                    'Status',
                    'Action',
                  ])
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: AdminCopy(label, bold: true),
                    ),
                ],
              ),
              for (final sample in samples)
                TableRow(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AdminHeading(sample.title),
                          const SizedBox(height: 8),
                          AdminCopy(sample.note),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: AdminBadge(sample.pillar.label),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: AdminCopy(sample.location),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: AdminBadge(sample.status.label),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: _action(context, sample),
                    ),
                  ],
                ),
            ],
          ),
        ],
      );
}

Widget _select<T>({
  required Key key,
  required String label,
  required T value,
  required List<DropdownMenuItem<T>> items,
  required ValueChanged<T?> onChanged,
}) => Builder(
  builder: (context) => DropdownButtonFormField<T>(
    key: key,
    initialValue: value,
    isExpanded: true,
    items: items,
    onChanged: onChanged,
    decoration: InputDecoration(
      labelText: localize(context, label),
      filled: true,
      fillColor: adminBlue,
    ),
  ),
);
