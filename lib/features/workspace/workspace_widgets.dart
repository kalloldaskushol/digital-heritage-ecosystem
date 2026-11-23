import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/heritage_theme.dart';
import '../../l10n/heritage_localizations.dart';
import '../shared/app_chrome.dart';
import '../shared/reference_icon.dart';

class CitizenScaffold extends StatelessWidget {
  const CitizenScaffold({
    required this.title,
    required this.children,
    this.activePath = '',
    this.backPath = '/',
    this.maxWidth = 980,
    this.strip = 'Local prototype',
    super.key,
  });
  final String title, activePath, backPath, strip;
  final double maxWidth;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Scaffold(
    extendBody: true,
    appBar: _CitizenHeader(
      title: title,
      activePath: activePath,
      backPath: backPath,
      strip: strip,
    ),
    bottomNavigationBar: Align(
      alignment: Alignment.bottomCenter,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 454),
        child: HeritageBottomNavigation(activePath: activePath),
      ),
    ),
    body: SafeArea(
      top: false,
      bottom: false,
      child: SingleChildScrollView(
        key: const Key('workspace-scroll'),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ContentWidth(
              maxWidth: maxWidth,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  maxWidth <= 520 &&
                          MediaQuery.sizeOf(context).width >= smBreakpoint
                      ? 20
                      : screenGutter(context),
                  12,
                  maxWidth <= 520 &&
                          MediaQuery.sizeOf(context).width >= smBreakpoint
                      ? 20
                      : screenGutter(context),
                  32,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final child in children) ...[
                      child,
                      const SizedBox(height: 16),
                    ],
                  ],
                ),
              ),
            ),
            const MediaRightsFooter(),
          ],
        ),
      ),
    ),
  );
}

class _CitizenHeader extends StatelessWidget implements PreferredSizeWidget {
  const _CitizenHeader({
    required this.title,
    required this.activePath,
    required this.backPath,
    required this.strip,
  });
  final String title, activePath, backPath, strip;
  @override
  Size get preferredSize => const Size.fromHeight(109);
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    child: SafeArea(
      bottom: false,
      child: Column(
        children: [
          SizedBox(
            height: 72,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: screenGutter(context)),
              child: Row(
                children: [
                  IconButton(
                    constraints: const BoxConstraints.tightFor(
                      width: 48,
                      height: 48,
                    ),
                    onPressed: () => context.go(backPath),
                    tooltip: localize(context, switch (backPath) {
                      '/profile' => 'Back to User Profile',
                      '/add' => 'Back to Add Heritage',
                      '/my-submissions' => 'Back to My Submissions',
                      _ => 'Back to Explore',
                    }),
                    icon: const ReferenceIcon('arrow-left', size: 20),
                  ),
                  const SizedBox(width: 6),
                  InkWell(
                    onTap: () => context.go('/'),
                    child: Image.asset(
                      'assets/images/heritage-logo.png',
                      width: 36,
                      height: 36,
                      semanticLabel: localize(
                        context,
                        'Digital Heritage Ecosystem emblem',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        HeritageText(
                          'Digital Heritage Ecosystem',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textScaler: MediaQuery.textScalerOf(
                            context,
                          ).clamp(maxScaleFactor: 1.2),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            height: 1.3,
                          ),
                        ),
                        HeritageText(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textScaler: MediaQuery.textScalerOf(
                            context,
                          ).clamp(maxScaleFactor: 1.2),
                          style: TextStyle(
                            fontSize: 10,
                            color: context.heritage.terracotta,
                            height: 1.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!usesCompactNavigation(context))
                    DesktopNavigation(activePath: activePath),
                  IconButton.filled(
                    onPressed: () => context.go('/profile'),
                    tooltip: localize(context, 'Open profile'),
                    style: IconButton.styleFrom(
                      backgroundColor: const Color(0xFF0D2F23),
                      minimumSize: const Size(48, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const ReferenceIcon(
                      'user',
                      size: 20,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: Color(0xFFF0F1F0)),
                bottom: BorderSide(color: Color(0xFFE8EBE9)),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ReferenceIcon(
                        'location',
                        size: 14,
                        color: context.heritage.terracotta,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: HeritageText(
                          'SYLHET PILOT',
                          maxLines: 1,
                          textScaler: TextScaler.noScaling,
                          style: context.mono.copyWith(
                            fontSize: 10,
                            color: context.heritage.terracotta,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: HeritageText(
                    strip,
                    maxLines: 1,
                    textScaler: TextScaler.noScaling,
                    style: const TextStyle(fontSize: 10),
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

class WorkspaceHero extends StatelessWidget {
  const WorkspaceHero({
    required this.title,
    required this.eyebrow,
    required this.description,
    this.bangla,
    this.child,
    this.trailing,
    super.key,
  });
  final String title, eyebrow, description;
  final String? bangla;
  final Widget? child;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Container(
    padding: title == 'Saved Heritage'
        ? const EdgeInsets.all(16)
        : MediaQuery.sizeOf(context).width >= smBreakpoint
        ? const EdgeInsets.fromLTRB(24, 28, 24, 24)
        : const EdgeInsets.fromLTRB(20, 24, 20, 20),
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: context.heritage.heritage,
      borderRadius: BorderRadius.circular(22),
      border: Border(
        top: BorderSide(color: context.heritage.terracotta, width: 3),
      ),
      boxShadow: softShadow,
    ),
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          right: -44,
          bottom: -52,
          child: ExcludeSemantics(
            child: Opacity(
              opacity: .1,
              child: Container(
                width: title == 'Account Access' ? 128 : 160,
                height: title == 'Account Access' ? 128 : 160,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white),
                ),
                child: Center(
                  child: ReferenceIcon(
                    switch (title) {
                      'Account Access' => 'user',
                      'Saved Heritage' => 'bookmark',
                      'My Submissions' || 'Submission Status' => 'archive',
                      'Help preserve local heritage' => 'edit',
                      _ => 'compass',
                    },
                    size: title == 'Account Access' ? 80 : 96,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: HeritageText(
                        localize(context, eyebrow).toUpperCase(),
                        style: context.mono.copyWith(
                          fontSize: 9,
                          color: const Color(0xFFC1ECD4),
                          height: 1.6,
                        ),
                      ),
                    ),
                  ),
                ),
                if (trailing != null) ...[const SizedBox(width: 8), trailing!],
              ],
            ),
            const SizedBox(height: 8),
            HeritageText(
              title,
              style: context.serif.copyWith(
                fontSize: MediaQuery.sizeOf(context).width >= smBreakpoint
                    ? 30
                    : 26,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                height: 1.25,
              ),
            ),
            if (bangla != null) ...[
              const SizedBox(height: 4),
              Text(
                bangla!,
                style: context.bangla.copyWith(
                  fontSize: 18,
                  color: const Color(0xFFC1ECD4),
                  height: 1.6,
                ),
              ),
            ],
            const SizedBox(height: 8),
            HeritageText(
              description,
              style: TextStyle(
                fontSize: MediaQuery.sizeOf(context).width >= smBreakpoint
                    ? 14
                    : 12,
                height: MediaQuery.sizeOf(context).width >= smBreakpoint
                    ? 24 / 14
                    : 2,
                color: Color(0xFFE8F2EC),
              ),
            ),
            if (child != null) ...[const SizedBox(height: 12), child!],
          ],
        ),
      ],
    ),
  );
}

class WorkspaceCard extends StatelessWidget {
  const WorkspaceCard({
    required this.children,
    this.title,
    this.description,
    this.tinted = false,
    this.center = false,
    this.leading,
    this.icon,
    super.key,
  });
  final String? title, description;
  final List<Widget> children;
  final bool tinted, center;
  final Widget? leading;
  final String? icon;
  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.all(
      MediaQuery.sizeOf(context).width >= smBreakpoint ? 24 : 20,
    ),
    decoration: BoxDecoration(
      color: tinted ? const Color(0xFFEAF1ED) : Colors.white,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: const Color(0xFFE0E5E1)),
      boxShadow: softShadow,
    ),
    child: Column(
      crossAxisAlignment: center
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.stretch,
      children: [
        if (leading != null) ...[leading!, const SizedBox(height: 16)],
        if (icon != null && title != null)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              WorkspaceEmblem(icon!, size: 32),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HeritageText(
                      title!,
                      style: context.serif.copyWith(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        height: 1.4,
                      ),
                    ),
                    if (description != null) ...[
                      const SizedBox(height: 4),
                      WorkspaceCopy(description!),
                    ],
                  ],
                ),
              ),
            ],
          )
        else ...[
          if (title != null)
            HeritageText(
              title!,
              textAlign: center ? TextAlign.center : null,
              style: context.serif.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                height: 1.4,
              ),
            ),
          if (description != null) ...[
            const SizedBox(height: 4),
            if (center)
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 512),
                child: WorkspaceCopy(description!, center: true),
              )
            else
              WorkspaceCopy(description!),
          ],
        ],
        if (title != null || description != null) const SizedBox(height: 16),
        ...children,
      ],
    ),
  );
}

class WorkspaceCopy extends StatelessWidget {
  const WorkspaceCopy(this.text, {this.center = false, this.color, super.key});
  final String text;
  final bool center;
  final Color? color;
  @override
  Widget build(BuildContext context) => HeritageText(
    text,
    textAlign: center ? TextAlign.center : null,
    style: TextStyle(
      fontSize: 12,
      height: 2,
      color: color ?? const Color(0xFF59615C),
    ),
  );
}

class WorkspaceEmblem extends StatelessWidget {
  const WorkspaceEmblem(this.icon, {this.size = 64, super.key});
  final String icon;
  final double size;
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: const Color(0xFFEDF2EF),
      borderRadius: BorderRadius.circular(size / 4),
    ),
    child: Center(
      child: ReferenceIcon(
        icon,
        size: size / 2,
        color: context.heritage.heritage,
      ),
    ),
  );
}

class WorkspaceNotice extends StatelessWidget {
  const WorkspaceNotice(
    this.title,
    this.text, {
    this.warning = false,
    super.key,
  });
  final String title, text;
  final bool warning;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: warning ? const Color(0xFFFFF0E5) : const Color(0xFFEAF1ED),
      border: Border.all(
        color: warning ? const Color(0xFFF0D2BD) : const Color(0xFFDCE5DF),
      ),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ReferenceIcon(
          'book-open',
          size: 20,
          color: context.heritage.terracotta,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HeritageText(
                title,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: context.heritage.heritage,
                  height: 1.7,
                ),
              ),
              const SizedBox(height: 4),
              WorkspaceCopy(text),
            ],
          ),
        ),
      ],
    ),
  );
}

class WorkspaceButton extends StatelessWidget {
  const WorkspaceButton(
    this.label, {
    required this.onPressed,
    this.icon,
    this.primary = false,
    this.coral = false,
    this.buttonKey,
    super.key,
  });
  final String label;
  final String? icon;
  final VoidCallback? onPressed;
  final bool primary, coral;
  final Key? buttonKey;
  @override
  Widget build(BuildContext context) => TextButton(
    key: buttonKey,
    onPressed: onPressed,
    style: TextButton.styleFrom(
      minimumSize: const Size(48, 48),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      foregroundColor: primary || coral
          ? Colors.white
          : context.heritage.heritage,
      backgroundColor: coral
          ? const Color(0xFFA23E18)
          : primary
          ? context.heritage.heritage
          : const Color(0xFFF0F3F8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          ReferenceIcon(icon!, size: 18),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: HeritageText(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              height: 1.7,
            ),
          ),
        ),
      ],
    ),
  );
}

class WorkspaceTabs extends StatelessWidget {
  const WorkspaceTabs({
    required this.labels,
    required this.selected,
    required this.onSelect,
    this.icons,
    super.key,
  });
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelect;
  final List<String>? icons;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(6),
    decoration: BoxDecoration(
      color: const Color(0xFFEAF0ED),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < labels.length; i++)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Semantics(
                selected: selected == i,
                child: TextButton(
                  key: Key('workspace-tab-$i'),
                  onPressed: () => onSelect(i),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    padding: const EdgeInsets.all(10),
                    foregroundColor: selected == i
                        ? Colors.white
                        : context.heritage.muted,
                    backgroundColor: selected == i
                        ? context.heritage.heritage
                        : Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (icons != null) ...[
                        ReferenceIcon(
                          icons![i],
                          size: 16,
                          color: selected == i
                              ? Colors.white
                              : context.heritage.muted,
                        ),
                        const SizedBox(width: 8),
                      ],
                      Flexible(
                        child: HeritageText(
                          labels[i],
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            height: 1.7,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
