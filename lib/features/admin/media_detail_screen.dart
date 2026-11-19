import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/heritage_theme.dart';
import '../../data/admin_media.dart';
import '../../l10n/heritage_localizations.dart';
import '../shared/reference_icon.dart';
import 'admin_widgets.dart';
import 'records_widgets.dart';
import 'media_widgets.dart';

class MediaDetailScreen extends StatelessWidget {
  const MediaDetailScreen({required this.mediaKey, super.key});
  final String mediaKey;
  @override
  Widget build(BuildContext context) => AdminMediaGate(
    builder: (context, catalog) {
      final record = catalog.find(mediaKey);
      if (record == null) {
        return MediaFrame(
          title: 'Photograph not found',
          children: [
            MediaPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const AdminHeading('Photograph not found'),
                  const SizedBox(height: 12),
                  const AdminCopy(
                    'This photograph is not in the local pilot media library.',
                  ),
                  const SizedBox(height: 16),
                  MediaAction(
                    'Back to Media Library',
                    onPressed: () => context.go('/admin/media-library'),
                  ),
                ],
              ),
            ),
          ],
        );
      }
      return MediaFrame(
        title: 'Media Detail Preview',
        children: [
          MediaAction(
            'Back to Media Library',
            key: const Key('media-back'),
            onPressed: () => context.go('/admin/media-library'),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: HeritageText(
                  'Media Detail Preview',
                  style: context.serif.copyWith(
                    fontSize: 24,
                    height: 4 / 3,
                    fontWeight: FontWeight.w600,
                    color: adminDeep,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'মিডিয়ার বিবরণ',
                style: context.bangla.copyWith(
                  fontSize: 16,
                  height: 1.75,
                  color: const Color(0xFF414844),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: HeritageText(
                      record.subject,
                      style: TextStyle(
                        fontSize: 14,
                        height: 24 / 14,
                        fontWeight: FontWeight.w600,
                        color: context.heritage.heritage,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  RecordPillarBadge(record.pillar),
                ],
              ),
            ],
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: ColoredBox(
              color: const Color(0xFF27313F),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  MediaPhotograph(record.image, height: 290, padding: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: const BoxDecoration(
                      color: Color(0xFF172019),
                      border: Border(top: BorderSide(color: Color(0x26FFFFFF))),
                    ),
                    child: HeritageText(
                      'Existing photograph retained · Contain view',
                      style: context.mono.copyWith(
                        fontSize: 10,
                        height: 2.4,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          MediaPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: ReferenceIcon(
                        'archive',
                        size: 20,
                        color: adminCoral,
                      ),
                    ),
                    SizedBox(width: 8),
                    Expanded(child: AdminHeading('Photograph Details')),
                  ],
                ),
                const SizedBox(height: 16),
                _meta('Subject', record.subject),
                const SizedBox(height: 16),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final pair = [
                      _meta('Pillar', record.pillar.label),
                      _meta('Format', record.format),
                    ];
                    if (constraints.maxWidth < 276 ||
                        MediaQuery.textScalerOf(context).scale(1) > 1.3) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          pair[0],
                          const SizedBox(height: 16),
                          pair[1],
                        ],
                      );
                    }
                    // Mirror CSS auto-fit/minmax(130px,1fr), including its
                    // empty third track on wider panels.
                    final columns = ((constraints.maxWidth + 16) / 146).floor();
                    final width =
                        (constraints.maxWidth - 16 * (columns - 1)) / columns;
                    return Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      children: [
                        for (final child in pair)
                          SizedBox(width: width, child: child),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 16),
                _meta('Descriptive Alt Text', record.image.alt),
                const SizedBox(height: 16),
                const MediaPanel(
                  color: adminBlueStrong,
                  bordered: false,
                  padding: 12,
                  child: AdminCopy(
                    'Existing photograph retained. Uploads, replacements and media editing are not included in this step.',
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 8,
                runSpacing: 8,
                children: [
                  const AdminHeading('Used In'),
                  RecordMeta('${record.usages.length} destinations'),
                ],
              ),
              const SizedBox(height: 12),
              for (final usage in record.usages) ...[
                _UsageLink(usage),
                if (usage != record.usages.last) const SizedBox(height: 12),
              ],
            ],
          ),
          if (record.recordHref != null)
            MediaAction(
              'Open Heritage Record',
              key: const Key('media-open-record'),
              icon: 'book-open',
              background: adminDeep,
              foreground: Colors.white,
              center: true,
              onPressed: () => context.push(record.recordHref!),
            )
          else
            const MediaPanel(
              color: adminBlue,
              bordered: false,
              child: AdminCopy(
                'No dedicated heritage detail page is available for this photograph. Use the existing destinations above.',
              ),
            ),
          MediaPanel(
            color: adminBlueStrong,
            bordered: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                MediaAction(
                  'Image credits & media rights',
                  key: const Key('media-credits'),
                  icon: 'gallery',
                  foreground: adminCoral,
                  onPressed: () => context.push('/image-credits'),
                ),
                const SizedBox(height: 8),
                const AdminCopy(
                  'Attribution and prototype-use notices remain in Image Credits. Detailed rights-management tools are deferred.',
                ),
              ],
            ),
          ),
        ],
      );
    },
  );
  Widget _meta(String label, String value) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      RecordMeta(label),
      const SizedBox(height: 4),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: adminBlue,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFE5E8EE)),
        ),
        child: AdminCopy(value),
      ),
    ],
  );
}

class _UsageLink extends StatelessWidget {
  const _UsageLink(this.usage);
  final MediaUsage usage;
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(12),
    child: InkWell(
      key: Key('media-usage-${usage.href}'),
      borderRadius: BorderRadius.circular(12),
      onTap: () => context.push(usage.href),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE5E8EE)),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: adminBlueStrong,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: ReferenceIcon(
                  usage.href.startsWith('/admin') ? 'edit' : 'book-open',
                  size: 20,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AdminCopy(
                    usage.label,
                    bold: true,
                    color: context.heritage.heritage,
                  ),
                  const SizedBox(height: 4),
                  HeritageText(
                    usage.context,
                    style: const TextStyle(
                      fontSize: 11,
                      height: 20 / 11,
                      color: Color(0xFF414844),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            const ReferenceIcon('chevron-right', size: 16),
          ],
        ),
      ),
    ),
  );
}
