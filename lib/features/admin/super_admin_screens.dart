import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../core/heritage_theme.dart';
import '../../l10n/heritage_localizations.dart';
import '../shared/app_chrome.dart' show WithMediaFooter;
import '../shared/reference_icon.dart';
import 'admin_widgets.dart';
import 'management_widgets.dart';
import 'records_widgets.dart';

const _superLinks = <(String, String)>[
  ('Overview', '/super-admin'),
  ('People & Admin Access', '/super-admin/people'),
];

class SuperFrame extends StatefulWidget {
  const SuperFrame({
    required this.active,
    required this.children,
    this.title,
    this.actions,
    this.connected = false,
    this.selection,
    this.navigationEnabled = true,
    super.key,
  });
  final String active;
  final String? title;
  final Widget? actions;
  final List<Widget> children;
  final bool connected;
  final String? selection;
  final bool navigationEnabled;
  @override
  State<SuperFrame> createState() => _SuperFrameState();
}

class _SuperFrameState extends State<SuperFrame> {
  bool _menu = false;
  final _toggle = FocusNode(), _scroll = ScrollController();
  @override
  void didUpdateWidget(covariant SuperFrame oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selection != widget.selection) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _scroll.hasClients) _scroll.jumpTo(0);
      });
    }
  }

  @override
  void dispose() {
    _toggle.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _close() {
    setState(() => _menu = false);
    _toggle.requestFocus();
  }

  Widget _nav(BuildContext context) => Wrap(
    spacing: 4,
    runSpacing: 4,
    children: [
      for (final (label, route) in _superLinks)
        Semantics(
          selected: widget.active == label,
          child: TextButton(
            key: Key('super-nav-$route'),
            onPressed: !widget.navigationEnabled
                ? null
                : () {
                    if (_menu) _close();
                    context.go(route);
                  },
            style: TextButton.styleFrom(
              minimumSize: const Size(48, 48),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              backgroundColor: widget.active == label
                  ? context.heritage.heritage
                  : Colors.transparent,
              foregroundColor: widget.active == label
                  ? Colors.white
                  : const Color(0xFF414844),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: HeritageText(
              label,
              style: TextStyle(
                fontSize: 12,
                height: 2,
                fontWeight: widget.active == label
                    ? FontWeight.w600
                    : FontWeight.w400,
              ),
            ),
          ),
        ),
    ],
  );
  Widget _header(BuildContext context, double gutter) => CallbackShortcuts(
    bindings: {
      const SingleActivator(LogicalKeyboardKey.escape): () {
        if (_menu) _close();
      },
    },
    child: Container(
      padding: EdgeInsets.symmetric(horizontal: gutter, vertical: 8),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFE5E8EE))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              InkWell(
                onTap: !widget.navigationEnabled ? null : () => context.go('/'),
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HeritageText(
                      'Digital Heritage Ecosystem',
                      style: context.serif.copyWith(
                        fontSize: 13,
                        height: 20 / 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const HeritageText(
                      'Super Admin Workspace',
                      style: TextStyle(
                        fontSize: 10,
                        height: 2,
                        color: Color(0xFF414844),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                key: const Key('super-menu'),
                focusNode: _toggle,
                tooltip: localize(
                  context,
                  _menu ? 'Close Super Admin menu' : 'Open Super Admin menu',
                ),
                onPressed: () => setState(() => _menu = !_menu),
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                icon: ReferenceIcon(_menu ? 'x' : 'menu', size: 24),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              AdminButton(
                'Back to Citizen App',
                compact: true,
                icon: 'arrow-left',
                onPressed: !widget.navigationEnabled
                    ? null
                    : () => context.go('/'),
              ),
              const AdminBadge('Sylhet Pilot'),
            ],
          ),
          const SizedBox(height: 8),
          if (_menu)
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: adminBlue,
                borderRadius: BorderRadius.circular(12),
              ),
              child: _nav(context),
            )
          else
            _nav(context),
        ],
      ),
    ),
  );
  @override
  Widget build(BuildContext context) => Title(
    title:
        '${localize(context, widget.title ?? widget.active)} | ${localize(context, 'Digital Heritage Ecosystem')}',
    color: context.heritage.heritage,
    child: PopScope(
      canPop: !_menu && widget.navigationEnabled,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _menu) _close();
      },
      child: Scaffold(
        bottomNavigationBar: widget.actions == null
            ? null
            : SafeArea(
                top: false,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE5E8EE)),
                  ),
                  child: widget.actions,
                ),
              ),
        body: SafeArea(
          bottom: false,
          child: LayoutBuilder(
            builder: (context, c) {
              final gutter = MediaQuery.sizeOf(context).width >= 640
                  ? 20.0
                  : 12.0;
              // Oversized chrome and keyboard viewports scroll with the form instead
              // of consuming nearly all usable space. Controllers remain above here.
              final flow =
                  _menu ||
                  MediaQuery.textScalerOf(context).scale(1) > 1.3 ||
                  c.maxHeight < 650;
              final content = Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: spaced([
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: adminNoticeBlue,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 4),
                          child: ReferenceIcon(
                            'shield',
                            size: 16,
                            color: adminCoral,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text:
                                      '${localize(context, widget.connected ? 'Super Admin access is checked by the server.' : 'Access management not connected.')} ',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                TextSpan(
                                  text: localize(
                                    context,
                                    widget.connected
                                        ? 'Home areas and Admin assignments are independent.'
                                        : 'Connect the shared backend to load this workspace. No live totals are available.',
                                  ),
                                ),
                              ],
                            ),
                            style: const TextStyle(
                              fontSize: 12,
                              height: 2,
                              letterSpacing: 0,
                              fontWeight: FontWeight.w400,
                              color: Color(0xFF414844),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  ...widget.children,
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 16,
                    ),
                    child: HeritageText(
                      widget.connected
                          ? 'Access changes require a reason and explicit confirmation. Every saved change is audited.'
                          : 'No account access has been changed.',
                      textAlign: TextAlign.center,
                      style: context.mono.copyWith(
                        fontSize: 10,
                        height: 2.4,
                        color: const Color(0xFF414844),
                      ),
                    ),
                  ),
                ], 20),
              );
              final scroll = WithMediaFooter(
                scrollKey: const Key('super-scroll'),
                controller: _scroll,
                gap: 20,
                bottomPadding: 24 + MediaQuery.paddingOf(context).bottom,
                footer: Padding(
                  padding: EdgeInsets.symmetric(horizontal: gutter),
                  child: const RecordsFooter(),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (flow) _header(context, gutter),
                    Padding(
                      padding: EdgeInsets.fromLTRB(gutter, 16, gutter, 0),
                      child: content,
                    ),
                  ],
                ),
              );
              return flow
                  ? scroll
                  : Column(
                      children: [
                        _header(context, gutter),
                        Expanded(child: scroll),
                      ],
                    );
            },
          ),
        ),
      ),
    ),
  );
}

class SuperPanel extends StatelessWidget {
  const SuperPanel({required this.children, this.gap = 12, super.key});
  final List<Widget> children;
  final double gap;
  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.all(MediaQuery.sizeOf(context).width >= 640 ? 20 : 16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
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
      children: spaced(children, gap),
    ),
  );
}
