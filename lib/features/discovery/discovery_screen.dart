import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/heritage_theme.dart';
import '../../data/models.dart';
import '../../data/heritage_search.dart';
import '../../l10n/heritage_localizations.dart';
import '../shared/app_chrome.dart';
import '../shared/reference_icon.dart';
import 'discovery_widgets.dart';

class DiscoveryScreen extends StatefulWidget {
  const DiscoveryScreen({required this.culture, super.key});
  final bool culture;
  @override
  State<DiscoveryScreen> createState() => _DiscoveryScreenState();
}

class _DiscoveryScreenState extends State<DiscoveryScreen> {
  final _search = TextEditingController();
  String _query = '';
  String _area = '';
  String _classification = 'All Culture';
  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _reset() => setState(() {
    _search.clear();
    _query = '';
    _area = '';
    _classification = 'All Culture';
  });
  @override
  Widget build(BuildContext context) => CatalogGate(
    builder: (context, catalog) {
      final culture = widget.culture;
      final foodRecords = filterFood(
        catalog.food,
        query: _query,
        area: _area.isEmpty ? 'All' : _area,
      );
      final cultureRecords = filterCulture(
        catalog.culture,
        query: _query,
        area: _area.isEmpty ? 'All Areas' : _area,
        classification: _classification,
      );
      final empty = culture ? cultureRecords.isEmpty : foodRecords.isEmpty;
      return Scaffold(
        appBar: DiscoveryHeader(culture: culture),
        bottomNavigationBar: HeritageBottomNavigation(
          activePath: culture ? '/' : '/food',
        ),
        body: SafeArea(
          top: false,
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.zero,
            child: WithMediaFooter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  screenGutter(context),
                  12,
                  screenGutter(context),
                  0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: MediaQuery.sizeOf(context).width >= 640
                            ? 24
                            : 16,
                        vertical: MediaQuery.sizeOf(context).width >= 640
                            ? 28
                            : 20,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        color: culture ? context.heritage.heritage : null,
                        gradient: culture
                            ? null
                            : const LinearGradient(
                                colors: [
                                  Color(0xFF5F320F),
                                  Color(0xFF9A5F19),
                                  Color(0xFFC9872E),
                                ],
                              ),
                        boxShadow: softShadow,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          HeritageText(
                            localize(
                              context,
                              culture
                                  ? 'Sylhet pilot · Living heritage'
                                  : 'Sylhet pilot · Candidate register',
                            ).toUpperCase(),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: culture
                                  ? const Color(0xFFF09A77)
                                  : const Color(0xFFFFE2A8),
                            ),
                          ),
                          const SizedBox(height: 4),
                          HeritageText(
                            culture ? 'Culture Vault' : 'Food Heritage Vault',
                            style: context.serif.copyWith(
                              fontSize: MediaQuery.sizeOf(context).width >= 640
                                  ? 30
                                  : culture
                                  ? 22
                                  : 24,
                              height: 1.25,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          HeritageText(
                            culture
                                ? 'Document living traditions, community practices, music, festivals, and cultural knowledge with dignity, evidence, and custodial consent.'
                                : 'Document traditional foods and generational food businesses without promoting unverified history as fact.',
                            style: const TextStyle(
                              fontSize: 12,
                              height: 1.667,
                              color: Color(0xFFE8F2EC),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Semantics(
                            label: localize(
                              context,
                              culture
                                  ? 'Search Culture Vault'
                                  : 'Search Food Vault',
                            ),
                            child: TextField(
                              controller: _search,
                              key: const Key('vault-search'),
                              onChanged: (value) =>
                                  setState(() => _query = value),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                              ),
                              decoration: InputDecoration(
                                hintText: localize(
                                  context,
                                  culture
                                      ? 'Search traditions, festivals, and communities...'
                                      : 'Search food heritage candidates...',
                                ),
                                hintStyle: const TextStyle(
                                  color: Color(0xFFE8EEE9),
                                  fontSize: 16,
                                ),
                                fillColor: Colors.white.withValues(alpha: .12),
                                prefixIcon: const Padding(
                                  padding: EdgeInsets.only(left: 14, right: 10),
                                  child: ReferenceIcon(
                                    'search',
                                    size: 16,
                                    color: Colors.white,
                                  ),
                                ),
                                prefixIconConstraints: const BoxConstraints(
                                  minWidth: 40,
                                  maxWidth: 40,
                                  minHeight: 48,
                                ),
                                suffixIcon: _query.isEmpty
                                    ? null
                                    : IconButton(
                                        onPressed: () => setState(() {
                                          _search.clear();
                                          _query = '';
                                        }),
                                        tooltip: localize(
                                          context,
                                          culture
                                              ? 'Clear culture search'
                                              : 'Clear food search',
                                        ),
                                        icon: const ReferenceIcon(
                                          'x',
                                          color: Colors.white,
                                        ),
                                      ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: Colors.white.withValues(alpha: .15),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: HeritageText(
                            culture
                                ? localize(
                                    context,
                                    'Classifications',
                                  ).toUpperCase()
                                : 'Filter by Area',
                            style: culture
                                ? context.mono.copyWith(
                                    fontSize: 10,
                                    letterSpacing: 1.2,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF59615C),
                                  )
                                : const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                          ),
                        ),
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: culture
                                ? const HeritageText(
                                    '5 disciplines',
                                    style: TextStyle(
                                      fontSize: 9,
                                      color: Color(0xFFEB5737),
                                    ),
                                  )
                                : const StatusBadge(
                                    'Prototype candidates only',
                                    food: true,
                                  ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (culture) ...[
                      FilterStrip(
                        values: const [
                          'All Culture',
                          'Living Folklore',
                          'Festivals',
                          'Community Traditions',
                          'Traditional Craft',
                        ],
                        selected: _classification,
                        onSelected: (v) => setState(() => _classification = v),
                      ),
                      const SizedBox(height: 8),
                    ],
                    FilterStrip(
                      values: culture
                          ? const ['All Areas', 'Sylhet Region', 'Moulvibazar']
                          : ['All', ...catalog.locations.map((e) => e.area)],
                      allLabel: 'All candidates',
                      food: !culture,
                      square: culture,
                      selected: _area.isEmpty
                          ? culture
                                ? 'All Areas'
                                : 'All'
                          : _area,
                      onSelected: (v) => setState(() => _area = v),
                    ),
                    const SizedBox(height: 20),
                    if (empty)
                      Semantics(
                        liveRegion: true,
                        child: SurfaceCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 40,
                          ),
                          child: Column(
                            children: [
                              ReferenceIcon(
                                culture ? 'community' : 'bowl',
                                size: 32,
                              ),
                              const SizedBox(height: 12),
                              HeritageText(
                                culture
                                    ? 'No culture records found'
                                    : 'No food candidates found',
                                textAlign: TextAlign.center,
                                style: context.serif.copyWith(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 8),
                              HeritageText(
                                culture
                                    ? 'Try Dhamail, Seng Kut Snem, or reset the current filters.'
                                    : 'Try Gopal, Sylhet, or reset the current area filter.',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 12,
                                  height: 1.7,
                                ),
                              ),
                              const SizedBox(height: 16),
                              FilledButton(
                                onPressed: _reset,
                                child: HeritageText(
                                  culture
                                      ? 'Show all culture'
                                      : 'Show all candidates',
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      BalancedGrid(
                        children: culture
                            ? cultureRecords
                                  .map(
                                    (r) => _CultureCard(
                                      record: r,
                                      image: catalog.images[r.imageId]!,
                                    ),
                                  )
                                  .toList()
                            : foodRecords
                                  .map(
                                    (r) => _FoodCard(
                                      record: r,
                                      image: catalog.images[r.imageId]!,
                                    ),
                                  )
                                  .toList(),
                      ),
                    const SizedBox(height: 20),
                    ResearchSection(
                      title: culture
                          ? 'Custodial ethics protocol'
                          : 'Candidate does not mean verified heritage',
                      blue: culture,
                      child: HeritageText(
                        culture
                            ? 'Community visibility does not automatically make cultural knowledge appropriate for unrestricted publication. Records must respect consent, sacred boundaries, localized oral memory, and community publication decisions.'
                            : 'Real photographs improve documentation, but historical claims still require reliable sources, community review, and controlled publication.',
                        style: const TextStyle(fontSize: 12, height: 1.7),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _FoodCard extends StatelessWidget {
  const _FoodCard({required this.record, required this.image});
  final FoodVaultRecord record;
  final HeritageImage image;
  @override
  Widget build(BuildContext context) => SurfaceCard(
    child: ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: MediaQuery.sizeOf(context).width >= 640 ? 288 : 256,
            child: ColoredBox(
              color: const Color(0xFF211D18),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  HeritageAssetImage(
                    image: image,
                    attributionAlignment: Alignment.bottomRight,
                    fit: record.imageFit == BoxFitMode.contain
                        ? BoxFit.contain
                        : BoxFit.cover,
                  ),
                  Positioned(
                    top: 12,
                    left: 12,
                    right: 12,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Align(
                            alignment: Alignment.topLeft,
                            child: StatusBadge(
                              record.category,
                              food: true,
                              dark: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        HeritageBookmarkButton(
                          id: record.id,
                          title: record.title,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    HeritageText(
                      record.title,
                      style: context.serif.copyWith(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    StatusBadge(record.verificationStatus.label, food: true),
                  ],
                ),
                const SizedBox(height: 8),
                _Location(record.location),
                const SizedBox(height: 12),
                HeritageText(
                  record.description,
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.667,
                    color: Color(0xFF656E68),
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => context.push('/food/${record.id}'),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF6D4316),
                    minimumSize: const Size(48, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const ReferenceIcon(
                    'book-open',
                    size: 16,
                    color: Colors.white,
                  ),
                  label: const HeritageText('Review Candidate'),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _CultureCard extends StatelessWidget {
  const _CultureCard({required this.record, required this.image});
  final CultureVaultRecord record;
  final HeritageImage image;
  @override
  Widget build(BuildContext context) => SurfaceCard(
    radius: 18,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: MediaQuery.sizeOf(context).width >= 640 ? 288 : 240,
            child: Stack(
              fit: StackFit.expand,
              children: [
                HeritageAssetImage(
                  image: image,
                  attributionAlignment: Alignment.centerRight,
                ),
                const IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0x19000000),
                          Colors.transparent,
                          Color(0xB3000000),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  left: 12,
                  right: 12,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Align(
                          alignment: Alignment.topLeft,
                          child: StatusBadge(record.category, dark: true),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: StatusBadge(record.verificationStatus.label),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  bottom: 12,
                  left: 12,
                  right: 12,
                  child: _Location(record.location, white: true),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          HeritageText(
                            record.title,
                            style: context.serif.copyWith(
                              fontSize: 20,
                              height: 1.2,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          HeritageText(
                            record.titleBangla,
                            style: context.bangla.copyWith(
                              fontSize: 14,
                              color: context.heritage.terracotta,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    HeritageBookmarkButton(id: record.id, title: record.title),
                  ],
                ),
                const SizedBox(height: 12),
                HeritageText(
                  record.description,
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.667,
                    color: Color(0xFF59635D),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5FF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _Meta('Region', record.area)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _Meta(
                          'Documentation',
                          record.verificationStatus.label,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () =>
                      openHeritageRecord(context, record.id, record.title),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  label: HeritageText(record.actionLabel),
                  icon: const ReferenceIcon(
                    'arrow-right',
                    size: 16,
                    color: Colors.white,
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

class _Location extends StatelessWidget {
  const _Location(this.text, {this.white = false});
  final String text;
  final bool white;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      ReferenceIcon('location', size: 16, color: context.heritage.terracotta),
      const SizedBox(width: 6),
      Expanded(
        child: HeritageText(
          text,
          style: TextStyle(
            fontSize: 11,
            height: 1.5,
            color: white ? Colors.white : const Color(0xFF68716B),
          ),
        ),
      ),
    ],
  );
}

class _Meta extends StatelessWidget {
  const _Meta(this.label, this.value);
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      HeritageText(
        label,
        style: context.mono.copyWith(
          fontSize: 8,
          color: const Color(0xFF78817B),
        ),
      ),
      const SizedBox(height: 4),
      HeritageText(
        value,
        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
      ),
    ],
  );
}
