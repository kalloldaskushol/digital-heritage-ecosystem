import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/heritage_theme.dart';
import '../../data/models.dart';
import '../../l10n/heritage_localizations.dart';
import '../shared/app_chrome.dart';
import '../shared/reference_icon.dart';
import 'discovery_widgets.dart';

class ResearchDetailScreen extends StatelessWidget {
  const ResearchDetailScreen({
    required this.recordId,
    required this.culture,
    super.key,
  });
  final String recordId;
  final bool culture;
  @override
  Widget build(BuildContext context) => CatalogGate(
    builder: (context, catalog) {
      final dossier = catalog.dossiers[recordId];
      if (culture && dossier is CultureDetailRecord) {
        return _ResearchPage(
          culture: true,
          child: _CultureDossier(dossier: dossier, catalog: catalog),
        );
      }
      if (!culture && dossier is FoodVaultRecord) {
        return _ResearchPage(
          culture: false,
          child: _FoodDossier(
            record: dossier,
            image: catalog.images[dossier.imageId]!,
          ),
        );
      }
      return MissingDossier(back: culture ? '/culture' : '/food');
    },
  );
}

class _ResearchPage extends StatelessWidget {
  const _ResearchPage({required this.culture, required this.child});
  final bool culture;
  final Widget child;
  @override
  Widget build(BuildContext context) => Scaffold(
    extendBody: true,
    appBar: PreferredSize(
      preferredSize: Size.fromHeight(culture ? 104 : 68),
      child: Material(
        color: Colors.white,
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              SizedBox(
                height: 68,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: screenGutter(context),
                  ),
                  child: Row(
                    children: [
                      TextButton.icon(
                        onPressed: () =>
                            context.go(culture ? '/culture' : '/food'),
                        icon: const ReferenceIcon('arrow-left', size: 20),
                        label: HeritageText(
                          culture ? 'Culture Vault' : 'Food Vault',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: culture
                              ? Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    HeritageText(
                                      'Sylheti Dhamail',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      textScaler: MediaQuery.textScalerOf(
                                        context,
                                      ).clamp(maxScaleFactor: 1.2),
                                      style: context.serif.copyWith(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    HeritageText(
                                      'সিলেটি ধামাইল',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: context.bangla.copyWith(
                                        fontSize: 10,
                                        color: context.heritage.terracotta,
                                      ),
                                    ),
                                  ],
                                )
                              : const StatusBadge('Under Review', food: true),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (culture)
                Container(
                  height: 36,
                  alignment: Alignment.centerRight,
                  padding: EdgeInsets.symmetric(
                    horizontal: screenGutter(context),
                  ),
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: Color(0xFFF0F1F0))),
                  ),
                  child: const StatusBadge('Source Review Pending'),
                ),
            ],
          ),
        ),
      ),
    ),
    bottomNavigationBar: _ResearchActions(culture: culture),
    body: SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 112),
        child: WithMediaFooter(
          child: ContentWidth(
            maxWidth: 1100,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                screenGutter(context),
                12,
                screenGutter(context),
                0,
              ),
              child: child,
            ),
          ),
        ),
      ),
    ),
  );
}

class _FoodDossier extends StatelessWidget {
  const _FoodDossier({required this.record, required this.image});
  final FoodVaultRecord record;
  final HeritageImage image;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _HeroColumns(
        first: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: SizedBox(
            height: MediaQuery.sizeOf(context).width >= 640 ? 500 : 320,
            child: ColoredBox(
              color: const Color(0xFF211D18),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  HeritageAssetImage(image: image, fit: BoxFit.contain),
                  Positioned(
                    left: 12,
                    top: 12,
                    right: 12,
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: StatusBadge(
                        record.category,
                        food: true,
                        dark: true,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        second: SurfaceCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HeritageText(
                    record.registryId,
                    style: context.mono.copyWith(
                      fontSize: 10,
                      color: const Color(0xFF69716C),
                    ),
                  ),
                  const SizedBox(height: 8),
                  HeritageText(
                    record.title,
                    style: context.serif.copyWith(
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _DossierLocation(record.location, fontSize: 12),
                  const SizedBox(height: 20),
                  ResearchBody(record.description),
                ],
              ),
              const SizedBox(height: 24),
              const _Notice(
                title: 'Non-authoritative prototype candidate',
                text:
                    'This page records what still needs investigation. It does not convert the shop into verified heritage or assert a history that the current evidence does not establish.',
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 20),
      _ResearchColumns(
        main: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const ResearchSection(
              title: 'What is currently known',
              eyebrow: 'Candidate dossier',
              child: ResearchBody(
                'The selected listing identifies a business named Gopal Mishty Ghor in Sylhet city. It is included here for structured food-heritage review. The current prototype does not assert its founding date, founder, signature products, historical continuity, or cultural significance.',
              ),
            ),
            const SizedBox(height: 20),
            ResearchSection(
              title: 'Verification still needed',
              eyebrow: 'Evidence checklist',
              child: _Checklist(items: record.verificationNeeded),
            ),
          ],
        ),
        aside: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ResearchSection(
              title: 'Current reference',
              eyebrow: 'Sources & verification',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _SourceLink(record.source),
                  const SizedBox(height: 16),
                  const HeritageText(
                    'Google Place ID',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    record.googlePlaceId,
                    style: context.mono.copyWith(fontSize: 10),
                  ),
                  const SizedBox(height: 12),
                  const HeritageText(
                    'Verification status',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  HeritageText(
                    record.verificationStatus.label,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF76530D),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: context.heritage.heritage,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const HeritageText(
                    'Community evidence',
                    style: TextStyle(fontSize: 10, color: Color(0xFFF09A77)),
                  ),
                  const SizedBox(height: 4),
                  HeritageText(
                    'Know this history?',
                    style: context.serif.copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const HeritageText(
                    'Submit a source, interview lead, or field note for later review. Nothing is published automatically.',
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.667,
                      color: Color(0xFFE8F2EC),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => context.push('/add?mode=report'),
                    style: FilledButton.styleFrom(
                      backgroundColor: context.heritage.terracotta,
                      minimumSize: const Size(48, 48),
                    ),
                    child: const HeritageText('Suggest Evidence'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

class _CultureDossier extends StatelessWidget {
  const _CultureDossier({required this.dossier, required this.catalog});
  final CultureDetailRecord dossier;
  final HeritageCatalog catalog;
  @override
  Widget build(BuildContext context) {
    final record = dossier.record;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _HeroColumns(
          first: SurfaceCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    HeritageText(
                      'Culture record',
                      style: context.mono.copyWith(
                        fontSize: 9,
                        color: context.heritage.terracotta,
                      ),
                    ),
                    StatusBadge(record.registryId, neutral: true),
                  ],
                ),
                const SizedBox(height: 12),
                HeritageText(
                  'Sylheti Dhamail',
                  style: context.serif.copyWith(
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                HeritageText(
                  record.titleBangla,
                  style: context.bangla.copyWith(
                    fontSize: 16,
                    color: context.heritage.terracotta,
                  ),
                ),
                const SizedBox(height: 16),
                const HeritageText(
                  'Living Folklore · Communal Song and Dance',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                _DossierLocation(record.location),
                const SizedBox(height: 16),
                const _Notice(
                  text:
                      'Prototype record compiled for design and research review. Formal community and institutional verification remains pending.',
                ),
              ],
            ),
          ),
          second: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 224),
                  child: AspectRatio(
                    aspectRatio: MediaQuery.sizeOf(context).width >= 640
                        ? 16 / 9
                        : 16 / 10,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        HeritageAssetImage(
                          image: catalog.images[record.imageId]!,
                        ),
                        const IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  Colors.transparent,
                                  Color(0x8C000000),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const Positioned(
                          left: 12,
                          bottom: 12,
                          child: StatusBadge('Living Folklore', dark: true),
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: HeritageText(
                    'Prototype documentary image · Media rights review pending',
                    style: context.mono.copyWith(
                      fontSize: 9,
                      height: 1.7,
                      color: const Color(0xFF6A746E),
                    ),
                  ),
                ),
              ],
            ),
          ),
          culture: true,
        ),
        const SizedBox(height: 20),
        _ResearchColumns(
          main: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ResearchSection(
                title: 'Overview',
                eyebrow: 'Record overview',
                blue: true,
                child: ResearchBody(dossier.overview),
              ),
              const SizedBox(height: 20),
              ResearchSection(
                title: 'Historical Context',
                eyebrow: 'Source-qualified context',
                child: ResearchBody(dossier.historicalContext),
              ),
              const SizedBox(height: 20),
              _Heading('How It Is Practiced'),
              const SizedBox(height: 12),
              BalancedGrid(
                breakpoint: 640,
                gap: 12,
                children: [
                  for (var i = 0; i < dossier.practices.length; i++)
                    _EntryCard(entry: dossier.practices[i], index: i + 1),
                ],
              ),
              const SizedBox(height: 20),
              _Heading('Why It Matters'),
              const SizedBox(height: 12),
              BalancedGrid(
                breakpoint: 640,
                gap: 12,
                children: dossier.significance
                    .map((e) => _EntryCard(entry: e))
                    .toList(),
              ),
              const SizedBox(height: 20),
              ResearchSection(
                title: 'Responsible Documentation',
                eyebrow: 'Custodial ethics',
                blue: true,
                child: _Checklist(
                  items: dossier.documentationProtocol,
                  compact: true,
                ),
              ),
            ],
          ),
          aside: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ResearchSection(
                title: 'Evidence Still Needed',
                eyebrow: 'Evidence checklist',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    HeritageText(
                      '0 / ${dossier.verificationNeeded.length}',
                      style: context.mono.copyWith(fontSize: 9),
                    ),
                    const SizedBox(height: 8),
                    const HeritageText(
                      'The following documentation criteria remain unverified for formal inclusion.',
                      style: TextStyle(fontSize: 12, height: 1.667),
                    ),
                    const SizedBox(height: 16),
                    _Checklist(items: dossier.verificationNeeded),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              _Heading('Related Heritage'),
              const SizedBox(height: 12),
              for (final related in dossier.related)
                SurfaceCard(
                  radius: 16,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(
                          height: 128,
                          child: HeritageAssetImage(
                            image: catalog.images[related.imageId]!,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              HeritageText(
                                related.title,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              HeritageText(
                                related.location,
                                style: const TextStyle(fontSize: 10),
                              ),
                              const SizedBox(height: 8),
                              StatusBadge(related.verificationStatus.label),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 20),
              ResearchSection(
                title: 'Current References',
                eyebrow: 'Sources & verification',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final source in dossier.sources) _SourceLink(source),
                    const SizedBox(height: 16),
                    const _Notice(
                      blue: true,
                      text:
                          'This source supports preliminary cultural context. Community review and additional institutional or academic evidence remain necessary.',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DossierLocation extends StatelessWidget {
  const _DossierLocation(this.text, {this.fontSize = 11});
  final String text;
  final double fontSize;
  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ReferenceIcon('location', size: 16, color: context.heritage.terracotta),
      const SizedBox(width: 6),
      Expanded(
        child: HeritageText(
          text,
          style: TextStyle(
            fontSize: fontSize,
            height: 1.8,
            color: const Color(0xFF68716B),
          ),
        ),
      ),
    ],
  );
}

class _HeroColumns extends StatelessWidget {
  const _HeroColumns({
    required this.first,
    required this.second,
    this.culture = false,
  });
  final Widget first;
  final Widget second;
  final bool culture;
  @override
  Widget build(BuildContext context) => MediaQuery.sizeOf(context).width < 1024
      ? Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [first, const SizedBox(height: 16), second],
        )
      : IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: culture ? 78 : 115, child: first),
              const SizedBox(width: 16),
              Expanded(flex: culture ? 122 : 85, child: second),
            ],
          ),
        );
}

class _ResearchColumns extends StatelessWidget {
  const _ResearchColumns({required this.main, required this.aside});
  final Widget main;
  final Widget aside;
  @override
  Widget build(BuildContext context) => MediaQuery.sizeOf(context).width < 1024
      ? Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [main, const SizedBox(height: 20), aside],
        )
      : Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: main),
            const SizedBox(width: 20),
            SizedBox(width: 340, child: aside),
          ],
        );
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text, this.title, this.blue = false});
  final String text;
  final String? title;
  final bool blue;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: blue ? const Color(0xFFEEF4FF) : const Color(0xFFFFF7F2),
      border: Border.all(
        color: blue ? const Color(0xFFDBE5F7) : const Color(0xFFEFD6C8),
      ),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null) ...[
          HeritageText(
            title!,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
        ],
        HeritageText(
          text,
          style: TextStyle(
            fontSize: 12,
            height: 1.667,
            color: blue ? const Color(0xFF4C5B6D) : const Color(0xFF67301F),
          ),
        ),
      ],
    ),
  );
}

class _Checklist extends StatelessWidget {
  const _Checklist({required this.items, this.compact = false});
  final List<String> items;
  final bool compact;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final item in items)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Container(
            padding: compact ? EdgeInsets.zero : const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: compact ? Colors.transparent : const Color(0xFFF7F8F7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: ReferenceIcon(
                    'check',
                    size: 18,
                    color: Color(0xFF76530D),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: HeritageText(
                    item,
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.667,
                      color: Color(0xFF4F5953),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
    ],
  );
}

class _SourceLink extends StatelessWidget {
  const _SourceLink(this.source);
  final HeritageSource source;
  @override
  Widget build(BuildContext context) => OutlinedButton(
    onPressed: () => openReferenceLink(context, source.url),
    style: OutlinedButton.styleFrom(
      minimumSize: const Size(48, 48),
      padding: const EdgeInsets.all(12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    child: Row(
      children: [
        Expanded(
          child: HeritageText(
            source.label,
            style: const TextStyle(
              fontSize: 12,
              height: 1.667,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 8),
        const ReferenceIcon('arrow-right', size: 16),
      ],
    ),
  );
}

class _Heading extends StatelessWidget {
  const _Heading(this.title);
  final String title;
  @override
  Widget build(BuildContext context) => HeritageText(
    title,
    style: context.serif.copyWith(fontSize: 20, fontWeight: FontWeight.w700),
  );
}

class _EntryCard extends StatelessWidget {
  const _EntryCard({required this.entry, this.index});
  final SignificanceEntry entry;
  final int? index;
  @override
  Widget build(BuildContext context) => SurfaceCard(
    radius: 16,
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (index != null) ...[
          StatusBadge(index!.toString().padLeft(2, '0'), neutral: true),
          const SizedBox(height: 8),
        ],
        HeritageText(
          entry.title,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        HeritageText(
          entry.description,
          style: const TextStyle(
            fontSize: 12,
            height: 1.667,
            color: Color(0xFF68716B),
          ),
        ),
      ],
    ),
  );
}

class _ResearchActions extends StatelessWidget {
  const _ResearchActions({required this.culture});
  final bool culture;
  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Material(
      color: Colors.white,
      elevation: 8,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 576),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => context.push('/add?mode=report'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      padding: const EdgeInsets.all(12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: HeritageText(
                      culture ? 'Suggest Evidence' : 'Report Evidence',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton(
                    onPressed: () => culture
                        ? context.push('/add?mode=report')
                        : showAppMessage(
                            context,
                            'Directions remain deferred until the map phase.',
                          ),
                    style: FilledButton.styleFrom(
                      backgroundColor: culture
                          ? context.heritage.heritage
                          : const Color(0xFF6D4316),
                      minimumSize: const Size(48, 48),
                      padding: const EdgeInsets.all(12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: HeritageText(
                      culture ? 'Report Update' : 'Directions',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
