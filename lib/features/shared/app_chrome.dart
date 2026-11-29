import '../../l10n/heritage_localizations.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/heritage_theme.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../data/external_links.dart';
import 'reference_icon.dart';
import '../../l10n/generated/app_localizations.dart';

const double smBreakpoint = 640;
const double mobileBreakpoint = 768;
const double lgBreakpoint = 1024;
const double xlBreakpoint = 1280;

/// Leave enough room for Bengali labels and enlarged text on narrower tablets.
bool usesCompactNavigation(BuildContext context) {
  final width = MediaQuery.sizeOf(context).width;
  return width < mobileBreakpoint ||
      (width < lgBreakpoint &&
          (Localizations.localeOf(context).languageCode == 'bn' ||
              MediaQuery.textScalerOf(context).scale(14) > 18));
}

double screenGutter(BuildContext context) {
  final width = MediaQuery.sizeOf(context).width;
  return width >= lgBreakpoint
      ? 32
      : width >= smBreakpoint
      ? 20
      : 12;
}

const softShadow = <BoxShadow>[
  BoxShadow(color: Color(0x0D1B4332), blurRadius: 18, offset: Offset(0, 4)),
];

IconData heritageIcon(String name) => switch (name) {
  'building' => Icons.account_balance_outlined,
  'bowl' => Icons.ramen_dining_outlined,
  'community' => Icons.groups_outlined,
  'audio-wave' => Icons.graphic_eq,
  _ => Icons.auto_awesome_outlined,
};

void showAppMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: HeritageText(message),
        duration: Duration(milliseconds: 2600),
      ),
    );
}

void openHeritageRecord(BuildContext context, String id, String title) {
  final catalog = ProviderScope.containerOf(
    context,
    listen: false,
  ).read(catalogProvider).asData?.value;
  final route = catalog?.routeFor(id);
  if (route != null) {
    context.push(route);
  } else {
    showAppMessage(context, '$title will be available in a later build step.');
  }
}

Future<void> openReferenceLink(BuildContext context, String url) async {
  var opened = false;
  try {
    opened = await ProviderScope.containerOf(
      context,
      listen: false,
    ).read(linkLauncherProvider)(Uri.parse(url));
  } on Object {
    opened = false;
  }
  if (!opened && context.mounted) {
    showAppMessage(context, 'The link could not be opened.');
  }
}

class CatalogGate extends ConsumerStatefulWidget {
  const CatalogGate({required this.builder, super.key});
  final Widget Function(BuildContext context, HeritageCatalog catalog) builder;
  @override
  ConsumerState<CatalogGate> createState() => _CatalogGateState();
}

class _CatalogGateState extends ConsumerState<CatalogGate> {
  HeritageCatalog? _catalog;

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(catalogProvider);
    return catalog.when(
      data: (value) {
        if (!identical(_catalog, value)) {
          _catalog = value;
          unawaited(
            Future.wait(
              value.images.values.map(
                (image) => precacheImage(
                  AssetImage(image.assetPath),
                  context,
                  onError: (error, stack) {},
                ),
              ),
            ),
          );
        }
        return widget.builder(context, value);
      },
      loading: () =>
          Scaffold(body: Center(child: CircularProgressIndicator.adaptive())),
      error: (error, stackTrace) => Scaffold(
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                ReferenceIcon('compass', size: 40),
                SizedBox(height: 12),
                HeritageText(
                  'The local heritage catalogue could not be loaded.',
                ),
                SizedBox(height: 12),
                FilledButton(
                  onPressed: () => ref.invalidate(catalogProvider),
                  child: HeritageText('Try again'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class HeritageAssetImage extends StatelessWidget {
  const HeritageAssetImage({
    required this.image,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.attributionOnLeft = false,
    this.attributionAlignment = Alignment.topRight,
    this.showAttributionButton = true,
    super.key,
  });
  final HeritageImage image;
  final BoxFit fit;
  final Alignment alignment;
  final bool attributionOnLeft;
  final Alignment attributionAlignment;
  final bool showAttributionButton;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: localize(context, image.alt),
    child: PhotoAttributionOverlay(
      image: image,
      onLeft: attributionOnLeft,
      alignment: attributionAlignment,
      showButton: showAttributionButton,
      child: RepaintBoundary(
        child: Image.asset(
          image.assetPath,
          width: double.infinity,
          height: double.infinity,
          fit: fit,
          alignment: alignment,
          excludeFromSemantics: true,
          frameBuilder: (context, child, frame, synchronous) =>
              synchronous || frame != null
              ? child
              : const ColoredBox(
                  color: Color(0xFFE8ECE9),
                  child: Center(child: ReferenceIcon('camera', size: 24)),
                ),
          errorBuilder: (context, error, stackTrace) => ColoredBox(
            color: Color(0xFFE8ECE9),
            child: Center(
              child: ReferenceIcon('camera', color: context.heritage.muted),
            ),
          ),
        ),
      ),
    ),
  );
}

Future<void> showPhotoAttribution(BuildContext context, HeritageImage image) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          24,
          24,
          24,
          24 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppLocalizations.of(context).photoAttribution,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            HeritageText(image.alt),
            const SizedBox(height: 12),
            Text(image.creator),
            Text(image.licenseName),
            if (image.rightsStatus == RightsStatus.prototypeOnly)
              Text(AppLocalizations.of(context).photoRightsPending),
            const SizedBox(height: 12),
            Text(AppLocalizations.of(context).photoModifications),
            HeritageText(image.modifications),
            if (image.sourceUrl case final url?)
              TextButton(
                onPressed: () => openReferenceLink(context, url),
                child: const HeritageText('Source'),
              ),
            if (image.licenseUrl case final url?)
              TextButton(
                onPressed: () => openReferenceLink(context, url),
                child: const HeritageText('License'),
              ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(MaterialLocalizations.of(context).closeButtonLabel),
            ),
          ],
        ),
      ),
    );

class PhotoAttributionOverlay extends StatelessWidget {
  const PhotoAttributionOverlay({
    required this.image,
    required this.child,
    this.onLeft = false,
    this.alignment = Alignment.topRight,
    this.showButton = true,
    super.key,
  });
  final HeritageImage image;
  final Widget child;
  final bool onLeft;
  final Alignment alignment;
  final bool showButton;
  @override
  Widget build(BuildContext context) => !showButton
      // A 48px related thumbnail is itself the attribution target. Do not
      // cover the entire photograph with another 48px control.
      ? Tooltip(
          message: AppLocalizations.of(context).photoAttribution,
          child: InkWell(
            key: ValueKey('photo-attribution-${image.id}'),
            onTap: () => showPhotoAttribution(context, image),
            child: child,
          ),
        )
      : Stack(
          fit: StackFit.expand,
          children: [
            child,
            Align(
              alignment: onLeft ? Alignment.topLeft : alignment,
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: IconButton.filledTonal(
                  key: ValueKey('photo-attribution-${image.id}'),
                  tooltip: AppLocalizations.of(context).photoAttribution,
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0xEFFFFFFF),
                    foregroundColor: const Color(0xFF214235),
                  ),
                  onPressed: () => showPhotoAttribution(context, image),
                  icon: const Icon(Icons.info_outline, size: 20),
                ),
              ),
            ),
          ],
        );
}

/// Evidence examples retain the register's actual credits; user-picked files
/// are not assigned invented fixture credits.
class RegisteredAssetPreview extends ConsumerWidget {
  const RegisteredAssetPreview(this.assetPath, {super.key});
  final String assetPath;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final image = ref
        .watch(catalogProvider)
        .asData
        ?.value
        .images
        .values
        .where((image) => image.assetPath == assetPath)
        .firstOrNull;
    return image == null
        ? Image.asset(assetPath, fit: BoxFit.cover)
        : HeritageAssetImage(image: image, attributionOnLeft: true);
  }
}

class ArchiveHeader extends StatelessWidget implements PreferredSizeWidget {
  const ArchiveHeader({
    required this.pageLabel,
    required this.activePath,
    required this.scopeLabel,
    required this.onLocation,
    required this.onSearch,
    this.searchPanel,
    super.key,
  });

  final String pageLabel;
  final String activePath;
  final String scopeLabel;
  final VoidCallback onLocation;
  final VoidCallback onSearch;
  final Widget? searchPanel;

  @override
  Size get preferredSize => Size.fromHeight(searchPanel == null ? 118 : 212);

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white.withValues(alpha: .97),
    elevation: 1,
    child: SafeArea(
      bottom: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            constraints: const BoxConstraints(minHeight: 68),
            padding: EdgeInsets.symmetric(
              horizontal: screenGutter(context),
              vertical: 10,
            ),
            child: Row(
              children: <Widget>[
                Image.asset(
                  'assets/images/heritage-logo.png',
                  width: 36,
                  height: 36,
                  fit: BoxFit.contain,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      HeritageText(
                        'Digital Heritage Ecosystem',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textScaler: MediaQuery.textScalerOf(
                          context,
                        ).clamp(maxScaleFactor: 1.2),
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.15,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -.25,
                        ),
                      ),
                      HeritageText(
                        'বাংলাদেশের ঐতিহ্য · $pageLabel',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textScaler: MediaQuery.textScalerOf(
                          context,
                        ).clamp(maxScaleFactor: 1.2),
                        style: context.bangla.copyWith(
                          color: context.heritage.terracotta,
                          fontSize: 11,
                          height: 1.35,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                if (!usesCompactNavigation(context))
                  DesktopNavigation(activePath: activePath),
                SizedBox(width: 4),
                _HeaderButton(
                  name: searchPanel == null ? 'search' : 'x',
                  tooltip: localize(context, 'Search archive'),
                  onTap: onSearch,
                ),
                SizedBox(width: 4),
                _HeaderButton(
                  name: 'user',
                  tooltip: localize(context, 'Open profile'),
                  dark: true,
                  onTap: () => context.push('/profile'),
                ),
              ],
            ),
          ),
          Container(
            height: 50,
            padding: EdgeInsets.symmetric(horizontal: screenGutter(context)),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: Color(0xFFF0F1F0))),
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Tooltip(
                    message: localize(context, 'Choose pilot location'),
                    child: InkWell(
                      onTap: onLocation,
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 6),
                        child: Row(
                          children: <Widget>[
                            ReferenceIcon(
                              'location',
                              size: 16,
                              color: context.heritage.terracotta,
                            ),
                            SizedBox(width: 6),
                            Flexible(
                              child: HeritageText(
                                scopeLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textScaler: MediaQuery.textScalerOf(
                                  context,
                                ).clamp(maxScaleFactor: 1.2),
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ),
                            SizedBox(width: 4),
                            ReferenceIcon('chevron-down', size: 14),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                  decoration: BoxDecoration(
                    color: Color(0xFFEEF1F5),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: HeritageText(
                    'PILOT V1.0',
                    textScaler: MediaQuery.textScalerOf(
                      context,
                    ).clamp(maxScaleFactor: 1.2),
                    style: context.mono.copyWith(
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1,
                      color: Color(0xFF6B7470),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (searchPanel != null)
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(12, 8, 12, 10),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: Color(0xFFEEF0EF))),
              ),
              child: searchPanel,
            ),
        ],
      ),
    ),
  );
}

class _HeaderButton extends StatelessWidget {
  const _HeaderButton({
    required this.name,
    required this.tooltip,
    required this.onTap,
    this.dark = false,
  });
  final String name;
  final String tooltip;
  final VoidCallback onTap;
  final bool dark;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: localize(context, tooltip),
    child: Material(
      color: dark ? Color(0xFF0D2F23) : Color(0xFFF3F5F8),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: 44,
          height: 44,
          child: Center(
            child: ReferenceIcon(
              name,
              size: 20,
              color: dark ? Colors.white : Color(0xFF344039),
            ),
          ),
        ),
      ),
    ),
  );
}

class CompactHeader extends StatelessWidget implements PreferredSizeWidget {
  const CompactHeader({
    required this.title,
    required this.onBack,
    this.showProfile = true,
    super.key,
  });
  final String title;
  final VoidCallback onBack;
  final bool showProfile;

  @override
  Size get preferredSize => Size.fromHeight(64);

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white.withValues(alpha: .97),
    elevation: 1,
    child: SafeArea(
      bottom: false,
      child: SizedBox(
        height: 64,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: <Widget>[
              IconButton(
                onPressed: onBack,
                constraints: const BoxConstraints.tightFor(
                  width: 44,
                  height: 44,
                ),
                tooltip: localize(context, 'Back'),
                icon: ReferenceIcon('arrow-left'),
              ),
              const SizedBox(width: 6),
              Image.asset(
                'assets/images/heritage-logo.png',
                width: 32,
                height: 32,
              ),
              SizedBox(width: 6),
              Expanded(
                child: HeritageText(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.serif.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (showProfile)
                _HeaderButton(
                  name: 'user',
                  tooltip: localize(context, 'Open profile'),
                  dark: true,
                  onTap: () => context.push('/profile'),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

class DesktopNavigation extends StatelessWidget {
  const DesktopNavigation({required this.activePath, super.key});
  final String activePath;

  @override
  Widget build(BuildContext context) {
    const items = <(String, String)>[
      ('Explore', '/'),
      ('Places', '/places'),
      ('Map', 'deferred-map'),
      ('Add', '/add'),
      ('Registry', '/registry'),
    ];
    final navigation = Row(
      mainAxisSize: MainAxisSize.min,
      children: items
          .map((item) {
            final active = item.$2 == activePath;
            return TextButton(
              onPressed: () {
                if (item.$2.startsWith('deferred')) {
                  showAppMessage(
                    context,
                    '${item.$1} will be available in a later step.',
                  );
                } else if ([
                  '/auth',
                ].contains(GoRouterState.of(context).uri.path)) {
                  context.go(item.$2);
                } else if (item.$2 == '/add') {
                  context.push(item.$2);
                } else {
                  context.go(item.$2);
                }
              },
              style: TextButton.styleFrom(
                minimumSize: Size(48, 44),
                padding: EdgeInsets.symmetric(horizontal: 12),
                foregroundColor: item.$1 == 'Add' && activePath.isNotEmpty
                    ? context.heritage.terracotta
                    : Color(0xFF626963),
                backgroundColor: active ? context.heritage.heritageSoft : null,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: HeritageText(
                item.$1,
                textScaler: MediaQuery.textScalerOf(
                  context,
                ).clamp(maxScaleFactor: 1.2),
                style: TextStyle(
                  fontSize: MediaQuery.sizeOf(context).width < lgBreakpoint
                      ? 12
                      : 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            );
          })
          .toList(growable: false),
    );
    return MediaQuery.sizeOf(context).width >= lgBreakpoint
        ? Expanded(
            flex: 3,
            child: Center(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: navigation,
              ),
            ),
          )
        : navigation;
  }
}

class HeritageBottomNavigation extends StatelessWidget {
  const HeritageBottomNavigation({required this.activePath, super.key});
  final String activePath;

  @override
  Widget build(BuildContext context) {
    if (!usesCompactNavigation(context) ||
        MediaQuery.viewInsetsOf(context).bottom > 0) {
      return SizedBox.shrink();
    }
    const items = <(String, String, String)>[
      ('Explore', 'home', '/'),
      ('Places', 'building', '/places'),
      ('Map', 'map', 'deferred-map'),
      ('Add', 'plus', '/add'),
      ('Registry', 'archive', '/registry'),
    ];
    return Align(
      alignment: Alignment.bottomCenter,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 454),
        child: SafeArea(
          minimum: EdgeInsets.fromLTRB(12, 0, 12, 8),
          child: Container(
            height: 66,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .97),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Color(0xFFE2E6E3)),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: Color(0x2416231C),
                  blurRadius: 30,
                  offset: Offset(0, 12),
                ),
              ],
            ),
            padding: EdgeInsets.all(6),
            child: Row(
              children: items
                  .map((item) {
                    final active = item.$3 == activePath;
                    final isAdd = item.$1 == 'Add' && activePath.isNotEmpty;
                    final color = active
                        ? Color(0xFF17221B)
                        : isAdd
                        ? context.heritage.terracotta
                        : Color(0xFF8B928E);
                    return Expanded(
                      child: Semantics(
                        selected: active,
                        button: true,
                        label: localize(context, item.$1),
                        child: InkWell(
                          key: Key('bottom-nav-${item.$1.toLowerCase()}'),
                          borderRadius: BorderRadius.circular(12),
                          onTap: () {
                            if (item.$3.startsWith('deferred')) {
                              showAppMessage(
                                context,
                                '${item.$1} will be available in a later step.',
                              );
                            } else if ([
                              '/auth',
                            ].contains(GoRouterState.of(context).uri.path)) {
                              context.go(item.$3);
                            } else if (item.$3 == '/add') {
                              context.push(item.$3);
                            } else {
                              context.go(item.$3);
                            }
                          },
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: isAdd
                                      ? Color(0xFFFFF0EC)
                                      : Colors.transparent,
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: ReferenceIcon(
                                    item.$2,
                                    size: 18,
                                    color: color,
                                  ),
                                ),
                              ),
                              SizedBox(height: 4),
                              HeritageText(
                                item.$1,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textScaler: TextScaler.noScaling,
                                style: TextStyle(
                                  color: color,
                                  fontSize: 9,
                                  height: 16 / 9,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  })
                  .toList(growable: false),
            ),
          ),
        ),
      ),
    );
  }
}

class MediaRightsFooter extends StatelessWidget {
  const MediaRightsFooter({this.additionalBottomInset = 0, super.key});
  final double additionalBottomInset;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Color(0xFF17261F),
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        20,
        16,
        (usesCompactNavigation(context) ? 96 : 20) + additionalBottomInset,
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [const LanguageControl(onDark: true)],
        ),
      ),
    ),
  );
}

class WithMediaFooter extends StatelessWidget {
  const WithMediaFooter({
    required this.child,
    this.additionalBottomInset = 0,
    super.key,
  });
  final Widget child;
  final double additionalBottomInset;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      child,
      const SizedBox(height: 24),
      MediaRightsFooter(additionalBottomInset: additionalBottomInset),
    ],
  );
}

class ContentWidth extends StatelessWidget {
  const ContentWidth({required this.child, this.maxWidth = 1180, super.key});
  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    ),
  );
}

class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    required this.child,
    this.padding = EdgeInsets.zero,
    this.radius = 22,
    super.key,
  });
  final Widget child;
  final EdgeInsets padding;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: Color(0xFFE8EBE9)),
      boxShadow: softShadow,
    ),
    child: child,
  );
}
