import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/account_repository.dart';
import '../../data/connected_record_repository.dart';
import '../../data/contribution_repository.dart';
import '../../l10n/heritage_localizations.dart';
import 'admin_widgets.dart';
import 'connected_record_widgets.dart';
import 'connected_review_widgets.dart' show ReviewLiteral;

class ConnectedRecordsScreen extends StatelessWidget {
  const ConnectedRecordsScreen({super.key});
  @override
  Widget build(BuildContext context) => ConnectedRecordLayout(
    children: [
      AccountRecordAccess(
        next: GoRouterState.of(context).uri.toString(),
        builder: (actor) => _Directory(actor: actor),
      ),
    ],
  );
}

class _Directory extends ConsumerStatefulWidget {
  const _Directory({required this.actor});
  final AccountIdentity actor;
  @override
  ConsumerState<_Directory> createState() => _DirectoryState();
}

class _DirectoryState extends ConsumerState<_Directory> {
  late final _repository = ref.read(
    connectedRecordRepositoryProvider(widget.actor),
  );
  late Future<AccountRecordPage> _page;
  final _search = TextEditingController();
  final _cursors = <ContributionCursor?>[null];
  String? _category;
  List<PilotLocation> _locations = [];
  bool _locationError = false;
  @override
  void initState() {
    super.initState();
    _load();
    _loadLocations();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _load() => _page = _repository.page(_cursors.last);
  Future<void> _loadLocations() async {
    try {
      final rows = await _repository.locations();
      if (mounted) setState(() => _locations = rows);
    } on Object {
      if (mounted) setState(() => _locationError = true);
    }
  }

  String _area(String id) {
    final row = _locations.where((v) => v.id == id).firstOrNull;
    return row == null
        ? id
        : ref.watch(localeProvider)?.languageCode == 'bn'
        ? row.nameBn
        : row.nameEn;
  }

  String _pillar(String category) => switch (category) {
    'PLACE' => 'Places',
    'FOOD' => 'Food',
    _ => 'Culture',
  };
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AdminPanel(
        radius: 12,
        children: [
          const AdminCopy(
            'Search and filters apply to this page of up to ten account records.',
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('account-record-search'),
            controller: _search,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: localize(context, 'Search this records page'),
              filled: true,
              fillColor: adminBlue,
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String?>(
            key: const Key('account-record-pillar'),
            initialValue: _category,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: localize(context, 'Record pillar'),
              filled: true,
              fillColor: adminBlue,
            ),
            items: [
              const DropdownMenuItem(
                value: null,
                child: HeritageText('All Pillars'),
              ),
              for (final category in ['PLACE', 'FOOD', 'CULTURE'])
                DropdownMenuItem(
                  value: category,
                  child: HeritageText(_pillar(category)),
                ),
            ],
            onChanged: (v) => setState(() => _category = v),
          ),
          const SizedBox(height: 12),
          if (_locationError)
            const AdminCopy(
              'Pilot location names are unavailable. Area identifiers are shown instead.',
            ),
          AdminButton(
            'Reload account records',
            onPressed: () => setState(() {
              _cursors
                ..clear()
                ..add(null);
              _load();
            }),
          ),
        ],
      ),
      const SizedBox(height: 16),
      FutureBuilder<AccountRecordPage>(
        future: _page,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const AdminPanel(
              children: [AdminCopy('Loading account records…')],
            );
          }
          if (snapshot.hasError) {
            return AdminPanel(
              children: [
                AdminFeedback(recordFeedback(snapshot.error!)),
                AdminButton('Try again', onPressed: () => setState(_load)),
              ],
            );
          }
          final page = snapshot.data!;
          final rows = page.items.where((v) {
            final location = _locations
                .where((l) => l.id == v.upazilaId)
                .firstOrNull;
            return (_category == null || v.category == _category) &&
                bilingualMatches([
                  v.title,
                  v.titleBangla,
                  location?.nameEn ?? '',
                  location?.nameBn ?? '',
                  _pillar(v.category),
                ], _search.text);
          }).toList();
          return adminStack([
            if (rows.isEmpty)
              const AdminPanel(
                title: 'No account records on this page',
                children: [
                  AdminCopy(
                    'Only approved candidates in your maintenance area appear here. Review permission alone does not grant maintenance access. Demo records are still available separately.',
                  ),
                ],
              ),
            for (final row in rows)
              AdminPanel(
                radius: 12,
                children: [
                  const Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      AdminBadge('Under Review', coral: true),
                      AdminBadge('Not Published'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ReviewLiteral(row.title, heading: true),
                  if (row.titleBangla.isNotEmpty)
                    ReviewLiteral(row.titleBangla),
                  const SizedBox(height: 8),
                  ReviewLiteral(_area(row.upazilaId)),
                  const SizedBox(height: 8),
                  Text(
                    '${localize(context, 'Revision')} ${row.revision.version}',
                  ),
                  const SizedBox(height: 12),
                  AdminButton(
                    'Open Account Record',
                    primary: true,
                    buttonKey: Key('open-account-record-${row.revision.id}'),
                    onPressed: () =>
                        context.push(accountRecordPath(row.revision.id)),
                  ),
                ],
              ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                AdminButton(
                  'Previous',
                  onPressed: _cursors.length > 1
                      ? () => setState(() {
                          _cursors.removeLast();
                          _load();
                        })
                      : null,
                ),
                AdminButton(
                  'Next',
                  onPressed: page.cursor == null
                      ? null
                      : () => setState(() {
                          _cursors.add(page.cursor);
                          _load();
                        }),
                ),
              ],
            ),
          ]);
        },
      ),
    ],
  );
}
