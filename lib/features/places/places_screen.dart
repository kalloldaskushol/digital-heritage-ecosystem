import '../../l10n/heritage_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/heritage_theme.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../shared/app_chrome.dart';
import '../shared/reference_icon.dart';

class PlacesScreen extends ConsumerStatefulWidget {
  const PlacesScreen({super.key});

  @override
  ConsumerState<PlacesScreen> createState() => _PlacesScreenState();
}

class _PlacesScreenState extends ConsumerState<PlacesScreen> {
  String _query = '';
  String _area = 'All';
  String _scope = 'Jaintiapur';
  bool _heritageMode = true;
  bool _searchOpen = false;

  @override
  Widget build(BuildContext context) => CatalogGate(
    builder: (context, catalog) {
      final areas = <String>['All', ...catalog.locations.map((e) => e.area)];
      final q = _query.trim().toLowerCase();
      final records = _heritageMode
          ? catalog.places
                .where((item) {
                  final matchesArea = _area == 'All' || item.area == _area;
                  return matchesArea &&
                      (q.isEmpty ||
                          bilingualMatches([
                            item.title,
                            item.category,
                            item.location,
                            item.description,
                          ], q));
                })
                .toList(growable: false)
          : <PlaceVaultRecord>[];

      return Scaffold(
        extendBody: true,
        appBar: ArchiveHeader(
          pageLabel: 'Places Vault',
          activePath: '/places',
          scopeLabel: 'Sylhet Division · $_scope',
          onLocation: () => _showLocationSheet(context, catalog.locations),
          onSearch: () => setState(() => _searchOpen = !_searchOpen),
          searchPanel: _searchOpen
              ? TextField(
                  autofocus: true,
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText: localize(context, 'Search preserved places...'),
                    prefixIcon: Padding(
                      padding: EdgeInsets.all(13),
                      child: ReferenceIcon('search', size: 16),
                    ),
                    contentPadding: EdgeInsets.symmetric(vertical: 12),
                    fillColor: Color(0xFFF8FAF8),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Color(0xFFDFE4E0)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: context.heritage.heritage),
                    ),
                  ),
                )
              : null,
        ),
        bottomNavigationBar: HeritageBottomNavigation(activePath: '/places'),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
        floatingActionButton: const _MapViewAction(),
        body: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: EdgeInsets.zero,
            child: WithMediaFooter(
              additionalBottomInset: 64,
              child: ContentWidth(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    screenGutter(context),
                    12,
                    screenGutter(context),
                    24,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: _VaultModeButton(
                              active: _heritageMode,
                              icon: 'building',
                              title: 'Heritage Vault',
                              subtitle: '38 Preserved Sites',
                              onTap: () => setState(() => _heritageMode = true),
                            ),
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: _VaultModeButton(
                              active: !_heritageMode,
                              icon: 'compass',
                              title: 'Tourism Vault',
                              subtitle: '21 Scenic Spots',
                              onTap: () {
                                setState(() => _heritageMode = false);
                                showAppMessage(
                                  context,
                                  'Tourism Vault records will be added in a later step.',
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                      SizedBox(
                        height:
                            MediaQuery.sizeOf(context).width >= mobileBreakpoint
                            ? 24
                            : 16,
                      ),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: HeritageText(
                              'Filter by Area',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF59615C),
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () => setState(() => _area = 'All'),
                            child: HeritageText(
                              'All Upazilas',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: context.heritage.terracotta,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 45,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: areas.length,
                          separatorBuilder: (_, _) => SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final area = areas[index];
                            final active = area == _area;
                            return ChoiceChip(
                              label: HeritageText(
                                area == 'All' ? 'All (38)' : area,
                              ),
                              selected: active,
                              showCheckmark: false,
                              onSelected: (_) => setState(() => _area = area),
                              labelStyle: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w400,
                                color: active
                                    ? Colors.white
                                    : Color(0xFF5E6761),
                              ),
                              backgroundColor: Colors.white,
                              selectedColor: Color(0xFF111827),
                              side: BorderSide(
                                color: active
                                    ? Color(0xFF111827)
                                    : Color(0xFFE1E5E2),
                              ),
                              shape: StadiumBorder(),
                              padding: EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 10,
                              ),
                            );
                          },
                        ),
                      ),
                      SizedBox(height: 20),
                      if (records.isEmpty)
                        _EmptyPlaces(
                          tourism: !_heritageMode,
                          onReset: () => setState(() {
                            _heritageMode = true;
                            _area = 'All';
                            _query = '';
                          }),
                        )
                      else
                        _PlacesGrid(records: records, images: catalog.images),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );

  Future<void> _showLocationSheet(
    BuildContext context,
    List<LocationScope> locations,
  ) async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => SafeArea(
        child: Container(
          margin: EdgeInsets.all(12),
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              HeritageText(
                'Choose survey scope',
                style: context.serif.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 12),
              for (final location in locations)
                ListTile(
                  minTileHeight: 54,
                  title: HeritageText(
                    location.area,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                  subtitle: HeritageText(
                    location.division,
                    style: TextStyle(fontSize: 10),
                  ),
                  trailing: location.area == _scope
                      ? ReferenceIcon('check', size: 20)
                      : null,
                  onTap: () => Navigator.pop(sheetContext, location.area),
                ),
            ],
          ),
        ),
      ),
    );
    if (!mounted || selected == null) {
      return;
    }
    setState(() {
      _scope = selected;
      _area = selected;
    });
    showAppMessage(this.context, 'Survey scope changed to $selected.');
  }
}

class _MapViewAction extends StatelessWidget {
  const _MapViewAction();
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(
      maxWidth: MediaQuery.sizeOf(context).width - 32,
    ),
    child: FilledButton.icon(
      onPressed: () => showAppMessage(
        context,
        'Map view will be available in a later step.',
      ),
      style: FilledButton.styleFrom(
        backgroundColor: const Color(0xFF111827),
        minimumSize: const Size(230, 48),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      ),
      icon: const ReferenceIcon('map', size: 20, color: Color(0xFFFFB59C)),
      label: const HeritageText(
        'Switch to Map View (Coming Later)',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    ),
  );
}

class _VaultModeButton extends StatelessWidget {
  const _VaultModeButton({
    required this.active,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  final bool active;
  final String icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: active ? Color(0xFF111827) : Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: active ? BorderSide.none : BorderSide(color: Color(0xFFE3E6E4)),
    ),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: 58),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 4, vertical: 9),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  ReferenceIcon(
                    icon,
                    size: 18,
                    color: active ? Colors.white : Color(0xFF4D5550),
                  ),
                  SizedBox(width: 6),
                  Flexible(
                    child: HeritageText(
                      title,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: active ? Colors.white : Color(0xFF4D5550),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 2),
              HeritageText(
                subtitle,
                style: context.mono.copyWith(
                  fontSize: 9,
                  color: active ? Color(0xFFCBD1CE) : context.heritage.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _PlacesGrid extends StatelessWidget {
  const _PlacesGrid({required this.records, required this.images});
  final List<PlaceVaultRecord> records;
  final Map<String, HeritageImage> images;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final columns = MediaQuery.sizeOf(context).width >= xlBreakpoint
          ? 4
          : MediaQuery.sizeOf(context).width >= mobileBreakpoint
          ? 2
          : 1;
      final width = (constraints.maxWidth - (columns - 1) * 16) / columns;
      return Column(
        children: [
          for (var row = 0; row < records.length; row += columns) ...[
            if (row > 0) const SizedBox(height: 16),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var column = 0; column < columns; column++) ...[
                    if (column > 0) const SizedBox(width: 16),
                    SizedBox(
                      width: width,
                      child: row + column < records.length
                          ? _PlaceCard(
                              record: records[row + column],
                              image: images[records[row + column].imageId]!,
                              stretch: columns > 1,
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      );
    },
  );
}

class _PlaceCard extends ConsumerWidget {
  const _PlaceCard({
    required this.record,
    required this.image,
    this.stretch = false,
  });
  final PlaceVaultRecord record;
  final HeritageImage image;
  final bool stretch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(bookmarksProvider).contains(record.id);
    final width = MediaQuery.sizeOf(context).width;
    final imageHeight = width >= xlBreakpoint
        ? 176.0
        : width >= mobileBreakpoint
        ? 208.0
        : 192.0;
    return SurfaceCard(
      radius: 22,
      padding: EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SizedBox(
            height: imageHeight,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  HeritageAssetImage(image: image, fit: BoxFit.cover),
                  Positioned(
                    left: 12,
                    top: 12,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: record.badgeTone == 'terracotta'
                            ? Color(0xE6A23E18)
                            : Color(0xE6111827),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: HeritageText(
                        record.category,
                        style: context.mono.copyWith(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: HeritageText(
                  record.title,
                  style: context.serif.copyWith(
                    fontSize: width >= smBreakpoint ? 20 : 18,
                    height: 1.2,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1B2430),
                  ),
                ),
              ),
              SizedBox(width: 8),
              Tooltip(
                message: localize(
                  context,
                  saved ? 'Remove bookmark' : 'Bookmark place',
                ),
                child: Material(
                  color: saved ? context.heritage.heritage : Color(0xFFEFF4FF),
                  shape: CircleBorder(),
                  child: InkWell(
                    customBorder: CircleBorder(),
                    onTap: () =>
                        ref.read(bookmarksProvider.notifier).toggle(record.id),
                    child: SizedBox(
                      width: 44,
                      height: 44,
                      child: Center(
                        child: ReferenceIcon(
                          'bookmark',
                          size: 20,
                          color: saved ? Colors.white : Color(0xFF26322B),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 3),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              ReferenceIcon(
                'location',
                size: 16,
                color: context.heritage.terracotta,
              ),
              SizedBox(width: 6),
              Expanded(
                child: HeritageText(
                  record.location,
                  style: TextStyle(
                    fontSize: 10,
                    height: 1.5,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF68716B),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 10),
          HeritageText(
            record.description,
            maxLines: 5,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              height: 1.65,
              color: Color(0xFF656E68),
            ),
          ),
          if (stretch) const Spacer(),
          SizedBox(height: 12),
          OutlinedButton(
            onPressed: () =>
                openHeritageRecord(context, record.id, record.title),
            style: OutlinedButton.styleFrom(
              minimumSize: Size(double.infinity, 44),
              foregroundColor: Color(0xFF28312C),
              backgroundColor: Color(0xFFFAFBFA),
              side: BorderSide(color: Color(0xFFE0E4E1)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                ReferenceIcon('book-open', size: 16),
                SizedBox(width: 8),
                Flexible(
                  child: HeritageText(
                    'Explore Record',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyPlaces extends StatelessWidget {
  const _EmptyPlaces({required this.tourism, required this.onReset});
  final bool tourism;
  final VoidCallback onReset;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 40),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: Color(0xFFCFD6D1), style: BorderStyle.solid),
    ),
    child: Column(
      children: <Widget>[
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: context.heritage.heritageSoft,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: ReferenceIcon(
              'compass',
              size: 20,
              color: context.heritage.heritage,
            ),
          ),
        ),
        SizedBox(height: 12),
        HeritageText(
          tourism ? 'Tourism Vault coming later' : 'No places found',
          style: context.serif.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: 5),
        HeritageText(
          tourism
              ? 'Tourism records are reserved for a later build step.'
              : 'Try another area or search term from the prototype collection.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            height: 1.5,
            color: context.heritage.muted,
          ),
        ),
        SizedBox(height: 14),
        FilledButton(
          onPressed: onReset,
          child: HeritageText('Show heritage places'),
        ),
      ],
    ),
  );
}
