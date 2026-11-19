import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/heritage_theme.dart';
import '../../data/administration.dart';
import '../../data/admin_records.dart';
import '../../l10n/heritage_localizations.dart';
import '../shared/reference_icon.dart';
import 'admin_widgets.dart';
import 'media_widgets.dart';
import 'records_widgets.dart';

class ManagementGate extends ConsumerWidget {
  const ManagementGate({required this.builder, super.key});
  final Widget Function(BuildContext, AdministrationCatalog) builder;
  @override
  Widget build(BuildContext context, WidgetRef ref) => Theme(
    data: Theme.of(context).copyWith(
      textTheme: Theme.of(context).textTheme.apply(letterSpacingFactor: 0),
    ),
    child: ref
        .watch(administrationProvider)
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
                      const AdminHeading('Local examples could not be loaded'),
                      const SizedBox(height: 16),
                      RecordButton(
                        'Try again',
                        onPressed: () {
                          ref.invalidate(adminRecordsProvider);
                          ref.invalidate(administrationProvider);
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
}

class ManagementFrame extends StatefulWidget {
  const ManagementFrame({
    required this.active,
    required this.children,
    this.title,
    this.actions,
    this.controller,
    super.key,
  });
  final String active;
  final String? title;
  final List<Widget> children;
  final Widget? actions;
  final ScrollController? controller;
  @override
  State<ManagementFrame> createState() => _ManagementFrameState();
}

class _ManagementFrameState extends State<ManagementFrame> {
  final _scroll = ScrollController();
  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final notice = switch (widget.active) {
      'Verification Manager' =>
        'Local prototype — no verification decisions are saved or sent to a server.',
      'Status Manager' =>
        'Local prototype — no publication decisions or visibility changes are sent to a server.',
      'Tags Manager' =>
        'Local prototype — no tags or record assignments are saved or sent to a server.',
      _ => 'Local prototype — no administrative changes are sent to a server.',
    };
    return Title(
      title:
          '${localize(context, widget.title ?? widget.active)} | ${localize(context, 'Digital Heritage Ecosystem')}',
      color: context.heritage.heritage,
      child: AdminScaffold(
        active: widget.active,
        onDeferred: (label) => ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: HeritageText(adminDeferredMessage(label))),
        ),
        contentWidth: 580,
        sectionGap: 16,
        horizontalPadding: MediaQuery.sizeOf(context).width >= 640 ? 20 : 12,
        topPadding: MediaQuery.sizeOf(context).width >= 640 ? 20 : 12,
        scrollController: widget.controller ?? _scroll,
        bottomActions: widget.actions,
        footer: const RecordsFooter(),
        footerNotice: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          child: HeritageText(
            notice,
            textAlign: TextAlign.center,
            style: context.mono.copyWith(
              fontSize: 10,
              height: 2.4,
              color: const Color(0xFF414844),
            ),
          ),
        ),
        children: widget.children,
      ),
    );
  }
}

class ManagementTitle extends StatelessWidget {
  const ManagementTitle(
    this.title,
    this.bangla, {
    this.copy,
    this.green = false,
    this.inlineBangla = false,
    this.superStyle = false,
    super.key,
  });
  final String title, bangla;
  final String? copy;
  final bool green;
  final bool inlineBangla, superStyle;
  @override
  Widget build(BuildContext context) => Container(
    padding: green ? const EdgeInsets.all(20) : EdgeInsets.zero,
    decoration: green
        ? BoxDecoration(
            color: context.heritage.heritage,
            borderRadius: BorderRadius.circular(12),
            border: Border(
              bottom: BorderSide(color: context.heritage.terracotta, width: 4),
            ),
          )
        : null,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: inlineBangla ? 8 : 0,
          crossAxisAlignment: inlineBangla
              ? WrapCrossAlignment.center
              : WrapCrossAlignment.start,
          direction: inlineBangla ? Axis.horizontal : Axis.vertical,
          children: [
            Semantics(
              header: true,
              child: HeritageText(
                title,
                style: context.serif.copyWith(
                  fontSize: superStyle ? 23 : 24,
                  height: superStyle ? 32 / 23 : 4 / 3,
                  fontWeight: superStyle ? FontWeight.w700 : FontWeight.w600,
                  color: green ? Colors.white : adminDeep,
                ),
              ),
            ),
            if (!inlineBangla) SizedBox(height: superStyle ? 8 : 4),
            Text(
              bangla,
              style: context.bangla.copyWith(
                fontSize: superStyle ? 14 : 16,
                height: superStyle ? 2 : 1.75,
                color: green ? Colors.white : adminCoral,
              ),
            ),
          ],
        ),
        if (copy != null) ...[
          SizedBox(height: green ? 12 : 8),
          HeritageText(
            copy!,
            style: TextStyle(
              fontSize: superStyle ? 14 : 12,
              height: 2,
              color: green ? Colors.white : const Color(0xFF414844),
            ),
          ),
        ],
      ],
    ),
  );
}

class ManagementNotice extends StatelessWidget {
  const ManagementNotice(
    this.copy, {
    this.heading,
    this.color = adminBlueStrong,
    this.icon,
    this.literal = false,
    this.iconColor = adminCoral,
    super.key,
  });
  final String copy;
  final String? heading, icon;
  final Color color;
  final Color iconColor;
  final bool literal;
  @override
  Widget build(BuildContext context) => MediaPanel(
    color: color,
    bordered: false,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (icon != null) ...[
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: ReferenceIcon(icon!, size: 20, color: iconColor),
          ),
          const SizedBox(width: 8),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (heading != null) ...[
                HeritageText(
                  heading!,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 24 / 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
              ],
              if (literal)
                Text(copy, style: const TextStyle(fontSize: 12, height: 2))
              else
                AdminCopy(copy),
            ],
          ),
        ),
      ],
    ),
  );
}

class ManagementSection extends StatelessWidget {
  const ManagementSection(
    this.title, {
    required this.children,
    this.panel = false,
    this.trailing,
    this.compact = false,
    super.key,
  });
  final String title;
  final List<Widget> children;
  final bool panel;
  final Widget? trailing;
  final bool compact;
  @override
  Widget build(BuildContext context) {
    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (compact)
              Text(
                localize(context, title).toUpperCase(),
                style: const TextStyle(
                  fontSize: 14,
                  height: 2,
                  fontWeight: FontWeight.w700,
                ),
              )
            else
              AdminHeading(title),
            ?trailing,
          ],
        ),
        const SizedBox(height: 12),
        ...spaced(children, 12),
      ],
    );
    return panel ? MediaPanel(child: column) : column;
  }
}

List<Widget> spaced(List<Widget> children, [double gap = 16]) => [
  for (var i = 0; i < children.length; i++) ...[
    children[i],
    if (i < children.length - 1) SizedBox(height: gap),
  ],
];

class ManagementField extends StatelessWidget {
  const ManagementField(
    this.label, {
    required this.controller,
    required this.id,
    this.lines = 1,
    this.error,
    this.hint,
    this.onChanged,
    this.focusNode,
    super.key,
  });
  final String label, id;
  final TextEditingController controller;
  final int lines;
  final String? error, hint;
  final ValueChanged<String>? onChanged;
  final FocusNode? focusNode;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      HeritageText(
        label,
        style: TextStyle(
          fontSize: 12,
          height: 2,
          fontWeight: FontWeight.w600,
          color: context.heritage.heritage,
        ),
      ),
      const SizedBox(height: 4),
      Semantics(
        label: localize(context, label),
        child: TextField(
          key: Key(id),
          controller: controller,
          focusNode: focusNode,
          minLines: lines,
          maxLines: lines == 1 ? 1 : lines + 3,
          style: const TextStyle(fontSize: 14, height: 24 / 14),
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: hint == null ? null : localize(context, hint!),
            floatingLabelBehavior: FloatingLabelBehavior.never,
            errorText: error == null || error!.isEmpty
                ? null
                : localize(context, error!),
            errorMaxLines: 4,
            hintStyle: const TextStyle(fontSize: 14),
            labelStyle: const TextStyle(
              fontSize: 14,
              color: Colors.transparent,
            ),
            contentPadding: const EdgeInsets.all(12),
            filled: true,
            fillColor: adminBlue,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE5E8EE)),
            ),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
      ),
    ],
  );
}

class ManagementSearch extends StatelessWidget {
  const ManagementSearch(
    this.label, {
    required this.controller,
    required this.onChanged,
    required this.id,
    this.fill = Colors.white,
    super.key,
  });
  final String label, id;
  final Color fill;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  @override
  Widget build(BuildContext context) => TextField(
    key: Key(id),
    controller: controller,
    onChanged: onChanged,
    style: const TextStyle(fontSize: 16, height: 1.5),
    decoration: InputDecoration(
      labelText: localize(context, label),
      hintText: localize(context, label),
      floatingLabelBehavior: FloatingLabelBehavior.never,
      labelStyle: const TextStyle(fontSize: 16),
      hintStyle: const TextStyle(fontSize: 16),
      filled: true,
      fillColor: fill,
      contentPadding: const EdgeInsets.all(12),
      constraints: const BoxConstraints(minHeight: 48),
      prefixIcon: const Padding(
        padding: EdgeInsets.all(12),
        child: ReferenceIcon('search', size: 20),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide.none,
      ),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
    ),
  );
}

class ManagementChip extends StatelessWidget {
  const ManagementChip(
    this.label, {
    required this.selected,
    required this.onPressed,
    this.icon,
    this.strong = true,
    super.key,
  });
  final String label;
  final bool selected;
  final VoidCallback onPressed;
  final String? icon;
  final bool strong;
  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    child: TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        backgroundColor: selected ? context.heritage.heritage : adminBlueStrong,
        foregroundColor: selected ? Colors.white : context.heritage.heritage,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            ReferenceIcon(
              icon!,
              size: 16,
              color: selected ? Colors.white : context.heritage.heritage,
            ),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: HeritageText(
              label,
              style: TextStyle(
                fontSize: 12,
                height: 2,
                fontWeight: strong ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class ManagementChoice extends StatelessWidget {
  const ManagementChoice(
    this.label, {
    required this.selected,
    required this.onChanged,
    this.checkbox = false,
    this.description,
    this.compact = false,
    super.key,
  });
  final String label;
  final String? description;
  final bool selected, checkbox;
  final bool compact;
  final VoidCallback onChanged;
  @override
  Widget build(BuildContext context) => Semantics(
    checked: selected,
    inMutuallyExclusiveGroup: !checkbox,
    child: Material(
      color: compact
          ? adminBlue
          : selected && !checkbox
          ? const Color(0xFFFFF2EC)
          : Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onChanged,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          constraints: BoxConstraints(minHeight: compact ? 48 : 56),
          padding: EdgeInsets.all(compact ? 12 : 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: compact
                ? null
                : Border.all(
                    color: selected && !checkbox
                        ? adminCoral
                        : const Color(0xFFE5E8EE),
                  ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(
                child: Container(
                  width: 20,
                  height: 20,
                  margin: const EdgeInsets.only(top: 2),
                  decoration: BoxDecoration(
                    color: selected
                        ? (checkbox ? context.heritage.heritage : adminCoral)
                        : Colors.transparent,
                    border: Border.all(
                      color: selected ? adminCoral : const Color(0xFF717973),
                    ),
                    borderRadius: BorderRadius.circular(checkbox ? 3 : 10),
                  ),
                  child: selected
                      ? ReferenceIcon('check', size: 16, color: Colors.white)
                      : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    HeritageText(
                      label,
                      style: TextStyle(
                        fontSize: 14,
                        height: 24 / 14,
                        fontWeight: checkbox
                            ? FontWeight.w400
                            : FontWeight.w600,
                      ),
                    ),
                    if (description != null) ...[
                      const SizedBox(height: 4),
                      AdminCopy(description!),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class ManagementRecordCard extends StatelessWidget {
  const ManagementRecordCard(
    this.record,
    this.catalog, {
    this.action,
    this.route,
    this.publication = false,
    this.description = false,
    this.overlayBadges = false,
    this.showStatus = true,
    this.workflowMetadata = true,
    this.bodyNote,
    this.actionIcon,
    this.inset = false,
    this.badgeAfterLocation = false,
    super.key,
  });
  final AdminHeritageRecord record;
  final AdministrationCatalog catalog;
  final String? action, route;
  final bool publication, description;
  final bool overlayBadges, showStatus, workflowMetadata;
  final String? bodyNote, actionIcon;
  final bool inset, badgeAfterLocation;
  @override
  Widget build(BuildContext context) {
    final image = catalog.heritage.images[record.imageId]!;
    return MediaPanel(
      padding: inset ? 16 : 0,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: inset
                ? BorderRadius.circular(8)
                : const BorderRadius.vertical(top: Radius.circular(12)),
            child: ColoredBox(
              color: adminBlueStrong,
              child: Stack(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: MediaQuery.sizeOf(context).width >= 640
                        ? 288
                        : publication
                        ? 240
                        : 224,
                    child: Image.asset(
                      image.assetPath,
                      semanticLabel: localize(context, image.alt),
                      fit: record.imageFit == 'contain'
                          ? BoxFit.contain
                          : BoxFit.cover,
                    ),
                  ),
                  if (overlayBadges)
                    Positioned(
                      top: 12,
                      left: inset ? null : 12,
                      right: 12,
                      child: Wrap(
                        alignment: inset
                            ? WrapAlignment.end
                            : WrapAlignment.start,
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          RecordPillarBadge(record.pillar),
                          if (showStatus) RecordStatusBadge(record.status),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: inset
                ? const EdgeInsets.only(top: 12)
                : const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: spaced([
                if (!overlayBadges && !badgeAfterLocation)
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      RecordPillarBadge(record.pillar),
                      if (showStatus) RecordStatusBadge(record.status),
                    ],
                  ),
                AdminHeading(record.fields[RecordField.title]),
                if (record.fields[RecordField.titleBangla].isNotEmpty)
                  Text(
                    record.fields[RecordField.titleBangla],
                    style: context.bangla.copyWith(
                      fontSize: 16,
                      height: 1.75,
                      color: adminCoral,
                    ),
                  ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: ReferenceIcon(
                        'location',
                        size: 16,
                        color: adminCoral,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(child: AdminCopy(record.location)),
                  ],
                ),
                if (description)
                  AdminCopy(record.fields[RecordField.description]),
                if (badgeAfterLocation)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: RecordPillarBadge(record.pillar),
                  ),
                if (publication && workflowMetadata)
                  const ManagementNotice(
                    'Publication workflow: Not connected',
                    heading: 'Workflow Status',
                    color: adminBlue,
                  ),
                if (bodyNote != null)
                  Padding(
                    padding: EdgeInsets.only(top: inset ? 8 : 0),
                    child: inset
                        ? MediaPanel(
                            color: adminBlue,
                            padding: 12,
                            bordered: false,
                            child: RecordMeta(bodyNote!, uppercase: false),
                          )
                        : ManagementNotice(bodyNote!, color: adminBlue),
                  ),
                if (action != null)
                  MediaAction(
                    action!,
                    key: Key('manage-open-${record.id}'),
                    icon: actionIcon ?? (publication ? 'eye' : 'check'),
                    background: context.heritage.heritage,
                    foreground: Colors.white,
                    center: true,
                    semanticLabel:
                        '$action: ${record.fields[RecordField.title]}',
                    onPressed: () => context.push(route!),
                  ),
              ], inset ? 4 : 8),
            ),
          ),
        ],
      ),
    );
  }
}

class ManagementValues extends StatelessWidget {
  const ManagementValues(this.values, {this.literalKeys = const {}, super.key});
  final Map<String, String> values;
  final Set<String> literalKeys;
  @override
  Widget build(BuildContext context) => MediaPanel(
    color: adminBlue,
    padding: 12,
    bordered: false,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: spaced([
        for (final entry in values.entries)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AdminCopy(entry.key, bold: true, color: const Color(0xFF59615C)),
              const SizedBox(height: 4),
              if (literalKeys.contains(entry.key) && entry.value.isNotEmpty)
                Text(
                  entry.value,
                  style: const TextStyle(fontSize: 14, height: 2),
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final line
                        in (entry.value.isEmpty
                                ? 'None provided.'
                                : entry.value)
                            .split('\n'))
                      HeritageText(
                        line,
                        style: const TextStyle(fontSize: 14, height: 2),
                      ),
                  ],
                ),
            ],
          ),
      ], 12),
    ),
  );
}

class ManagementChanges extends StatelessWidget {
  const ManagementChanges(
    this.changes, {
    this.literalProposals = false,
    super.key,
  });
  final List<ValueChange> changes;
  final bool literalProposals;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: spaced([
      for (final change in changes)
        MediaPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AdminCopy(change.field, bold: true),
              const SizedBox(height: 8),
              ManagementValues({
                'Current example': change.current,
                'Proposed': change.proposed,
              }, literalKeys: literalProposals ? {'Proposed'} : {}),
            ],
          ),
        ),
    ], 12),
  );
}

Widget managementBack(BuildContext context, String label, String route) =>
    MediaAction(label, shrink: true, onPressed: () => context.go(route));
Widget managementError(String text) => Semantics(
  liveRegion: true,
  child: ManagementNotice(text, color: const Color(0xFFFFDAD6)),
);
Widget managementActions(List<Widget> actions) => LayoutBuilder(
  builder: (context, c) {
    if (c.maxWidth < 300 || MediaQuery.textScalerOf(context).scale(1) > 1.3) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: spaced(actions, 8),
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < actions.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(child: actions[i]),
        ],
      ],
    );
  },
);
Future<T?> managementSheet<T>(BuildContext context, Widget child) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: false,
      backgroundColor: context.heritage.parchment,
      barrierLabel: localize(context, 'Close Preview'),
      constraints: const BoxConstraints(maxWidth: 620),
      builder: (context) => CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.escape): () =>
              Navigator.of(context).pop(),
        },
        child: Focus(
          autofocus: true,
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * .9,
              ),
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  16,
                  16,
                  16,
                  16 + MediaQuery.paddingOf(context).bottom,
                ),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
Future<void> managementReveal(GlobalKey key, {FocusNode? focus}) async {
  await WidgetsBinding.instance.endOfFrame;
  if (key.currentContext == null) return;
  focus?.requestFocus();
  await Scrollable.ensureVisible(
    key.currentContext!,
    alignment: .05,
    duration: Duration.zero,
  );
}
