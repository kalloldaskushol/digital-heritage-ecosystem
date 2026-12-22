import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/account_repository.dart';
import '../../data/connected_review_repository.dart';
import '../../data/contribution_repository.dart';
import '../../core/app_route_observer.dart';
import '../../l10n/heritage_localizations.dart';
import 'admin_widgets.dart';
import 'connected_review_widgets.dart';

class ConnectedReviewQueuePanel extends ConsumerStatefulWidget {
  const ConnectedReviewQueuePanel({required this.actor, super.key});
  final AccountIdentity actor;
  @override
  ConsumerState<ConnectedReviewQueuePanel> createState() => _QueueState();
}

class _QueueState extends ConsumerState<ConnectedReviewQueuePanel>
    with RouteAware {
  PageRoute<dynamic>? _route;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute<dynamic> && route != _route) {
      appRouteObserver.unsubscribe(this);
      _route = route;
      appRouteObserver.subscribe(this, route);
    }
  }

  @override
  void didPopNext() => setState(_load);
  late final _repository = ref.read(
    connectedReviewRepositoryProvider(widget.actor),
  );
  late Future<ReviewPage> _page;
  final _search = TextEditingController();
  final _cursors = <ContributionCursor?>[null];
  List<PilotLocation> _locations = [];
  String? _category, _area;
  ContributionState? _status;
  bool _locationError = false;
  @override
  void initState() {
    super.initState();
    _load();
    _loadLocations();
  }

  @override
  void dispose() {
    appRouteObserver.unsubscribe(this);
    _search.dispose();
    super.dispose();
  }

  void _load() {
    _page = _repository.page(_cursors.last);
  }

  Future<void> _loadLocations() async {
    try {
      final rows = await _repository.locations();
      if (mounted) setState(() => _locations = rows);
    } on Object {
      if (mounted) setState(() => _locationError = true);
    }
  }

  void _clear() => setState(() {
    _search.clear();
    _category = null;
    _area = null;
    _status = null;
  });
  String _name(String id) {
    final row = _locations.where((v) => v.id == id).firstOrNull;
    return row == null
        ? id
        : ref.watch(localeProvider)?.languageCode == 'bn'
        ? row.nameBn
        : row.nameEn;
  }

  Widget _select<T>({
    required String label,
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) => DropdownButtonFormField<T>(
    key: ValueKey('$label:$value'),
    isExpanded: true,
    initialValue: value,
    decoration: InputDecoration(
      labelText: localize(context, label),
      filled: true,
      fillColor: adminBlue,
    ),
    items: items,
    onChanged: onChanged,
  );
  Widget _action(ReviewSummary row) => AdminButton(
    'Review Contribution',
    primary: true,
    icon: 'arrow-right',
    buttonKey: Key('live-review-${row.submission.revision.id}'),
    onPressed: () =>
        context.push('/admin/review-queue/${row.submission.revision.id}'),
  );
  Widget _card(ReviewSummary row) => AdminPanel(
    children: [
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          AdminBadge(_pillar(row)),
          AdminBadge(row.submission.revision.state.label, coral: true),
        ],
      ),
      const SizedBox(height: 12),
      ReviewLiteral(row.submission.content.title, heading: true),
      const SizedBox(height: 8),
      ReviewLiteral(_name(row.submission.content.geography!['upazilaId']!)),
      const SizedBox(height: 8),
      ReviewLiteral(row.submission.revision.id),
      const SizedBox(height: 12),
      _action(row),
    ],
  );
  String _pillar(ReviewSummary row) =>
      switch (row.submission.content.category) {
        'FOOD' => 'Food',
        'CULTURE' => 'Culture',
        _ => 'Places',
      };
  Widget _table(List<ReviewSummary> rows) => AdminPanel(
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
          for (final row in rows)
            TableRow(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: ReviewLiteral(
                    row.submission.content.title,
                    heading: true,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: AdminCopy(_pillar(row)),
                ),
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: ReviewLiteral(
                    _name(row.submission.content.geography!['upazilaId']!),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: AdminCopy(
                    row.submission.revision.state.label,
                    bold: true,
                  ),
                ),
                Padding(padding: const EdgeInsets.all(8), child: _action(row)),
              ],
            ),
        ],
      ),
    ],
  );
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AdminPanel(
        children: [
          TextField(
            key: const Key('live-queue-search'),
            controller: _search,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: localize(context, 'Search this queue page'),
              hintText: localize(context, 'Search contribution titles…'),
              filled: true,
              fillColor: adminBlue,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final choice in const [
                (null, 'All'),
                ('PLACE', 'Places'),
                ('FOOD', 'Food'),
                ('CULTURE', 'Culture'),
              ])
                ChoiceChip(
                  label: HeritageText(choice.$2),
                  selected: _category == choice.$1,
                  onSelected: (_) => setState(() => _category = choice.$1),
                  showCheckmark: false,
                  selectedColor: adminDeep,
                  labelStyle: TextStyle(
                    color: _category == choice.$1 ? Colors.white : null,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 10,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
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
                    child: _select<ContributionState?>(
                      label: 'Status filter',
                      value: _status,
                      items: [
                        const DropdownMenuItem(
                          value: null,
                          child: HeritageText('All statuses'),
                        ),
                        for (final state in [
                          ContributionState.submitted,
                          ContributionState.underReview,
                        ])
                          DropdownMenuItem(
                            value: state,
                            child: HeritageText(state.label),
                          ),
                      ],
                      onChanged: (v) => setState(() => _status = v),
                    ),
                  ),
                  SizedBox(
                    width: width,
                    child: _select<String?>(
                      label: 'Area filter',
                      value: _area,
                      items: [
                        const DropdownMenuItem(
                          value: null,
                          child: HeritageText('All pilot areas'),
                        ),
                        for (final location in _locations)
                          DropdownMenuItem(
                            value: location.id,
                            child: Text(
                              _name(location.id),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (v) => setState(() => _area = v),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          const AdminCopy('Filters apply to this page.'),
          if (_locationError)
            const AdminCopy(
              'Pilot location names are unavailable. Area identifiers are shown instead.',
            ),
          const SizedBox(height: 12),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: AdminButton('Clear Filters', onPressed: _clear),
          ),
        ],
      ),
      const SizedBox(height: 16),
      Row(
        children: [
          const Expanded(child: AdminHeading('Contribution Queue')),
          IconButton(
            key: const Key('refresh-review-queue'),
            tooltip: localize(context, 'Refresh queue'),
            icon: const Icon(Icons.refresh),
            onPressed: () => setState(_load),
          ),
        ],
      ),
      const SizedBox(height: 12),
      FutureBuilder<ReviewPage>(
        future: _page,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const AdminPanel(
              children: [AdminCopy('Loading authorized submissions…')],
            );
          }
          if (snapshot.hasError) {
            return AdminPanel(
              children: [AdminFeedback(reviewFeedback(snapshot.error!))],
            );
          }
          final page = snapshot.data!;
          final rows = page.items.where((row) {
            final item = row.submission;
            return (_category == null || item.content.category == _category) &&
                (_status == null || item.revision.state == _status) &&
                (_area == null ||
                    item.content.geography!['upazilaId'] == _area) &&
                item.content.title.toLowerCase().contains(
                  _search.text.trim().toLowerCase(),
                );
          }).toList();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (rows.isEmpty)
                const AdminPanel(
                  title: 'No submissions on this queue page',
                  children: [
                    AdminCopy(
                      'There may be no pending submissions in your assigned area, no review permission assigned, or no matches for these page filters. Your own submissions never appear here.',
                    ),
                  ],
                )
              else if (MediaQuery.sizeOf(context).width >= 1024)
                _table(rows)
              else
                adminStack([for (final row in rows) _card(row)]),
              if (_cursors.length > 1 || page.cursor != null) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (_cursors.length > 1)
                      AdminButton(
                        'Previous',
                        onPressed: () => setState(() {
                          _cursors.removeLast();
                          _load();
                        }),
                      ),
                    if (page.cursor != null)
                      AdminButton(
                        'Next',
                        primary: true,
                        onPressed: () => setState(() {
                          _cursors.add(page.cursor);
                          _load();
                        }),
                      ),
                  ],
                ),
              ],
            ],
          );
        },
      ),
    ],
  );
}
