import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/heritage_theme.dart';
import '../../data/admin_media.dart';
import '../../data/admin_records.dart';
import '../../l10n/heritage_localizations.dart';
import '../shared/reference_icon.dart';
import 'admin_widgets.dart';
import 'records_widgets.dart';
import 'media_widgets.dart';

class MediaLibraryScreen extends StatefulWidget {
  const MediaLibraryScreen({super.key});
  @override
  State<MediaLibraryScreen> createState() => _MediaLibraryScreenState();
}

class _MediaLibraryScreenState extends State<MediaLibraryScreen> {
  final _search = TextEditingController();
  RecordPillar? _pillar;
  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() => setState(() {
    _search.clear();
    _pillar = null;
  });
  @override
  Widget build(BuildContext context) => AdminMediaGate(
    builder: (context, catalog) {
      final records = catalog.filter(_search.text, _pillar);
      return MediaFrame(
        children: [
          MediaPanel(
            color: adminBlueStrong,
            bordered: false,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ReferenceIcon('gallery', size: 20),
                    SizedBox(width: 8),
                    Flexible(
                      child: AdminCopy('Active: Media Library', bold: true),
                    ),
                  ],
                ),
                const RecordMeta('Sylhet Pilot'),
              ],
            ),
          ),
          const MediaPanel(
            child: AdminCopy(
              'Local prototype media. Viewing a photograph does not verify its associated heritage record.',
            ),
          ),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: context.heritage.heritage,
              borderRadius: BorderRadius.circular(12),
              border: Border(
                bottom: BorderSide(
                  color: context.heritage.terracotta,
                  width: 4,
                ),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: HeritageText(
                    'Media Library',
                    style: context.serif.copyWith(
                      fontSize: 24,
                      height: 4 / 3,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'মিডিয়া লাইব্রেরি',
                  style: context.bangla.copyWith(
                    fontSize: 16,
                    height: 1.75,
                    color: Colors.white.withValues(alpha: .9),
                  ),
                ),
                const SizedBox(height: 12),
                const AdminCopy(
                  'Browse photographs used across the Sylhet pilot.',
                  color: Color(0xE6FFFFFF),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                key: const Key('media-search'),
                controller: _search,
                onChanged: (_) => setState(() {}),
                style: const TextStyle(fontSize: 16, height: 1.5),
                decoration: InputDecoration(
                  labelText: localize(
                    context,
                    'Search photograph or heritage subject',
                  ),
                  hintText: localize(
                    context,
                    'Search photograph or heritage subject',
                  ),
                  floatingLabelBehavior: FloatingLabelBehavior.never,
                  hintStyle: const TextStyle(
                    fontSize: 16,
                    height: 1.5,
                    color: Color(0xFF59615C),
                  ),
                  labelStyle: const TextStyle(
                    fontSize: 16,
                    height: 1.5,
                    color: Color(0xFF59615C),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  constraints: const BoxConstraints(minHeight: 50),
                  filled: true,
                  fillColor: Colors.white,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFD9E2ED)),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Padding(
                    padding: EdgeInsets.all(12),
                    child: ReferenceIcon('search', size: 20),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final pillar in [null, ...RecordPillar.values])
                    Semantics(
                      selected: _pillar == pillar,
                      child: TextButton(
                        key: Key('media-filter-${pillar?.label ?? 'All'}'),
                        onPressed: () => setState(() => _pillar = pillar),
                        style: TextButton.styleFrom(
                          minimumSize: const Size(48, 48),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          backgroundColor: _pillar == pillar
                              ? context.heritage.heritage
                              : adminBlueStrong,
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
                            if (pillar != null) ...[
                              ReferenceIcon(pillar.icon, size: 16),
                              const SizedBox(width: 6),
                            ],
                            Flexible(
                              child: HeritageText(
                                pillar?.label ?? 'All',
                                style: const TextStyle(
                                  fontSize: 12,
                                  height: 2,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const AdminHeading('Photograph Register'),
                      const SizedBox(height: 4),
                      Semantics(
                        liveRegion: true,
                        label: localize(context, 'Media results'),
                        child: RecordMeta(
                          '${records.length} of ${catalog.records.length} photographs',
                        ),
                      ),
                    ],
                  ),
                  TextButton(
                    key: const Key('media-clear'),
                    onPressed: _clear,
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 8,
                      ),
                      foregroundColor: adminCoral,
                    ),
                    child: const HeritageText(
                      'Clear Filters',
                      style: TextStyle(
                        fontSize: 12,
                        height: 2,
                        fontWeight: FontWeight.w600,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (records.isEmpty)
                const MediaPanel(
                  padding: 20,
                  child: Column(
                    children: [
                      AdminHeading('No photographs found'),
                      SizedBox(height: 8),
                      AdminCopy(
                        'Try another subject or clear the filters.',
                        center: true,
                      ),
                    ],
                  ),
                )
              else
                for (final record in records) ...[
                  _MediaCard(record),
                  if (record != records.last) const SizedBox(height: 16),
                ],
            ],
          ),
        ],
      );
    },
  );
}

class _MediaCard extends StatelessWidget {
  const _MediaCard(this.record);
  final AdminMediaRecord record;
  @override
  Widget build(BuildContext context) => MediaPanel(
    key: Key('media-card-${record.key}'),
    padding: 0,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: ColoredBox(
              color: adminBlue,
              child: Stack(
                children: [
                  MediaPhotograph(record.image),
                  Positioned(
                    left: 8,
                    top: 8,
                    right: 8,
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        RecordPillarBadge(record.pillar),
                        if (record.evidenceOnly)
                          const DecoratedBox(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.all(
                                Radius.circular(4),
                              ),
                            ),
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              child: HeritageText(
                                'Field Evidence',
                                style: TextStyle(fontSize: 11, height: 20 / 11),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AdminHeading(record.subject),
              const SizedBox(height: 12),
              AdminCopy(record.image.alt),
              const SizedBox(height: 12),
              MediaAction(
                'View Media Details',
                key: Key('media-open-${record.key}'),
                icon: 'eye',
                background: adminCoral,
                foreground: Colors.white,
                center: true,
                semanticLabel: 'View Media Details: ${record.subject}',
                onPressed: () => context.push(record.detailHref),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
