import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/heritage_theme.dart';
import '../../data/admin_records.dart';
import '../../l10n/heritage_localizations.dart';
import '../shared/reference_icon.dart';
import 'admin_widgets.dart';

class AdminRecordsGate extends ConsumerWidget {
  const AdminRecordsGate({required this.builder, super.key});
  final Widget Function(BuildContext, AdminRecordsCatalog) builder;
  @override
  Widget build(BuildContext context, WidgetRef ref) => Theme(
    data: Theme.of(context).copyWith(
      textTheme: Theme.of(context).textTheme.apply(letterSpacingFactor: 0),
    ),
    child: ref
        .watch(adminRecordsProvider)
        .when(
          data: (catalog) => builder(context, catalog),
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
                        'The local heritage records could not be loaded.',
                      ),
                      const SizedBox(height: 16),
                      AdminButton(
                        'Try again',
                        onPressed: () => ref.invalidate(adminRecordsProvider),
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

class RecordMeta extends StatelessWidget {
  const RecordMeta(
    this.text, {
    this.color = const Color(0xFF59615C),
    this.uppercase = true,
    super.key,
  });
  final String text;
  final Color color;
  final bool uppercase;
  @override
  Widget build(BuildContext context) => Text(
    uppercase ? localize(context, text).toUpperCase() : localize(context, text),
    style: context.mono.copyWith(
      fontSize: 10,
      height: 2,
      color: color,
      letterSpacing: .5,
    ),
  );
}

/// The reference's administrative footer is quiet, not the citizen green panel.
/// The mobile editor reserves its main/footer gaps around fixed form actions.
class RecordsFooter extends StatelessWidget {
  const RecordsFooter({this.editing = false, super.key});
  final bool editing;
  @override
  Widget build(BuildContext context) => Padding(
    key: const Key('record-footer'),
    padding: EdgeInsets.only(top: editing ? 180 : 20, bottom: editing ? 96 : 0),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextButton(
          onPressed: () => context.push('/image-credits'),
          style: TextButton.styleFrom(
            minimumSize: const Size(48, 48),
            foregroundColor: const Color(0xFF536059),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const HeritageText(
            'Image credits & media rights',
            style: TextStyle(
              fontSize: 12,
              height: 2,
              fontWeight: FontWeight.w600,
              decoration: TextDecoration.underline,
              decorationColor: Color(0xFF8FB39F),
            ),
          ),
        ),
        const SizedBox(height: 8),
        LanguageControl(
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF536059),
            side: BorderSide(color: Colors.white.withValues(alpha: .3)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            textStyle: TextStyle(
              fontFamily: Theme.of(context).textTheme.labelLarge?.fontFamily,
              fontFamilyFallback: const ['NotoSerifBengali'],
              letterSpacing: 0,
              fontSize: 14,
              height: 24 / 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}

class RecordsFooterNotice extends StatelessWidget {
  const RecordsFooterNotice({super.key});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
    child: HeritageText(
      'Local prototype — no administrative changes are sent to a server.',
      textAlign: TextAlign.center,
      style: context.mono.copyWith(
        fontSize: 10,
        height: 2.4,
        color: const Color(0xFF414844),
      ),
    ),
  );
}

class RecordPillarBadge extends StatelessWidget {
  const RecordPillarBadge(this.pillar, {super.key});
  final RecordPillar pillar;
  @override
  Widget build(BuildContext context) => _RecordBadge(
    icon: pillar.icon,
    label: pillar.label,
    background: adminBlueStrong,
    color: context.heritage.heritage,
  );
}

class RecordStatusBadge extends StatelessWidget {
  const RecordStatusBadge(this.status, {super.key});
  final RecordContentStatus status;
  @override
  Widget build(BuildContext context) => _RecordBadge(
    label: status.label,
    background: status == RecordContentStatus.sourceReviewed
        ? const Color(0xFFC1ECD4)
        : const Color(0xFFFFDBCF),
    color: status == RecordContentStatus.sourceReviewed
        ? adminDeep
        : const Color(0xFF822801),
    dot: true,
  );
}

class _RecordBadge extends StatelessWidget {
  const _RecordBadge({
    required this.label,
    required this.background,
    required this.color,
    this.icon,
    this.dot = false,
  });
  final String label;
  final Color background, color;
  final String? icon;
  final bool dot;
  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    widthFactor: 1,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(dot ? 8 : 4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: ReferenceIcon(icon!, size: 16, color: color),
            ),
            const SizedBox(width: 6),
          ],
          if (dot) ...[
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Container(
                width: 4,
                height: 4,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
            ),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: HeritageText(
              label,
              style: TextStyle(fontSize: 11, height: 20 / 11, color: color),
            ),
          ),
        ],
      ),
    ),
  );
}

class RecordButton extends StatelessWidget {
  const RecordButton(
    this.label, {
    required this.onPressed,
    this.icon,
    this.primary = false,
    this.green = false,
    this.plain = false,
    this.link = false,
    this.compact = false,
    this.focusNode,
    super.key,
  });
  final String label;
  final VoidCallback onPressed;
  final String? icon;
  final bool primary, green, plain, link, compact;
  final FocusNode? focusNode;
  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onPressed,
    focusNode: focusNode,
    style: TextButton.styleFrom(
      minimumSize: const Size(48, 48),
      padding: EdgeInsets.symmetric(
        horizontal: link
            ? 0
            : compact
            ? 8
            : 12,
        vertical: compact ? 8 : 12,
      ),
      backgroundColor: plain || link
          ? Colors.transparent
          : green
          ? context.heritage.heritage
          : primary
          ? adminCoral
          : adminBlueStrong,
      foregroundColor: primary || green
          ? Colors.white
          : plain
          ? adminCoral
          : context.heritage.heritage,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
    child: Row(
      mainAxisSize: plain || link ? MainAxisSize.min : MainAxisSize.max,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          ReferenceIcon(icon!, size: 16),
          const SizedBox(width: 6),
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

class RecordTitlePanel extends StatelessWidget {
  const RecordTitlePanel({
    required this.title,
    required this.bangla,
    required this.notice,
    this.description,
    this.eyebrow,
    this.focusNode,
    this.inlineBangla = true,
    super.key,
  });
  final String title, bangla, notice;
  final String? description, eyebrow;
  final FocusNode? focusNode;
  final bool inlineBangla;
  @override
  Widget build(BuildContext context) => Focus(
    focusNode: focusNode,
    includeSemantics: false,
    child: AdminPanel(
      radius: 12,
      accentTop: true,
      children: [
        if (eyebrow != null) ...[
          RecordMeta(eyebrow!, color: adminCoral),
          const SizedBox(height: 4),
        ],
        if (inlineBangla)
          Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Semantics(
                container: true,
                header: true,
                child: HeritageText(
                  title,
                  style: context.serif.copyWith(
                    fontSize: MediaQuery.sizeOf(context).width >= 1024
                        ? 28
                        : 24,
                    fontWeight: FontWeight.w600,
                    height: 1.35,
                    color: adminDeep,
                  ),
                ),
              ),
              Text(
                bangla,
                style: context.bangla.copyWith(
                  fontSize: 16,
                  height: 1.75,
                  color: adminCoral,
                ),
              ),
            ],
          )
        else ...[
          Semantics(
            container: true,
            header: true,
            child: HeritageText(
              title,
              style: context.serif.copyWith(
                fontSize: MediaQuery.sizeOf(context).width >= 1024 ? 28 : 24,
                fontWeight: FontWeight.w600,
                height: 4 / 3,
                color: adminDeep,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            bangla,
            style: context.bangla.copyWith(
              fontSize: 16,
              height: 1.75,
              color: adminCoral,
            ),
          ),
        ],
        if (description != null) ...[
          const SizedBox(height: 8),
          HeritageText(
            description!,
            style: const TextStyle(
              fontSize: 14,
              height: 24 / 14,
              color: Color(0xFF414844),
            ),
          ),
        ],
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: adminNoticeBlue,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 3),
                child: ReferenceIcon('shield', size: 20, color: adminCoral),
              ),
              const SizedBox(width: 10),
              Expanded(child: AdminCopy(notice)),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Shared form/pair layout follows the reference's 640px breakpoint and wraps
/// safely when enlarged text makes compact columns unsuitable.
Widget recordColumns(
  BuildContext context,
  List<Widget> children, {
  int columns = 2,
  double gap = 16,
}) => LayoutBuilder(
  builder: (context, constraints) {
    final count =
        MediaQuery.sizeOf(context).width >= 640 &&
            constraints.maxWidth >= 440 &&
            MediaQuery.textScalerOf(context).scale(1) <= 1.3
        ? columns
        : 1;
    final width = (constraints.maxWidth - gap * (count - 1)) / count;
    return Wrap(
      spacing: gap,
      runSpacing: gap,
      children: [
        for (final child in children) SizedBox(width: width, child: child),
      ],
    );
  },
);

class RecordChangesList extends StatelessWidget {
  const RecordChangesList(this.changes, {super.key});
  final List<RecordFieldChange> changes;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final change in changes) ...[
        Semantics(
          label: localize(context, 'Change: ${change.field.label}'),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: const Color(0xFFE5E8EE)),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HeritageText(
                  change.field.label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    height: 2,
                    color: adminCoral,
                  ),
                ),
                const SizedBox(height: 8),
                recordColumns(context, [
                  _changeValue(
                    context,
                    'Current',
                    change.current,
                    proposed: false,
                  ),
                  _changeValue(
                    context,
                    'Proposed',
                    change.proposed,
                    proposed: true,
                  ),
                ], gap: 12),
              ],
            ),
          ),
        ),
        SizedBox(height: identical(change, changes.last) ? 16 : 12),
      ],
    ],
  );
  Widget _changeValue(
    BuildContext context,
    String label,
    String value, {
    required bool proposed,
  }) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: proposed ? const Color(0xFFE7F4EC) : adminBlue,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RecordMeta(label),
        const SizedBox(height: 4),
        if (proposed && value.isNotEmpty)
          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              height: 2,
              color: Color(0xFF414844),
            ),
          )
        else
          AdminCopy(value.isEmpty ? 'Not provided' : value),
      ],
    ),
  );
}
