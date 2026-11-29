import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/heritage_theme.dart';
import '../../data/citizen_workspace.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../l10n/heritage_localizations.dart';
import '../discovery/discovery_widgets.dart';
import '../shared/app_chrome.dart';
import '../shared/reference_icon.dart';
import 'workspace_widgets.dart';

class SavedHeritageScreen extends ConsumerStatefulWidget {
  const SavedHeritageScreen({super.key});
  @override
  ConsumerState<SavedHeritageScreen> createState() =>
      _SavedHeritageScreenState();
}

class _SavedHeritageScreenState extends ConsumerState<SavedHeritageScreen> {
  final _query = TextEditingController();
  SavedKind? _kind;
  bool _ready = false;
  @override
  void initState() {
    super.initState();
    ref.read(bookmarksProvider.notifier).ready.then((_) {
      if (mounted) setState(() => _ready = true);
    });
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _reset() {
    setState(() {
      _query.clear();
      _kind = null;
    });
  }

  @override
  Widget build(BuildContext context) => CatalogGate(
    builder: (context, catalog) {
      final records = savedRecords(catalog, ref.watch(bookmarksProvider));
      final visible = filterSavedRecords(records, _kind, _query.text);
      final available = ref.read(bookmarksProvider.notifier).storageAvailable;
      return CitizenScaffold(
        title: 'বাংলাদেশের ঐতিহ্য · Registry',
        activePath: '/registry',
        maxWidth: 1180,
        strip: available ? 'Saved locally' : 'Temporary collection',
        children: [
          WorkspaceHero(
            title: 'Saved Heritage',
            eyebrow: 'Personal collection',
            description:
                'Keep the places, food, and traditions you want to revisit.',
            trailing: HeritageText(
              _ready ? '${records.length} saved' : 'Loading…',
              style: context.mono.copyWith(
                fontSize: 10,
                color: const Color(0xFFC1ECD4),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HeritageText(
                  available
                      ? 'Saved on this device. No account required.'
                      : 'Temporary bookmarks only. Device storage is unavailable.',
                  style: const TextStyle(
                    fontSize: 11,
                    height: 1.8,
                    color: Color(0xFFC1ECD4),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  key: const Key('saved-search'),
                  controller: _query,
                  style: const TextStyle(fontSize: 12),
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: localize(context, 'Search saved heritage'),
                    hintText: localize(context, 'Search saved heritage…'),
                    filled: true,
                    fillColor: Colors.white,
                    prefixIcon: const Padding(
                      padding: EdgeInsets.all(14),
                      child: ReferenceIcon('search', size: 18),
                    ),
                    suffixIcon: _query.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: localize(
                              context,
                              'Clear saved heritage search',
                            ),
                            onPressed: () {
                              setState(_query.clear);
                            },
                            icon: const ReferenceIcon('x', size: 18),
                          ),
                  ),
                ),
              ],
            ),
          ),
          if (!available)
            const WorkspaceNotice(
              'Temporary collection',
              'Device storage is unavailable. You can still browse and save temporarily, but bookmarks may be lost when this page is reloaded.',
              warning: true,
            ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final kind in <SavedKind?>[null, ...SavedKind.values])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      key: Key('saved-filter-${kind?.name ?? 'all'}'),
                      selected: _kind == kind,
                      onSelected: (_) => setState(() => _kind = kind),
                      label: Text(
                        '${localize(context, _kindLabel(kind))} (${kind == null ? records.length : records.where((r) => r.kind == kind).length})',
                        style: TextStyle(
                          fontSize: 11,
                          color: _kind == kind
                              ? Colors.white
                              : const Color(0xFF4F5953),
                        ),
                      ),
                      selectedColor: context.heritage.heritage,
                      backgroundColor: Colors.white,
                      shape: const StadiumBorder(),
                      showCheckmark: false,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 10,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Semantics(
            liveRegion: true,
            child: WorkspaceCopy(
              '${visible.length} saved record${visible.length == 1 ? '' : 's'}',
            ),
          ),
          if (!_ready)
            const WorkspaceCard(
              children: [WorkspaceCopy('Loading your collection…')],
            )
          else if (records.isEmpty)
            WorkspaceCard(
              title: 'Your saved heritage starts here',
              description:
                  'Save records while exploring Places, Food, and Culture.',
              center: true,
              leading: const WorkspaceEmblem('bookmark', size: 80),
              children: [
                WorkspaceButton(
                  'Explore Heritage',
                  primary: true,
                  onPressed: () => context.go('/'),
                  icon: 'arrow-right',
                ),
              ],
            )
          else if (visible.isEmpty)
            WorkspaceCard(
              title: _query.text.trim().isEmpty
                  ? 'No saved records in this category'
                  : 'No saved records match your search.',
              description:
                  'Try another search or show all records in your collection.',
              center: true,
              children: [
                WorkspaceButton(
                  _query.text.trim().isEmpty
                      ? 'Show all saved'
                      : 'Clear search',
                  primary: true,
                  onPressed: _reset,
                ),
              ],
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = MediaQuery.sizeOf(context).width >= 1024
                    ? 3
                    : MediaQuery.sizeOf(context).width >= 768
                    ? 2
                    : 1;
                final width =
                    (constraints.maxWidth - (columns - 1) * 20) / columns;
                return Wrap(
                  spacing: 20,
                  runSpacing: 20,
                  children: [
                    for (final record in visible)
                      SizedBox(
                        width: width,
                        child: _card(context, catalog, record),
                      ),
                  ],
                );
              },
            ),
          const WorkspaceCopy(
            'Your personal collection, not an official heritage register.',
            center: true,
          ),
        ],
      );
    },
  );

  Widget _card(
    BuildContext context,
    HeritageCatalog catalog,
    SavedHeritageRecord record,
  ) => SurfaceCard(
    child: ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: MediaQuery.sizeOf(context).width >= 640 ? 256 : 240,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ColoredBox(
                  color: record.contain
                      ? const Color(0xFF211D18)
                      : const Color(0xFFE7EDE8),
                  child: HeritageAssetImage(
                    image: catalog.images[record.imageId]!,
                    attributionAlignment: Alignment.bottomRight,
                    fit: record.contain ? BoxFit.contain : BoxFit.cover,
                  ),
                ),
                Positioned(
                  top: 12,
                  left: 12,
                  right: 68,
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: StatusBadge(
                      '${_kindLabel(record.kind)} · ${record.category}',
                      dark: true,
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: IconButton.filled(
                    key: Key('remove-saved-${record.id}'),
                    tooltip: localize(
                      context,
                      'Remove ${record.title} from saved heritage',
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: context.heritage.terracotta,
                      minimumSize: const Size(48, 48),
                    ),
                    onPressed: () async {
                      final success = await ref
                          .read(bookmarksProvider.notifier)
                          .toggle(record.id);
                      if (!context.mounted) return;
                      showAppMessage(
                        context,
                        success
                            ? 'Removed ${record.title} from Saved Heritage.'
                            : 'Bookmarks could not be saved on this device. Your selection remains available for this session.',
                      );
                    },
                    icon: const ReferenceIcon('bookmark', size: 20),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HeritageText(
                  record.title,
                  style: context.serif.copyWith(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    height: 1.4,
                  ),
                ),
                if (record.titleBangla != null)
                  Text(
                    record.titleBangla!,
                    style: context.bangla.copyWith(
                      fontSize: 14,
                      color: context.heritage.terracotta,
                      height: 1.8,
                    ),
                  ),
                const SizedBox(height: 8),
                WorkspaceCopy(record.location),
                const SizedBox(height: 12),
                WorkspaceCopy(record.description),
                const SizedBox(height: 16),
                WorkspaceButton(
                  catalog.routeFor(record.id) == null
                      ? 'Review Candidate'
                      : 'Open Record',
                  icon: 'arrow-right',
                  onPressed: () =>
                      openHeritageRecord(context, record.id, record.title),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

String _kindLabel(SavedKind? kind) => switch (kind) {
  null => 'All',
  SavedKind.places => 'Places',
  SavedKind.food => 'Food',
  SavedKind.culture => 'Culture',
};
