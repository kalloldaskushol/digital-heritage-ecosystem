import '../../l10n/heritage_localizations.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/heritage_theme.dart';
import '../../data/models.dart';
import '../shared/app_chrome.dart';
import '../shared/reference_icon.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _search = TextEditingController();
  final _searchFocus = FocusNode();
  String _query = '';
  String _scope = 'Jaintiapur';

  @override
  void dispose() {
    _search.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CatalogGate(
    builder: (context, catalog) {
      final query = _query.trim().toLowerCase();
      final highlights = catalog.highlights
          .where((item) {
            return query.isEmpty ||
                bilingualMatches([
                  item.title,
                  item.category,
                  item.description,
                  item.location ?? '',
                ], query);
          })
          .toList(growable: false);
      final nearby = catalog.nearby
          .where((item) {
            return query.isEmpty ||
                bilingualMatches([item.title, item.type, item.location], query);
          })
          .toList(growable: false);
      final hasResults = highlights.isNotEmpty || nearby.isNotEmpty;

      return Scaffold(
        extendBody: true,
        appBar: ArchiveHeader(
          pageLabel: 'Explore',
          activePath: '/',
          scopeLabel: 'Sylhet Division · $_scope',
          onLocation: () => _showLocationSheet(context, catalog.locations),
          onSearch: () => _searchFocus.requestFocus(),
        ),
        bottomNavigationBar: HeritageBottomNavigation(activePath: '/'),
        body: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: EdgeInsets.zero,
            child: Column(
              children: <Widget>[
                ContentWidth(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      screenGutter(context),
                      12,
                      screenGutter(context),
                      0,
                    ),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final wide = constraints.maxWidth >= 900;
                        final hero = _Hero(
                          controller: _search,
                          focusNode: _searchFocus,
                          onChanged: (value) => setState(() => _query = value),
                        );
                        final scope = _ScopeCard(
                          scope: _scope,
                          onTap: () =>
                              _showLocationSheet(context, catalog.locations),
                        );
                        if (!wide) {
                          return Column(
                            children: <Widget>[
                              hero,
                              SizedBox(height: 16),
                              scope,
                            ],
                          );
                        }
                        return IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              Expanded(flex: 145, child: hero),
                              SizedBox(width: 16),
                              Expanded(flex: 55, child: scope),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
                ContentWidth(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      screenGutter(context),
                      MediaQuery.sizeOf(context).width >= mobileBreakpoint
                          ? 32
                          : 24,
                      screenGutter(context),
                      24,
                    ),
                    child: hasResults
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              if (query.isEmpty) ...<Widget>[
                                _CompactTitle(
                                  title: 'Pillars',
                                  trailing: HeritageText(
                                    'Demo counts',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: context.heritage.muted,
                                    ),
                                  ),
                                ),
                                SizedBox(height: 12),
                                _Pillars(pillars: catalog.pillars),
                                SizedBox(height: 24),
                              ],
                              if (nearby.isNotEmpty) ...<Widget>[
                                const _CompactTitle(
                                  title: 'Nearby',
                                  trailing: _GpsBadge(),
                                ),
                                SizedBox(height: 12),
                                _Nearby(records: nearby),
                                SizedBox(height: 24),
                              ],
                              if (highlights.isNotEmpty) ...<Widget>[
                                _CompactTitle(
                                  title: query.isEmpty
                                      ? 'Highlights'
                                      : '${highlights.length} matching records',
                                  trailing: query.isEmpty
                                      ? TextButton(
                                          onPressed: () => showAppMessage(
                                            context,
                                            'All highlights will be available in a later build step.',
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: <Widget>[
                                              HeritageText(
                                                'View All',
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  color: context
                                                      .heritage
                                                      .terracotta,
                                                ),
                                              ),
                                              SizedBox(width: 2),
                                              ReferenceIcon(
                                                'chevron-right',
                                                size: 14,
                                                color:
                                                    context.heritage.terracotta,
                                              ),
                                            ],
                                          ),
                                        )
                                      : null,
                                ),
                                SizedBox(height: 12),
                                _Highlights(
                                  records: highlights,
                                  images: catalog.images,
                                ),
                              ],
                              if (query.isEmpty) ...<Widget>[
                                SizedBox(height: 24),
                                const _MapPlaceholder(),
                                SizedBox(height: 16),
                                _ContributionCard(
                                  onPressed: () => context.push('/add'),
                                ),
                              ],
                            ],
                          )
                        : _EmptySearch(
                            query: _query,
                            onClear: () {
                              _search.clear();
                              setState(() => _query = '');
                            },
                          ),
                  ),
                ),
                const MediaRightsFooter(),
              ],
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
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => SafeArea(
        child: Container(
          margin: EdgeInsets.all(12),
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Color(0x24083320),
                blurRadius: 24,
                offset: Offset(0, 12),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        HeritageText(
                          'SYLHET PILOT',
                          style: context.mono.copyWith(
                            fontSize: 10,
                            color: context.heritage.terracotta,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1,
                          ),
                        ),
                        SizedBox(height: 4),
                        HeritageText(
                          'Choose survey scope',
                          style: context.serif.copyWith(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 4),
                        HeritageText(
                          'These locations come from the supplied pilot UI fixtures.',
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.5,
                            color: context.heritage.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(sheetContext),
                    tooltip: localize(context, 'Close location selector'),
                    icon: ReferenceIcon('x'),
                  ),
                ],
              ),
              SizedBox(height: 14),
              for (final location in locations)
                Padding(
                  padding: EdgeInsets.only(bottom: 8),
                  child: Material(
                    color: location.area == _scope
                        ? context.heritage.heritageSoft
                        : Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: location.area == _scope
                            ? context.heritage.heritage
                            : Color(0xFFE4E8E5),
                      ),
                    ),
                    child: ListTile(
                      minTileHeight: 56,
                      title: HeritageText(
                        location.area,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      subtitle: HeritageText(
                        location.division,
                        style: TextStyle(
                          fontSize: 10,
                          color: context.heritage.muted,
                        ),
                      ),
                      trailing: location.area == _scope
                          ? ReferenceIcon(
                              'check',
                              size: 20,
                              color: context.heritage.heritage,
                            )
                          : null,
                      onTap: () => Navigator.pop(sheetContext, location.area),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    if (!mounted || selected == null) {
      return;
    }
    setState(() => _scope = selected);
    showAppMessage(this.context, 'Survey scope changed to $selected.');
  }
}

class _Hero extends StatelessWidget {
  const _Hero({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
  });
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(
      horizontal: MediaQuery.sizeOf(context).width >= smBreakpoint ? 24 : 16,
      vertical: MediaQuery.sizeOf(context).width >= smBreakpoint ? 28 : 20,
    ),
    decoration: BoxDecoration(
      color: context.heritage.heritage,
      borderRadius: BorderRadius.circular(22),
      boxShadow: <BoxShadow>[
        BoxShadow(
          color: Color(0x1F1B4332),
          blurRadius: 28,
          offset: Offset(0, 10),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        HeritageText(
          'SYLHET HERITAGE HUB',
          style: TextStyle(
            color: Color(0xFFF09A77),
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: .8,
          ),
        ),
        SizedBox(height: 4),
        HeritageText(
          'Living Tapestry of Sylhet',
          style: context.serif.copyWith(
            color: Colors.white,
            fontSize: MediaQuery.sizeOf(context).width >= smBreakpoint
                ? 30
                : 22,
            height: 1.25,
            fontWeight: FontWeight.w700,
            letterSpacing: -.5,
          ),
        ),
        SizedBox(height: 6),
        HeritageText(
          'Explore protected monoliths, culinary heritage, and living traditions across the Surma Valley.',
          style: TextStyle(
            color: Color(0xFFE8F2EC),
            fontSize: 12,
            height: 1.667,
          ),
        ),
        SizedBox(height: 16),
        TextField(
          controller: controller,
          focusNode: focusNode,
          onChanged: onChanged,
          textInputAction: TextInputAction.search,
          style: TextStyle(color: Colors.white, fontSize: 16),
          decoration: InputDecoration(
            hintText: localize(
              context,
              'Search relics, recipes, living arts...',
            ),
            hintStyle: TextStyle(color: Color(0xFFE8EEE9), fontSize: 16),
            prefixIcon: Padding(
              padding: EdgeInsets.only(left: 14, right: 10),
              child: ReferenceIcon('search', size: 16, color: Colors.white),
            ),
            prefixIconConstraints: const BoxConstraints(
              minWidth: 40,
              maxWidth: 40,
              minHeight: 48,
            ),
            suffixIcon: controller.text.isEmpty
                ? null
                : IconButton(
                    onPressed: () {
                      controller.clear();
                      onChanged('');
                    },
                    tooltip: localize(context, 'Clear search'),
                    icon: ReferenceIcon('x', size: 16, color: Colors.white),
                  ),
            filled: true,
            fillColor: Colors.white.withValues(alpha: .12),
            contentPadding: EdgeInsets.symmetric(vertical: 12),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: Colors.white.withValues(alpha: .15),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: Colors.white.withValues(alpha: .55),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class _ScopeCard extends StatelessWidget {
  const _ScopeCard({required this.scope, required this.onTap});
  final String scope;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 88),
    child: SurfaceCard(
      radius: 16,
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Color(0xFFFFF2ED),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: ReferenceIcon(
                'compass',
                size: 20,
                color: context.heritage.terracotta,
              ),
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                HeritageText(
                  'SURVEY SCOPE',
                  style: TextStyle(
                    fontSize: 9,
                    color: Color(0xFF8A918D),
                    fontWeight: FontWeight.w600,
                    letterSpacing: .8,
                  ),
                ),
                SizedBox(height: 2),
                HeritageText(
                  'Sylhet > $scope',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          OutlinedButton(
            onPressed: onTap,
            style: OutlinedButton.styleFrom(
              minimumSize: Size(72, 44),
              padding: EdgeInsets.symmetric(horizontal: 12),
              side: BorderSide(color: Color(0xFFE6E9E7)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                HeritageText('Switch', style: TextStyle(fontSize: 16)),
                SizedBox(width: 3),
                ReferenceIcon('chevron-down', size: 14),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _CompactTitle extends StatelessWidget {
  const _CompactTitle({required this.title, this.trailing});
  final String title;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Row(
    children: <Widget>[
      Expanded(
        child: HeritageText(
          title,
          style: TextStyle(
            fontSize: MediaQuery.sizeOf(context).width >= smBreakpoint
                ? 16
                : 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      ?trailing,
    ],
  );
}

class _GpsBadge extends StatelessWidget {
  const _GpsBadge();
  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: Color(0xFFDFF8E9),
      borderRadius: BorderRadius.circular(20),
    ),
    child: HeritageText(
      'Demo distances',
      style: TextStyle(
        color: Color(0xFF168249),
        fontSize: 9,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

class _Pillars extends StatelessWidget {
  const _Pillars({required this.pillars});
  final List<HeritagePillar> pillars;

  @override
  Widget build(BuildContext context) => Row(
    children: pillars
        .map((pillar) {
          final index = pillars.indexOf(pillar);
          final colors = <Color>[
            Color(0xFFE8F7EF),
            Color(0xFFFFF0EC),
            Color(0xFFEEF4FF),
          ];
          final iconColors = <Color>[
            Color(0xFF0B8A4B),
            Color(0xFFE85B3C),
            Color(0xFF2F6FD3),
          ];
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                right: index == pillars.length - 1 ? 0 : 10,
              ),
              child: SurfaceCard(
                radius: 16,
                child: InkWell(
                  onTap: () => context.push('/${pillar.id}'),
                  borderRadius: BorderRadius.circular(16),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight:
                          MediaQuery.sizeOf(context).width >= smBreakpoint
                          ? 120
                          : 100,
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 12,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: colors[index],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: ReferenceIcon(
                                pillar.icon,
                                size: 20,
                                color: iconColors[index],
                              ),
                            ),
                          ),
                          SizedBox(height: 7),
                          HeritageText(
                            pillar.label,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 3),
                          HeritageText(
                            '${pillar.count} ${localize(context, pillar.countLabel)}',
                            maxLines: 1,
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                              color: context.heritage.terracotta,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        })
        .toList(growable: false),
  );
}

class _Nearby extends StatelessWidget {
  const _Nearby({required this.records});
  final List<NearbyRecord> records;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= lgBreakpoint;
    if (wide) {
      return Row(
        children: records
            .map(
              (item) => Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: item == records.last ? 0 : 10,
                  ),
                  child: _NearbyCard(item),
                ),
              ),
            )
            .toList(),
      );
    }
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1, 2);
    return SizedBox(
      height: 104 + ((scale - 1) * 48),
      child: ListView.separated(
        clipBehavior: Clip.none,
        scrollDirection: Axis.horizontal,
        itemCount: records.length,
        separatorBuilder: (_, _) => SizedBox(width: 10),
        itemBuilder: (context, index) => SizedBox(
          width: ((MediaQuery.sizeOf(context).width - 34) / records.length)
              .clamp(205.0, 290.0),
          child: _NearbyCard(records[index]),
        ),
      ),
    );
  }
}

class _NearbyCard extends StatelessWidget {
  const _NearbyCard(this.item);
  final NearbyRecord item;
  @override
  Widget build(BuildContext context) => SurfaceCard(
    radius: 16,
    padding: EdgeInsets.all(14),
    child: InkWell(
      onTap: () => showAppMessage(
        context,
        '${item.title} will be available in a later build step.',
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: item.tone == 'green'
                      ? Color(0xFFE8F7EF)
                      : Color(0xFFEEF4FF),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: HeritageText(
                  item.distance,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    color: item.tone == 'green'
                        ? Color(0xFF0B8A4B)
                        : Color(0xFF2F6FD3),
                  ),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: HeritageText(
                  item.type,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: TextStyle(fontSize: 9, color: Color(0xFF959C98)),
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          HeritageText(
            item.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          ),
          SizedBox(height: 3),
          HeritageText(
            item.location,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 10, color: Color(0xFF7A817D)),
          ),
        ],
      ),
    ),
  );
}

class _Highlights extends StatelessWidget {
  const _Highlights({required this.records, required this.images});
  final List<HighlightRecord> records;
  final Map<String, HeritageImage> images;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final columns = constraints.maxWidth >= 700 ? 2 : 1;
      final width = (constraints.maxWidth - (columns - 1) * 16) / columns;
      return Wrap(
        spacing: 16,
        runSpacing: 16,
        children: records
            .map(
              (record) => SizedBox(
                width: width,
                child: _HighlightCard(record: record, images: images),
              ),
            )
            .toList(),
      );
    },
  );
}

class _HighlightCard extends StatelessWidget {
  const _HighlightCard({required this.record, required this.images});
  final HighlightRecord record;
  final Map<String, HeritageImage> images;

  @override
  Widget build(BuildContext context) {
    final media = record.media;
    final height = MediaQuery.sizeOf(context).width >= lgBreakpoint
        ? 288.0
        : MediaQuery.sizeOf(context).width >= mobileBreakpoint
        ? 256.0
        : 224.0;
    final badgeColor = record.tone == 'green'
        ? Color(0xFF174F38)
        : record.tone == 'ochre'
        ? Color(0xFF725B0A)
        : Color(0xFF793522);
    return SurfaceCard(
      radius: 22,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(21),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SizedBox(
              height: height,
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  ColoredBox(
                    color: Color(0xFF211D18),
                    child: media is ImageHighlightMedia
                        ? HeritageAssetImage(
                            image: images[media.imageId]!,
                            fit: media.fit == BoxFitMode.contain
                                ? BoxFit.contain
                                : BoxFit.cover,
                          )
                        : _PlaceholderMedia(media as PlaceholderHighlightMedia),
                  ),
                  IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: <Color>[
                            Colors.transparent,
                            Color(0x16000000),
                            Color(0xD9000000),
                          ],
                          stops: <double>[0, .5, 1],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 14,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: badgeColor,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: HeritageText(
                            record.category.toUpperCase(),
                            style: context.mono.copyWith(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        SizedBox(height: 4),
                        HeritageText(
                          record.title,
                          style: context.serif.copyWith(
                            color: Colors.white,
                            fontSize: 17,
                            height: 1.2,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (record.location != null ||
                      record.verificationStatus != null) ...<Widget>[
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: <Widget>[
                        if (record.location != null)
                          HeritageText(
                            record.location!,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF6D746F),
                            ),
                          ),
                        if (record.verificationStatus != null)
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Color(0xFFFFF2C8),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: HeritageText(
                              record.verificationStatus!.replaceAll('_', ' '),
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF7A5D00),
                              ),
                            ),
                          ),
                      ],
                    ),
                    SizedBox(height: 8),
                  ],
                  HeritageText(
                    record.description,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.65,
                      color: context.heritage.muted,
                    ),
                  ),
                  SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () =>
                        openHeritageRecord(context, record.id, record.title),
                    style: OutlinedButton.styleFrom(
                      minimumSize: Size(double.infinity, 44),
                      foregroundColor: Color(0xFF28312C),
                      side: BorderSide(color: Color(0xFFE0E4E1)),
                      backgroundColor: Color(0xFFFAFBFA),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: HeritageText(
                      record.actionLabel,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlaceholderMedia extends StatelessWidget {
  const _PlaceholderMedia(this.media);
  final PlaceholderHighlightMedia media;
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: <Color>[Color(0xFFC18B2D), Color(0xFF8A5C12)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    child: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          ReferenceIcon(media.icon, size: 28, color: Color(0xFFFFF7DF)),
          SizedBox(height: 8),
          HeritageText(
            media.label,
            style: TextStyle(
              color: Color(0xFFFFF7DF),
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
  );
}

class _MapPlaceholder extends StatelessWidget {
  const _MapPlaceholder();
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      Row(
        children: <Widget>[
          Expanded(
            child: HeritageText(
              'Territorial Topography',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
          ),
          HeritageText(
            'Jaintiapur Pilot Grid',
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w600,
              color: context.heritage.terracotta,
            ),
          ),
        ],
      ),
      SizedBox(height: 12),
      Container(
        height: MediaQuery.sizeOf(context).width >= smBreakpoint ? 192 : 160,
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: Color(0xFFE8EBE9)),
        ),
        child: CustomPaint(
          painter: const _TerritorialGridPainter(),
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x18000000),
                    blurRadius: 3,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
              child: Wrap(
                spacing: 8,
                runSpacing: 6,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ReferenceIcon(
                        'location',
                        size: 16,
                        color: context.heritage.terracotta,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: HeritageText(
                          'Demo grid: 25.1322° N, 92.1198° E',
                          style: context.mono.copyWith(fontSize: 9),
                        ),
                      ),
                    ],
                  ),
                  FilledButton(
                    onPressed: () => showAppMessage(
                      context,
                      'Atlas will be available with mapping in a later step.',
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF17201C),
                      minimumSize: const Size(104, 44),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const HeritageText(
                      'Explore Atlas',
                      style: TextStyle(fontSize: 10),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

/// Decorative survey grid only; it does not resolve or render real map data.
class _TerritorialGridPainter extends CustomPainter {
  const _TerritorialGridPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final dots = Paint()..color = const Color(0xFFBED0C7);
    for (double x = 0; x < size.width; x += 16) {
      for (double y = 0; y < size.height; y += 16) {
        canvas.drawCircle(Offset(x, y), .8, dots);
      }
    }
    final path = Path()
      ..moveTo(12, size.height * .55)
      ..cubicTo(
        size.width * .25,
        size.height * .2,
        size.width * .38,
        size.height * .7,
        size.width * .55,
        size.height * .34,
      )
      ..cubicTo(size.width * .7, 20, size.width * .85, 45, size.width - 12, 18);
    final line = Paint()
      ..color = const Color(0xFFD6E0D9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (final metric in path.computeMetrics()) {
      for (double distance = 0; distance < metric.length; distance += 10) {
        canvas.drawPath(metric.extractPath(distance, distance + 4), line);
      }
    }
    canvas.drawCircle(
      Offset(size.width * .58, size.height * .34),
      3,
      Paint()..color = const Color(0xFF688776),
    );
  }

  @override
  bool shouldRepaint(_TerritorialGridPainter oldDelegate) => false;
}

class _ContributionCard extends StatelessWidget {
  const _ContributionCard({required this.onPressed});
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => SurfaceCard(
    radius: 20,
    padding: EdgeInsets.all(14),
    child: Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Color(0xFFFFF0EC),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: ReferenceIcon(
                  'target',
                  size: 20,
                  color: context.heritage.terracotta,
                ),
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  HeritageText(
                    'Contribute an Asset',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                  SizedBox(height: 2),
                  HeritageText(
                    'Submit uncataloged shrines, cultivars, or folklore for archival review.',
                    style: TextStyle(
                      fontSize: 10,
                      height: 1.4,
                      color: Color(0xFF737B76),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: 12),
        FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: context.heritage.terracotta,
            minimumSize: Size(double.infinity, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Flexible(
                child: HeritageText(
                  'Submit Heritage Asset',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ),
              SizedBox(width: 8),
              ReferenceIcon('arrow-right', size: 18, color: Colors.white),
            ],
          ),
        ),
      ],
    ),
  );
}

class _EmptySearch extends StatelessWidget {
  const _EmptySearch({required this.query, required this.onClear});
  final String query;
  final VoidCallback onClear;
  @override
  Widget build(BuildContext context) => SurfaceCard(
    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 42),
    child: Column(
      children: <Widget>[
        ReferenceIcon('search', size: 34, color: context.heritage.muted),
        SizedBox(height: 12),
        HeritageText(
          'No heritage records found',
          style: context.serif.copyWith(
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: 6),
        HeritageText(
          'Nothing in this prototype matches “$query”.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: context.heritage.muted),
        ),
        SizedBox(height: 16),
        OutlinedButton(onPressed: onClear, child: HeritageText('Clear search')),
      ],
    ),
  );
}
