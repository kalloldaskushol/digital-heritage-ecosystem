import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/heritage_theme.dart';
import '../../data/providers.dart';
import '../../l10n/heritage_localizations.dart';
import '../shared/app_chrome.dart';
import '../shared/reference_icon.dart';

class DiscoveryHeader extends StatelessWidget implements PreferredSizeWidget {
  const DiscoveryHeader({required this.culture, super.key});
  final bool culture;
  @override
  Size get preferredSize => Size.fromHeight(culture ? 118 : 68);
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    child: SafeArea(
      bottom: false,
      child: Column(
        children: [
          SizedBox(
            height: 68,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: screenGutter(context)),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => backOrGo(context, '/'),
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).backButtonTooltip,
                    icon: const ReferenceIcon('arrow-left', size: 20),
                  ),
                  const SizedBox(width: 8),
                  Image.asset(
                    'assets/images/heritage-logo.png',
                    width: 36,
                    height: 36,
                    semanticLabel: localize(
                      context,
                      'Digital Heritage Ecosystem emblem',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        HeritageText(
                          culture ? 'Culture' : 'Digital Heritage Ecosystem',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textScaler: MediaQuery.textScalerOf(
                            context,
                          ).clamp(maxScaleFactor: 1.2),
                          style: culture
                              ? context.serif.copyWith(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                )
                              : const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                        ),
                        HeritageText(
                          culture
                              ? 'Heritage of Bangladesh'
                              : 'Heritage of Bangladesh · Food Vault',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textScaler: MediaQuery.textScalerOf(
                            context,
                          ).clamp(maxScaleFactor: 1.2),
                          style: context.bangla.copyWith(
                            fontSize: 11,
                            color: context.heritage.terracotta,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!usesCompactNavigation(context))
                    DesktopNavigation(activePath: culture ? '/' : '/food'),
                  if (culture)
                    IconButton.filled(
                      style: IconButton.styleFrom(
                        backgroundColor: const Color(0xFF0D2F23),
                        fixedSize: const Size(44, 44),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () => context.push('/profile'),
                      tooltip: localize(context, 'Open profile'),
                      icon: const ReferenceIcon('user', color: Colors.white),
                    ),
                ],
              ),
            ),
          ),
          if (culture)
            Container(
              height: 50,
              padding: EdgeInsets.symmetric(horizontal: screenGutter(context)),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: Color(0xFFF0F1F0))),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton.icon(
                    onPressed: () => context.go('/'),
                    icon: const ReferenceIcon('arrow-left', size: 14),
                    label: const HeritageText(
                      'Explore',
                      style: TextStyle(fontSize: 11),
                    ),
                  ),
                  const StatusBadge('Archive · BD-SYL', neutral: true),
                ],
              ),
            ),
        ],
      ),
    ),
  );
}

class StatusBadge extends StatelessWidget {
  const StatusBadge(
    this.label, {
    this.neutral = false,
    this.food = false,
    this.dark = false,
    super.key,
  });
  final String label;
  final bool neutral;
  final bool food;
  final bool dark;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: dark
          ? food
                ? const Color(0xFF725B0A)
                : context.heritage.heritage
          : neutral
          ? const Color(0xFFEEF1F5)
          : food
          ? const Color(0xFFFFF3D7)
          : const Color(0xFFFFF0E9),
      borderRadius: BorderRadius.circular(8),
    ),
    child: HeritageText(
      label,
      style: TextStyle(
        fontSize: 9,
        height: 1.4,
        fontWeight: FontWeight.w600,
        color: dark
            ? food
                  ? const Color(0xFFFFF1A9)
                  : const Color(0xFFD9F5E5)
            : neutral
            ? const Color(0xFF6B7470)
            : food
            ? const Color(0xFF76530D)
            : const Color(0xFF8C321C),
      ),
    ),
  );
}

class HeritageBookmarkButton extends ConsumerWidget {
  const HeritageBookmarkButton({
    required this.id,
    required this.title,
    super.key,
  });
  final String id;
  final String title;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(bookmarksProvider).contains(id);
    return IconButton.filledTonal(
      key: Key('save-$id'),
      isSelected: saved,
      tooltip: localize(context, '${saved ? 'Remove' : 'Save'} $title'),
      onPressed: () async {
        final persisted = await ref.read(bookmarksProvider.notifier).toggle(id);
        if (!persisted && context.mounted) {
          showAppMessage(
            context,
            'Device storage is unavailable. Your bookmarks are kept for this session only.',
          );
        }
      },
      style: IconButton.styleFrom(
        minimumSize: const Size(48, 48),
        backgroundColor: saved ? context.heritage.heritage : Colors.white,
        foregroundColor: saved ? Colors.white : context.heritage.ink,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      icon: ReferenceIcon(
        'bookmark',
        color: saved ? Colors.white : context.heritage.ink,
        size: 20,
      ),
    );
  }
}

class FilterStrip extends StatelessWidget {
  const FilterStrip({
    required this.values,
    required this.selected,
    required this.onSelected,
    this.food = false,
    this.square = false,
    this.allLabel,
    super.key,
  });
  final List<String> values;
  final String selected;
  final ValueChanged<String> onSelected;
  final bool food;
  final bool square;
  final String? allLabel;
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        for (final value in values)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: OutlinedButton(
              key: Key('filter-$value'),
              onPressed: () => onSelected(value),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(48, 44),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                backgroundColor: selected == value
                    ? square
                          ? const Color(0xFFEEF4FF)
                          : food
                          ? const Color(0xFF6D4316)
                          : context.heritage.heritage
                    : Colors.white,
                foregroundColor: selected == value && !square
                    ? Colors.white
                    : const Color(0xFF5E6761),
                side: BorderSide(
                  color: selected == value && !square
                      ? Colors.transparent
                      : const Color(0xFFE1E5E2),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(square ? 8 : 28),
                ),
              ),
              child: Semantics(
                selected: value == selected,
                child: HeritageText(
                  value == 'All' ? allLabel ?? value : value,
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

class BalancedGrid extends StatelessWidget {
  const BalancedGrid({
    required this.children,
    this.breakpoint = 768,
    this.gap = 16,
    super.key,
  });
  final List<Widget> children;
  final double breakpoint;
  final double gap;
  @override
  Widget build(BuildContext context) {
    if (MediaQuery.sizeOf(context).width < breakpoint) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) SizedBox(height: gap),
            children[i],
          ],
        ],
      );
    }
    return Column(
      children: [
        for (var i = 0; i < children.length; i += 2) ...[
          if (i > 0) SizedBox(height: gap),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: children[i]),
                SizedBox(width: gap),
                Expanded(
                  child: i + 1 < children.length
                      ? children[i + 1]
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class ResearchSection extends StatelessWidget {
  const ResearchSection({
    required this.title,
    required this.child,
    this.eyebrow,
    this.blue = false,
    super.key,
  });
  final String title;
  final String? eyebrow;
  final Widget child;
  final bool blue;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: blue ? const Color(0xFFEEF4FF) : Colors.white,
      border: Border.all(
        color: blue ? const Color(0xFFDBE5F7) : const Color(0xFFE8EBE9),
      ),
      borderRadius: BorderRadius.circular(22),
      boxShadow: softShadow,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (eyebrow != null) ...[
          HeritageText(
            eyebrow!,
            style: context.mono.copyWith(
              fontSize: 9,
              color: context.heritage.terracotta,
            ),
          ),
          const SizedBox(height: 5),
        ],
        HeritageText(
          title,
          style: context.serif.copyWith(
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        child,
      ],
    ),
  );
}

class ResearchBody extends StatelessWidget {
  const ResearchBody(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => HeritageText(
    text,
    style: const TextStyle(fontSize: 14, height: 1.9, color: Color(0xFF59635D)),
  );
}

class MissingDossier extends StatelessWidget {
  const MissingDossier({required this.back, super.key});
  final String back;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: CompactHeader(
      title: 'This path is not in the archive.',
      onBack: () => backOrGo(context, back),
    ),
    body: const WithMediaFooter(
      centerContent: true,
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            HeritageText(
              'The requested screen does not exist in this prototype.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    ),
  );
}
