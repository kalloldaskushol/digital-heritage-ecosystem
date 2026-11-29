import '../../l10n/heritage_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../core/heritage_theme.dart';
import '../../data/models.dart';
import '../shared/app_chrome.dart';
import '../shared/reference_icon.dart';
import '../discovery/discovery_widgets.dart';

class PlaceDetailScreen extends StatelessWidget {
  const PlaceDetailScreen({
    this.recordId = 'prithimpasha-zamindar-bari',
    super.key,
  });
  final String recordId;

  @override
  Widget build(BuildContext context) => CatalogGate(
    builder: (context, catalog) {
      final record = catalog.dossiers[recordId];
      if (record is! MonumentDetailRecord) {
        return const MissingDossier(back: '/places');
      }
      final sidePadding = MediaQuery.sizeOf(context).width >= lgBreakpoint
          ? 32.0
          : MediaQuery.sizeOf(context).width >= smBreakpoint
          ? 20.0
          : 12.0;
      return Scaffold(
        extendBody: true,
        appBar: CompactHeader(
          title: 'Heritage Place Detail',
          onBack: () => context.go('/places'),
        ),
        bottomNavigationBar: _DetailActions(
          onReport: () => context.push('/add?mode=report'),
          onDirections: () => showAppMessage(
            context,
            'Directions will be available with mapping in a later step.',
          ),
        ),
        body: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: EdgeInsets.only(bottom: 96),
            child: WithMediaFooter(
              child: ContentWidth(
                maxWidth: 1040,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    sidePadding,
                    12,
                    sidePadding,
                    24,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final wide = constraints.maxWidth >= 900;
                          final identity = _IdentityCard(record: record);
                          final figure = _RecordFigure(
                            record: record,
                            image: catalog.images[record.imageId]!,
                          );
                          if (!wide) {
                            return Column(
                              children: <Widget>[
                                identity,
                                SizedBox(height: 16),
                                figure,
                              ],
                            );
                          }
                          return IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                Expanded(flex: 9, child: identity),
                                SizedBox(width: 20),
                                Expanded(flex: 11, child: figure),
                              ],
                            ),
                          );
                        },
                      ),
                      SizedBox(height: 16),
                      _LocationCard(record: record),
                      SizedBox(height: 16),
                      Container(
                        height: 2,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: <Color>[
                              Color(0xFFC85A32),
                              Color(0xFFFE8357),
                              Colors.transparent,
                            ],
                            stops: <double>[0, .7, 1],
                          ),
                        ),
                      ),
                      SizedBox(height: 16),
                      _DossierCard(
                        title: 'Historical Lineage',
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final columns = constraints.maxWidth >= 620;
                            if (!columns) {
                              return Column(
                                children: record.historicalLineage
                                    .map(
                                      (text) => Padding(
                                        padding: EdgeInsets.only(top: 12),
                                        child: HeritageText(
                                          text,
                                          style: TextStyle(
                                            fontSize: 12,
                                            height: 1.7,
                                            color: Color(0xFF424B45),
                                          ),
                                        ),
                                      ),
                                    )
                                    .toList(),
                              );
                            }
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Expanded(
                                  child: HeritageText(
                                    record.historicalLineage[0],
                                    style: TextStyle(
                                      fontSize: 13,
                                      height: 1.7,
                                      color: Color(0xFF424B45),
                                    ),
                                  ),
                                ),
                                SizedBox(width: 20),
                                Expanded(
                                  child: HeritageText(
                                    record.historicalLineage[1],
                                    style: TextStyle(
                                      fontSize: 13,
                                      height: 1.7,
                                      color: Color(0xFF667069),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                      SizedBox(height: 16),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final two = constraints.maxWidth >= 620;
                          final why = _DossierCard(
                            title: 'Why It Matters',
                            child: _SignificanceList(
                              entries: record.significance,
                            ),
                          );
                          final visitor = _DossierCard(
                            title: 'Visitor Guide & Stewardship',
                            child: _VisitorGuide(record: record),
                          );
                          if (!two) {
                            return Column(
                              children: <Widget>[
                                why,
                                SizedBox(height: 16),
                                visitor,
                              ],
                            );
                          }
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Expanded(child: why),
                              SizedBox(width: 16),
                              Expanded(child: visitor),
                            ],
                          );
                        },
                      ),
                      SizedBox(height: 16),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final two = constraints.maxWidth >= 620;
                          final related = _DossierCard(
                            title: 'Connected Heritage',
                            marker: 'Related',
                            child: _RelatedList(
                              records: record.connected,
                              images: catalog.images,
                            ),
                          );
                          final sources = _DossierCard(
                            title: 'Sources & Verification',
                            child: _SourcesList(sources: record.sources),
                          );
                          if (!two) {
                            return Column(
                              children: <Widget>[
                                related,
                                SizedBox(height: 16),
                                sources,
                              ],
                            );
                          }
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Expanded(child: related),
                              SizedBox(width: 16),
                              Expanded(child: sources),
                            ],
                          );
                        },
                      ),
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
}

class _IdentityCard extends StatelessWidget {
  const _IdentityCard({required this.record});
  final MonumentDetailRecord record;
  @override
  Widget build(BuildContext context) => SurfaceCard(
    padding: EdgeInsets.all(20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        SizedBox(
          width: double.infinity,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              HeritageText(
                record.registryId,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.mono.copyWith(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  letterSpacing: .4,
                  color: Color(0xFF69716C),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Color(0xFFFFF2EE),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    ReferenceIcon(
                      'check',
                      size: 14,
                      color: context.heritage.terracotta,
                    ),
                    SizedBox(width: 4),
                    HeritageText(
                      record.statusLabel,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: context.heritage.terracotta,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 16),
        HeritageText(
          record.title,
          style: context.serif.copyWith(
            fontSize: MediaQuery.sizeOf(context).width >= smBreakpoint
                ? 30
                : 22,
            height: 1.273,
            letterSpacing: -.55,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1B2430),
          ),
        ),
        SizedBox(height: 8),
        HeritageText(
          record.titleBangla,
          style: context.bangla.copyWith(
            fontSize: MediaQuery.sizeOf(context).width >= smBreakpoint
                ? 24
                : 20,
            height: 1.35,
            fontWeight: FontWeight.w700,
            color: Color(0xFF505954),
          ),
        ),
        SizedBox(height: 12),
        HeritageText(
          record.chronology,
          style: TextStyle(
            fontSize: 11,
            height: 1.818,
            color: Color(0xFF69716C),
          ),
        ),
      ],
    ),
  );
}

class _RecordFigure extends StatelessWidget {
  const _RecordFigure({required this.record, required this.image});
  final MonumentDetailRecord record;
  final HeritageImage image;
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(18),
    child: SizedBox(
      height: MediaQuery.sizeOf(context).width >= lgBreakpoint
          ? 360
          : MediaQuery.sizeOf(context).width >= smBreakpoint
          ? 320
          : 256,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          HeritageAssetImage(image: image, fit: BoxFit.cover),
          IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[
                    Colors.transparent,
                    Colors.transparent,
                    Color(0xE6083320),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 14,
            child: Row(
              children: <Widget>[
                ReferenceIcon('camera', size: 16, color: Colors.white),
                SizedBox(width: 6),
                Expanded(
                  child: HeritageText(
                    record.plateLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: HeritageText(
                    record.surveyLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: context.mono.copyWith(
                      color: Colors.white70,
                      fontSize: 9,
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

class _LocationCard extends StatelessWidget {
  const _LocationCard({required this.record});
  final MonumentDetailRecord record;
  @override
  Widget build(BuildContext context) => SurfaceCard(
    padding: EdgeInsets.all(16),
    child: Row(
      children: <Widget>[
        ReferenceIcon('location', size: 20, color: context.heritage.heritage),
        SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              HeritageText(
                record.location,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: context.heritage.heritage,
                ),
              ),
              SizedBox(height: 4),
              InkWell(
                onTap: record.coordinateValue == null
                    ? null
                    : () => _copyCoordinates(context),
                borderRadius: BorderRadius.circular(4),
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 2),
                  child: HeritageText(
                    record.coordinates,
                    style: context.mono.copyWith(
                      fontSize: 9,
                      color: Color(0xFF606963),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (record.coordinateValue != null) ...[
          SizedBox(width: 8),
          TextButton.icon(
            onPressed: () => _copyCoordinates(context),
            icon: ReferenceIcon('copy', size: 16),
            label: HeritageText(
              'Copy',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
            ),
            style: TextButton.styleFrom(
              minimumSize: Size(72, 44),
              backgroundColor: Color(0xFFEEF4FF),
              foregroundColor: context.heritage.heritage,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ],
    ),
  );

  Future<void> _copyCoordinates(BuildContext context) async {
    final value = record.coordinateValue;
    if (value == null) return;
    try {
      await Clipboard.setData(ClipboardData(text: value));
    } on Object {
      if (context.mounted) {
        showAppMessage(context, 'Coordinates: ${record.coordinates}');
      }
      return;
    }
    if (context.mounted) {
      showAppMessage(context, 'Coordinates copied.');
    }
  }
}

class _DossierCard extends StatelessWidget {
  const _DossierCard({required this.title, required this.child, this.marker});
  final String title;
  final Widget child;
  final String? marker;
  @override
  Widget build(BuildContext context) => SurfaceCard(
    padding: EdgeInsets.all(20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: HeritageText(
                title,
                style: context.serif.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: context.heritage.heritage,
                ),
              ),
            ),
            if (marker != null)
              HeritageText(
                marker!,
                style: context.mono.copyWith(
                  fontSize: 9,
                  color: context.heritage.muted,
                ),
              ),
          ],
        ),
        SizedBox(height: 12),
        child,
      ],
    ),
  );
}

class _SignificanceList extends StatelessWidget {
  const _SignificanceList({required this.entries});
  final List<SignificanceEntry> entries;
  @override
  Widget build(BuildContext context) => Column(
    children: entries
        .map(
          (entry) => Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  margin: EdgeInsets.only(top: 6),
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: context.heritage.terracotta,
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      HeritageText(
                        entry.title,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: context.heritage.heritage,
                        ),
                      ),
                      SizedBox(height: 2),
                      HeritageText(
                        entry.description,
                        style: TextStyle(
                          fontSize: 11,
                          height: 1.55,
                          color: Color(0xFF667069),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        )
        .toList(),
  );
}

class _VisitorGuide extends StatelessWidget {
  const _VisitorGuide({required this.record});
  final MonumentDetailRecord record;
  @override
  Widget build(BuildContext context) => Column(
    children: <Widget>[
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: _GuideBox(
              label: 'Visiting Hours',
              value: record.visitingHours,
            ),
          ),
          SizedBox(width: 8),
          Expanded(
            child: _GuideBox(label: 'Site Conditions', value: record.terrain),
          ),
        ],
      ),
      SizedBox(height: 8),
      Container(
        width: double.infinity,
        padding: EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Color(0xFFEFF4FF),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            HeritageText(
              'Visitor Etiquette:',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: context.heritage.heritage,
              ),
            ),
            SizedBox(height: 3),
            HeritageText(
              record.etiquette,
              style: TextStyle(
                fontSize: 11,
                height: 1.55,
                color: Color(0xFF667069),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

class _GuideBox extends StatelessWidget {
  const _GuideBox({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: Color(0xFFEFF4FF),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(width: double.infinity),
        HeritageText(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: Color(0xFF667069),
          ),
        ),
        SizedBox(height: 4),
        HeritageText(
          value,
          style: TextStyle(
            fontSize: 11,
            height: 1.45,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    ),
  );
}

class _RelatedList extends StatelessWidget {
  const _RelatedList({required this.records, required this.images});
  final List<ConnectedHeritageRecord> records;
  final Map<String, HeritageImage> images;
  @override
  Widget build(BuildContext context) => Column(
    children: records
        .map(
          (record) => InkWell(
            onTap: () => openHeritageRecord(context, record.id, record.title),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: <Widget>[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox(
                      width: 48,
                      height: 48,
                      child: HeritageAssetImage(
                        image: images[record.imageId]!,
                        showAttributionButton: false,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        HeritageText(
                          record.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: context.heritage.heritage,
                          ),
                        ),
                        SizedBox(height: 2),
                        HeritageText(
                          record.meta,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10,
                            color: Color(0xFF68716B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  ReferenceIcon(
                    'chevron-right',
                    size: 16,
                    color: Color(0xFF69716C),
                  ),
                ],
              ),
            ),
          ),
        )
        .toList(),
  );
}

class _SourcesList extends StatelessWidget {
  const _SourcesList({required this.sources});
  final List<HeritageSource> sources;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      for (final source in sources)
        InkWell(
          onTap: () async {
            await openReferenceLink(context, source.url);
          },
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 7),
            child: HeritageText(
              '• ${source.label}',
              style: TextStyle(
                fontSize: 11,
                height: 1.5,
                color: context.heritage.heritage,
                decoration: TextDecoration.underline,
                decorationColor: context.heritage.heritage.withValues(
                  alpha: .3,
                ),
              ),
            ),
          ),
        ),
      SizedBox(height: 10),
      HeritageText(
        'Source-reviewed prototype: descriptions are compiled from the linked references and are not yet an officially verified project record.',
        style: TextStyle(
          fontSize: 10,
          height: 1.5,
          color: Color(0xFF8A4A35),
          backgroundColor: Color(0xFFFFF6F2),
        ),
      ),
    ],
  );
}

class _DetailActions extends StatelessWidget {
  const _DetailActions({required this.onReport, required this.onDirections});
  final VoidCallback onReport;
  final VoidCallback onDirections;
  @override
  Widget build(BuildContext context) => SafeArea(
    minimum: EdgeInsets.fromLTRB(12, 0, 12, 8),
    child: Align(
      heightFactor: 1,
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 976),
        child: Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .96),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Color(0xFFE8EBE9)),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Color(0x2416231C),
                blurRadius: 24,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton(
                  onPressed: onReport,
                  style: OutlinedButton.styleFrom(
                    minimumSize: Size.fromHeight(52),
                    side: BorderSide(color: Color(0xFFDFE4E0)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      ReferenceIcon('edit', size: 18),
                      SizedBox(width: 6),
                      Flexible(
                        child: HeritageText(
                          'Report Update',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: FilledButton(
                  onPressed: onDirections,
                  style: FilledButton.styleFrom(
                    backgroundColor: context.heritage.terracotta,
                    minimumSize: Size.fromHeight(52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      ReferenceIcon('route', size: 18, color: Colors.white),
                      SizedBox(width: 6),
                      Flexible(
                        child: HeritageText(
                          'Get Directions',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
