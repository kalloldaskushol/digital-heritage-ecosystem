import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/heritage_theme.dart';
import '../../data/admin_review.dart';
import '../../l10n/heritage_localizations.dart';
import '../shared/app_chrome.dart';
import '../shared/reference_icon.dart';

const adminBlue = Color(0xFFEEF2FF),
    adminBlueStrong = Color(0xFFE0E8FC),
    adminNoticeBlue = Color(0xFFE6EDFC),
    adminCoral = Color(0xFFA23E18),
    adminDeep = Color(0xFF0B3222);
String adminDeferredMessage(String label) =>
    '$label will be available in a later build step. No administrative changes were made.';
const adminItems = <(String, String, String?)>[
  ('Dashboard & Review Queue', 'dashboard', '/admin'),
  ('Heritage Records', 'building', '/admin/heritage-records'),
];

class AdminCatalogGate extends ConsumerWidget {
  const AdminCatalogGate({required this.builder, super.key});
  final Widget Function(BuildContext, AdminReviewCatalog) builder;
  @override
  Widget build(BuildContext context, WidgetRef ref) => ref
      .watch(adminReviewCatalogProvider)
      .when(
        data: (data) => builder(context, data),
        loading: () =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
        error: (error, stack) => Scaffold(
          body: SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const AdminCopy(
                      'The local review examples could not be loaded.',
                    ),
                    const SizedBox(height: 12),
                    AdminButton(
                      'Try again',
                      onPressed: () =>
                          ref.invalidate(adminReviewCatalogProvider),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}

class AdminScaffold extends StatefulWidget {
  const AdminScaffold({
    required this.active,
    required this.onDeferred,
    required this.children,
    this.scrollController,
    this.bottomActions,
    this.footer,
    this.footerNotice,
    this.contentWidth,
    this.sectionGap,
    this.horizontalPadding,
    this.topPadding,
    this.connected = false,
    this.connectedLabel = 'Account review',
    this.embedded = false,
    super.key,
  });
  final String active;
  final ValueChanged<String> onDeferred;
  final List<Widget> children;
  final ScrollController? scrollController;
  final Widget? bottomActions;
  final Widget? footer, footerNotice;
  final double? contentWidth, sectionGap, horizontalPadding, topPadding;
  final bool connected;
  final bool embedded;
  final String connectedLabel;
  @override
  State<AdminScaffold> createState() => _AdminScaffoldState();
}

class _AdminScaffoldState extends State<AdminScaffold> {
  String get _activeLabel =>
      const ['Dashboard', 'Review Queue'].contains(widget.active)
      ? 'Dashboard & Review Queue'
      : widget.active;
  bool _menu = false;
  final _toggle = FocusNode();
  @override
  void dispose() {
    _toggle.dispose();
    super.dispose();
  }

  void _close() {
    setState(() => _menu = false);
    _toggle.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.embedded) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final child in widget.children) ...[
            child,
            SizedBox(height: widget.sectionGap ?? 16),
          ],
          if (widget.bottomActions != null) widget.bottomActions!,
        ],
      );
    }
    final desktop = MediaQuery.sizeOf(context).width >= 1024;
    final compactForKeyboard =
        widget.bottomActions != null &&
        MediaQuery.viewInsetsOf(context).bottom > 0;
    final gutter = (desktop
        ? 28.0
        : MediaQuery.sizeOf(context).width >= 640
        ? 20.0
        : 12.0);
    final contentGutter = widget.horizontalPadding ?? gutter;
    return PopScope(
      canPop: !_menu,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _menu) _close();
      },
      child: Scaffold(
        bottomNavigationBar: widget.bottomActions,
        body: SafeArea(
          bottom: false,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (desktop)
                SizedBox(
                  width: 240,
                  child: ColoredBox(
                    color: adminBlue,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 20,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Image.asset(
                                'assets/images/heritage-logo.png',
                                width: 40,
                                height: 40,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: HeritageText(
                                  'Heritage Ecosystem',
                                  style: context.serif.copyWith(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          const AdminCopy('Administrative Workspace'),
                          const SizedBox(height: 8),
                          _PilotBadges(
                            connected: widget.connected,
                            label: widget.connectedLabel,
                          ),
                          const SizedBox(height: 20),
                          AdminButton(
                            'Back to Citizen App',
                            icon: 'arrow-left',
                            onPressed: () => context.go('/'),
                          ),
                          const SizedBox(height: 20),
                          _navigation(),
                          const SizedBox(height: 32),
                          AdminCopy(
                            widget.connected
                                ? 'Access is checked on the server. Record maintenance requires separate permission; some tools remain previews.'
                                : 'Local prototype — no administrative access granted.',
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              Expanded(
                child: Column(
                  children: [
                    CallbackShortcuts(
                      bindings: {
                        const SingleActivator(LogicalKeyboardKey.escape): () {
                          if (_menu) _close();
                        },
                      },
                      child: Material(
                        color: context.heritage.parchment,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: gutter,
                            vertical: 10,
                          ),
                          decoration: const BoxDecoration(
                            border: Border(
                              bottom: BorderSide(color: Color(0xFFE5E8EE)),
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  InkWell(
                                    onTap: () => context.go('/'),
                                    child: Image.asset(
                                      'assets/images/heritage-logo.png',
                                      width: 32,
                                      height: 32,
                                      semanticLabel: localize(
                                        context,
                                        'Digital Heritage Ecosystem emblem',
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        HeritageText(
                                          'Digital Heritage Ecosystem',
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          textScaler: MediaQuery.textScalerOf(
                                            context,
                                          ).clamp(maxScaleFactor: 1.3),
                                          style: TextStyle(
                                            fontSize: desktop ? 20 : 13,
                                            height: 1.5,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        HeritageText(
                                          'Administrative Workspace',
                                          maxLines: 2,
                                          textScaler: MediaQuery.textScalerOf(
                                            context,
                                          ).clamp(maxScaleFactor: 1.3),
                                          style: const TextStyle(
                                            fontSize: 10,
                                            height: 2,
                                            color: adminCoral,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  if (desktop)
                                    IconButton.filled(
                                      onPressed: () => context.go('/profile'),
                                      tooltip: localize(
                                        context,
                                        'Open citizen profile',
                                      ),
                                      icon: const ReferenceIcon(
                                        'user',
                                        color: Colors.white,
                                      ),
                                    )
                                  else
                                    IconButton(
                                      key: const Key('admin-menu-toggle'),
                                      focusNode: _toggle,
                                      onPressed: () {
                                        setState(() => _menu = !_menu);
                                        _toggle.requestFocus();
                                      },
                                      tooltip: localize(
                                        context,
                                        _menu
                                            ? 'Close workspace menu'
                                            : 'Open workspace menu',
                                      ),
                                      style: IconButton.styleFrom(
                                        backgroundColor: adminBlueStrong,
                                        minimumSize: const Size(48, 48),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                      ),
                                      icon: ReferenceIcon(
                                        _menu ? 'x' : 'menu',
                                        size: 20,
                                      ),
                                    ),
                                ],
                              ),
                              if (!desktop && !compactForKeyboard) ...[
                                const SizedBox(height: 4),
                                Wrap(
                                  alignment: WrapAlignment.spaceBetween,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  spacing: 8,
                                  children: [
                                    TextButton.icon(
                                      style: TextButton.styleFrom(
                                        minimumSize: const Size(48, 48),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 4,
                                        ),
                                      ),
                                      onPressed: () => context.go('/'),
                                      icon: const ReferenceIcon(
                                        'arrow-left',
                                        size: 16,
                                      ),
                                      label: const HeritageText(
                                        'Back to Citizen App',
                                        style: TextStyle(fontSize: 11),
                                      ),
                                    ),
                                    _PilotBadges(
                                      connected: widget.connected,
                                      label: widget.connectedLabel,
                                    ),
                                  ],
                                ),
                                if (_menu)
                                  ConstrainedBox(
                                    constraints: BoxConstraints(
                                      maxHeight:
                                          MediaQuery.sizeOf(context).height *
                                          .5,
                                    ),
                                    child: SingleChildScrollView(
                                      child: Container(
                                        color: adminBlue,
                                        padding: const EdgeInsets.all(8),
                                        child: _navigation(mobile: true),
                                      ),
                                    ),
                                  ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        key: const Key('admin-scroll'),
                        controller: widget.scrollController,
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: EdgeInsets.fromLTRB(
                          contentGutter,
                          widget.topPadding ??
                              (desktop
                                  ? 24
                                  : MediaQuery.sizeOf(context).width >= 640
                                  ? 20
                                  : 12),
                          contentGutter,
                          24 + MediaQuery.paddingOf(context).bottom,
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: widget.contentWidth ?? double.infinity,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (final child in widget.children) ...[
                                  child,
                                  SizedBox(
                                    height:
                                        widget.sectionGap ??
                                        (desktop
                                            ? 24
                                            : MediaQuery.sizeOf(
                                                    context,
                                                  ).width >=
                                                  640
                                            ? 20
                                            : 16),
                                  ),
                                ],
                                widget.footerNotice ??
                                    AdminCopy(
                                      widget.connected
                                          ? 'Review actions are sent only after your explicit confirmation. Verification and publication remain separate.'
                                          : 'Local prototype — no administrative changes are sent to a server.',
                                      center: true,
                                    ),
                                const SizedBox(height: 12),
                                widget.footer ?? const MediaRightsFooter(),
                              ],
                            ),
                          ),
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
    );
  }

  Widget _navigation({bool mobile = false}) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (label, icon, route) in adminItems)
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Semantics(
            selected: _activeLabel == label,
            child: TextButton(
              key: Key(
                'admin-nav-${label.toLowerCase().replaceAll(' & ', '-').replaceAll(' ', '-')}',
              ),
              onPressed: () {
                if (mobile) _close();
                if (route != null) {
                  context.go(route);
                } else {
                  widget.onDeferred(label);
                }
              },
              style: TextButton.styleFrom(
                alignment: Alignment.centerLeft,
                minimumSize: const Size(48, 48),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                backgroundColor: _activeLabel == label
                    ? context.heritage.heritage
                    : Colors.transparent,
                foregroundColor: _activeLabel == label
                    ? Colors.white
                    : const Color(0xFF414844),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Row(
                children: [
                  ReferenceIcon(icon, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: HeritageText(
                      label,
                      style: TextStyle(
                        fontSize: _activeLabel == label ? 14 : 12,
                        height: 2,
                        fontWeight: _activeLabel == label
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
    ],
  );
}

class _PilotBadges extends StatelessWidget {
  const _PilotBadges({this.connected = false, this.label = 'Account review'});
  final bool connected;
  final String label;
  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 4,
    runSpacing: 4,
    children: [
      const AdminBadge('Sylhet Pilot', dark: true),
      AdminBadge(connected ? label : 'Prototype preview'),
    ],
  );
}

class AdminPanel extends StatelessWidget {
  const AdminPanel({
    required this.children,
    this.title,
    this.icon,
    this.radius = 22,
    this.color = Colors.white,
    this.headerTrailing,
    this.accentTop = false,
    this.accentColor = adminCoral,
    super.key,
  });
  final List<Widget> children;
  final String? title, icon;
  final double radius;
  final Color color;
  final Widget? headerTrailing;
  final bool accentTop;
  final Color accentColor;
  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Container(
        padding: EdgeInsets.all(
          MediaQuery.sizeOf(context).width >= 1024
              ? 24
              : MediaQuery.sizeOf(context).width >= 640
              ? 20
              : 16,
        ),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: const Color(0xFFE5E8EE)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x081B4332),
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title != null) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (icon != null) ...[
                    ReferenceIcon(icon!, size: 20),
                    const SizedBox(width: 8),
                  ],
                  Expanded(child: AdminHeading(title!)),
                  if (headerTrailing != null &&
                      MediaQuery.textScalerOf(context).scale(1) <= 1.3) ...[
                    const SizedBox(width: 8),
                    headerTrailing!,
                  ],
                ],
              ),
              if (headerTrailing != null &&
                  MediaQuery.textScalerOf(context).scale(1) > 1.3) ...[
                const SizedBox(height: 8),
                Align(alignment: Alignment.centerLeft, child: headerTrailing!),
              ],
              const SizedBox(height: 16),
            ],
            ...children,
          ],
        ),
      ),
      if (accentTop)
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _AdminAccentPainter(radius, accentColor),
            ),
          ),
        ),
    ],
  );
}

class _AdminAccentPainter extends CustomPainter {
  const _AdminAccentPainter(this.radius, this.color);
  final double radius;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRRect(
      RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
    );
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, 3), Paint()..color = color);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _AdminAccentPainter oldDelegate) =>
      oldDelegate.radius != radius || oldDelegate.color != color;
}

class AdminHeading extends StatelessWidget {
  const AdminHeading(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: HeritageText(
      text,
      style: context.serif.copyWith(
        fontSize: 20,
        height: 1.4,
        fontWeight: FontWeight.w600,
        color: adminDeep,
      ),
    ),
  );
}

class AdminCopy extends StatelessWidget {
  const AdminCopy(
    this.text, {
    this.center = false,
    this.color = const Color(0xFF414844),
    this.bold = false,
    super.key,
  });
  final String text;
  final bool center, bold;
  final Color color;
  @override
  Widget build(BuildContext context) => HeritageText(
    text,
    textAlign: center ? TextAlign.center : null,
    style: TextStyle(
      fontSize: 12,
      height: 2,
      color: color,
      fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
    ),
  );
}

class AdminBadge extends StatelessWidget {
  const AdminBadge(
    this.text, {
    this.dark = false,
    this.coral = false,
    super.key,
  });
  final String text;
  final bool dark, coral;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: dark
          ? context.heritage.heritage
          : coral
          ? const Color(0xFFFFDBCF)
          : adminBlueStrong,
      borderRadius: BorderRadius.circular(6),
    ),
    child: HeritageText(
      text,
      style: context.mono.copyWith(
        fontSize: 9,
        height: 1.7,
        color: dark
            ? Colors.white
            : coral
            ? const Color(0xFF822801)
            : const Color(0xFF414844),
      ),
    ),
  );
}

class AdminButton extends StatelessWidget {
  const AdminButton(
    this.label, {
    required this.onPressed,
    this.icon,
    this.primary = false,
    this.color,
    this.buttonKey,
    super.key,
  });
  final String label;
  final String? icon;
  final VoidCallback? onPressed;
  final bool primary;
  final Color? color;
  final Key? buttonKey;
  @override
  Widget build(BuildContext context) => TextButton(
    key: buttonKey,
    onPressed: onPressed,
    style: TextButton.styleFrom(
      minimumSize: const Size(48, 48),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      backgroundColor: color ?? (primary ? adminCoral : adminBlueStrong),
      foregroundColor: primary ? Colors.white : context.heritage.heritage,
      disabledBackgroundColor: adminBlue,
      disabledForegroundColor: const Color(0xFF59665F),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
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
              height: 2,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}

class AdminNotice extends StatelessWidget {
  const AdminNotice(
    this.title,
    this.description, {
    this.warning = false,
    this.boxedIcon = false,
    this.footer,
    super.key,
  });
  final String title, description;
  final bool warning;
  final bool boxedIcon;
  final Widget? footer;
  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.all(MediaQuery.sizeOf(context).width >= 640 ? 20 : 16),
    decoration: BoxDecoration(
      color: warning ? const Color(0xFFFCE9E4) : adminNoticeBlue,
      borderRadius: BorderRadius.circular(boxedIcon ? 22 : 12),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (boxedIcon)
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: adminBlueStrong,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Center(
              child: ReferenceIcon('shield', size: 20, color: adminCoral),
            ),
          )
        else
          const ReferenceIcon('shield', size: 20, color: adminCoral),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AdminCopy(title, bold: true),
              if (description.isNotEmpty) ...[
                const SizedBox(height: 4),
                AdminCopy(description),
              ],
              if (footer != null) ...[const SizedBox(height: 8), footer!],
            ],
          ),
        ),
      ],
    ),
  );
}

class AdminHero extends StatelessWidget {
  const AdminHero({
    required this.title,
    required this.bangla,
    required this.description,
    this.dashboard = false,
    super.key,
  });
  final String title, bangla, description;
  final bool dashboard;
  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.all(
      MediaQuery.sizeOf(context).width >= 1024
          ? 24
          : MediaQuery.sizeOf(context).width >= 640
          ? 20
          : 16,
    ),
    decoration: BoxDecoration(
      color: dashboard && MediaQuery.sizeOf(context).width < 1024
          ? context.heritage.heritage
          : adminDeep,
      borderRadius: BorderRadius.circular(22),
      border: const Border(top: BorderSide(color: adminCoral, width: 3)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HeritageText(
          dashboard
              ? 'Administrative workspace · Prototype preview'
              : 'Administrative workspace',
          style: context.mono.copyWith(
            fontSize: 9,
            height: 20 / 9,
            letterSpacing: .7,
            color: const Color(0xFFA5D0B9),
          ),
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 12,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            HeritageText(
              title,
              style: context.serif.copyWith(
                fontSize: MediaQuery.sizeOf(context).width >= 1024 ? 28 : 24,
                fontWeight: FontWeight.w700,
                height: 1.35,
                color: Colors.white,
              ),
            ),
            Text(
              bangla,
              style: context.bangla.copyWith(
                fontSize: 16,
                height: 1.7,
                color: const Color(0xFFA5D0B9),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        AdminCopy(description, color: const Color(0xFFE8F2EC)),
      ],
    ),
  );
}

class AdminFeedback extends StatelessWidget {
  const AdminFeedback(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => text.isEmpty
      ? const SizedBox.shrink()
      : Semantics(liveRegion: true, child: AdminNotice(text, ''));
}

Widget adminColumns(BuildContext context, Widget left, Widget right) =>
    MediaQuery.sizeOf(context).width >= 1024
    ? Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 3, child: left),
          const SizedBox(width: 20),
          Expanded(flex: 2, child: right),
        ],
      )
    : Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [left, const SizedBox(height: 16), right],
      );
Widget adminStack(List<Widget> children) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    for (var i = 0; i < children.length; i++) ...[
      if (i > 0) const SizedBox(height: 16),
      children[i],
    ],
  ],
);
