import 'package:flutter/material.dart';
import '../shared/app_chrome.dart' show PhotoAttributionOverlay;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/heritage_theme.dart';
import '../../data/admin_media.dart';
import '../../data/models.dart';
import '../../l10n/heritage_localizations.dart';
import '../shared/reference_icon.dart';
import 'admin_widgets.dart';
import 'records_widgets.dart';

class AdminMediaGate extends ConsumerWidget {
  const AdminMediaGate({required this.builder, super.key});
  final Widget Function(BuildContext, AdminMediaCatalog) builder;
  @override
  Widget build(BuildContext context, WidgetRef ref) => Theme(
    data: Theme.of(context).copyWith(
      textTheme: Theme.of(context).textTheme.apply(letterSpacingFactor: 0),
    ),
    child: ref
        .watch(adminMediaProvider)
        .when(
          data: (catalog) => builder(context, catalog),
          loading: () =>
              const Scaffold(body: Center(child: CircularProgressIndicator())),
          error: (error, stack) => MediaFrame(
            children: [
              const AdminHeading('Photographs could not be loaded'),
              const AdminCopy(
                'The local media library could not be loaded. Try again.',
              ),
              RecordButton(
                'Try again',
                onPressed: () => ref.invalidate(adminMediaProvider),
              ),
            ],
          ),
        ),
  );
}

/// One stacked, mobile-derived column at every width, as in the reference.
class MediaFrame extends StatefulWidget {
  const MediaFrame({
    required this.children,
    this.title = 'Media Library',
    super.key,
  });
  final List<Widget> children;
  final String title;
  @override
  State<MediaFrame> createState() => _MediaFrameState();
}

class _MediaFrameState extends State<MediaFrame> {
  final _scroll = ScrollController();
  String _feedback = '';
  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Title(
    title:
        '${localize(context, widget.title)} | ${localize(context, 'Digital Heritage Ecosystem')}',
    color: context.heritage.heritage,
    child: AdminScaffold(
      active: 'Media Library',
      contentWidth: 580,
      sectionGap: 16,
      horizontalPadding: MediaQuery.sizeOf(context).width >= 640 ? 20 : 12,
      topPadding: MediaQuery.sizeOf(context).width >= 640 ? 20 : 12,
      scrollController: _scroll,
      footer: const RecordsFooter(),
      footerNotice: const RecordsFooterNotice(),
      onDeferred: (label) {
        setState(() => _feedback = adminDeferredMessage(label));
        if (_scroll.hasClients) _scroll.jumpTo(0);
      },
      children: [
        if (_feedback.isNotEmpty) AdminFeedback(_feedback),
        ...widget.children,
      ],
    ),
  );
}

class MediaPanel extends StatelessWidget {
  const MediaPanel({
    required this.child,
    this.padding = 16,
    this.color = Colors.white,
    this.bordered = true,
    super.key,
  });
  final Widget child;
  final double padding;
  final Color color;
  final bool bordered;
  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.all(padding),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(12),
      border: bordered ? Border.all(color: const Color(0xFFE5E8EE)) : null,
      boxShadow: !bordered
          ? null
          : const [
              BoxShadow(
                color: Color(0x081B4332),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
    ),
    child: child,
  );
}

class MediaPhotograph extends StatelessWidget {
  const MediaPhotograph(
    this.image, {
    this.height = 250,
    this.padding = 8,
    super.key,
  });
  final HeritageImage image;
  final double height, padding;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    width: double.infinity,
    child: Padding(
      padding: EdgeInsets.all(padding),
      child: PhotoAttributionOverlay(
        image: image,
        child: Image.asset(
          image.assetPath,
          fit: BoxFit.contain,
          semanticLabel: localize(context, image.alt),
          key: Key('media-image-${image.id}'),
        ),
      ),
    ),
  );
}

class MediaAction extends StatelessWidget {
  const MediaAction(
    this.label, {
    required this.onPressed,
    this.icon = 'arrow-left',
    this.background,
    this.foreground,
    this.semanticLabel,
    this.center = false,
    this.shrink = false,
    super.key,
  });
  final String label, icon;
  final String? semanticLabel;
  final VoidCallback onPressed;
  final Color? background, foreground;
  final bool center, shrink;
  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onPressed,
    style: TextButton.styleFrom(
      minimumSize: const Size(48, 48),
      padding: EdgeInsets.symmetric(
        horizontal: background == null ? 0 : 12,
        vertical: 12,
      ),
      alignment: center ? Alignment.center : Alignment.centerLeft,
      foregroundColor: foreground ?? context.heritage.heritage,
      backgroundColor: background,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
    child: Semantics(
      label: semanticLabel == null ? null : localize(context, semanticLabel!),
      excludeSemantics: semanticLabel != null,
      child: Row(
        mainAxisSize: shrink ? MainAxisSize.min : MainAxisSize.max,
        mainAxisAlignment: center
            ? MainAxisAlignment.center
            : MainAxisAlignment.start,
        children: [
          ReferenceIcon(icon, size: 16),
          const SizedBox(width: 8),
          Flexible(
            child: HeritageText(
              label,
              textAlign: center ? TextAlign.center : null,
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
  );
}
