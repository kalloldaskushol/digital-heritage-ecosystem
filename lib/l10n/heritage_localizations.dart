import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'catalog.g.dart';
import 'generated/app_localizations.dart';

final localeProvider = NotifierProvider<LocaleController, Locale?>(
  LocaleController.new,
);

class LocaleController extends Notifier<Locale?> {
  @override
  Locale? build() => null;
  void choose(String language) {
    if (language != 'en' && language != 'bn') {
      throw ArgumentError.value(language);
    }
    state = Locale(language);
  }
}

final _bangla = lookupAppLocalizations(const Locale('bn'));
final _patterns = catalogPatterns
    .map((entry) {
      final pieces = entry.source.split(RegExp(r'\{\d+\}'));
      return (RegExp('^${pieces.map(RegExp.escape).join('(.*?)')}\$'), entry);
    })
    .toList(growable: false);

String translated(String text, AppLocalizations messages, [int depth = 0]) {
  if (messages.localeName == 'en' || depth > 3) return text;
  final key = text.replaceAll(RegExp(r'\s+'), ' ').trim();
  final exact = catalogMessages[key];
  if (exact != null) return exact(messages);
  for (final (regex, entry) in _patterns) {
    final match = regex.firstMatch(key);
    if (match != null) {
      return entry.render(messages, [
        for (var i = 1; i <= match.groupCount; i++)
          translated(match.group(i)!, messages, depth + 1),
      ]);
    }
  }
  for (final separator in ['\n', ' / ', ' · ', ' • ', ' | ']) {
    if (text.contains(separator)) {
      return text
          .split(separator)
          .map((part) => translated(part, messages, depth + 1))
          .join(separator);
    }
  }
  return text;
}

String localize(BuildContext context, String text) =>
    translated(text, AppLocalizations.of(context));
String preferredLocalizedText(
  BuildContext context,
  String original,
  String? bangla,
) =>
    Localizations.localeOf(context).languageCode == 'bn' &&
        bangla != null &&
        bangla.trim().isNotEmpty
    ? bangla
    : original;

bool bilingualMatches(Iterable<String> values, String query) {
  final needle = query.trim().toLowerCase();
  return values.any(
    (value) =>
        value.toLowerCase().contains(needle) ||
        translated(value, _bangla).toLowerCase().contains(needle),
  );
}

/// Display-only localization. Controllers, IDs, URLs, and stored values are never rewritten.
class HeritageText extends StatelessWidget {
  const HeritageText(
    this.data, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.textScaler,
    this.softWrap,
    this.semanticsLabel,
  });
  final String data;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final TextScaler? textScaler;
  final bool? softWrap;
  final String? semanticsLabel;
  @override
  Widget build(BuildContext context) => Text(
    localize(context, data),
    style: style,
    textAlign: textAlign,
    maxLines: maxLines,
    overflow: overflow,
    textScaler: textScaler,
    softWrap: softWrap,
    semanticsLabel: semanticsLabel == null
        ? null
        : localize(context, semanticsLabel!),
  );
}

class LanguageOpening extends ConsumerWidget {
  const LanguageOpening({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Card(
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      'assets/images/heritage-logo.png',
                      width: 80,
                      height: 80,
                      semanticLabel: 'Digital Heritage Ecosystem',
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Digital Heritage Ecosystem',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const Text(
                      'বাংলাদেশের ঐতিহ্য',
                      style: TextStyle(fontFamily: 'NotoSerifBengali'),
                    ),
                    const SizedBox(height: 24),
                    Semantics(
                      header: true,
                      child: const Text(
                        'Choose your language\nআপনার ভাষা নির্বাচন করুন',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 24,
                          height: 1.6,
                          fontFamilyFallback: ['NotoSerifBengali'],
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    _LanguageChoices(
                      opening: true,
                      choose: (value) =>
                          ref.read(localeProvider.notifier).choose(value),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _LanguageChoices extends StatelessWidget {
  const _LanguageChoices({required this.choose, this.opening = false});
  final ValueChanged<String> choose;
  final bool opening;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      FilledButton(
        key: const Key('choose-bn'),
        onPressed: () => choose('bn'),
        style: FilledButton.styleFrom(minimumSize: const Size(48, 64)),
        child: opening
            ? const Text(
                'বাংলা',
                style: TextStyle(fontFamily: 'NotoSerifBengali', fontSize: 20),
              )
            : const HeritageText('Bangla', style: TextStyle(fontSize: 20)),
      ),
      const SizedBox(height: 12),
      OutlinedButton(
        key: const Key('choose-en'),
        onPressed: () => choose('en'),
        style: OutlinedButton.styleFrom(minimumSize: const Size(48, 64)),
        child: const HeritageText('English', style: TextStyle(fontSize: 20)),
      ),
    ],
  );
}

class LanguageControl extends ConsumerWidget {
  const LanguageControl({this.onDark = false, this.style, super.key});
  final bool onDark;
  final ButtonStyle? style;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isBangla = Localizations.localeOf(context).languageCode == 'bn';
    final currentLanguage = localize(context, isBangla ? 'Bangla' : 'English');
    return OutlinedButton(
      key: const Key('change-language'),
      onPressed: () async {
        final language = await showDialog<String>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const HeritageText('Choose your language'),
            content: SizedBox(
              width: 360,
              child: SingleChildScrollView(
                child: _LanguageChoices(
                  choose: (value) => Navigator.pop(dialogContext, value),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const HeritageText('Close'),
              ),
            ],
          ),
        );
        if (language != null && context.mounted) {
          ref.read(localeProvider.notifier).choose(language);
        }
      },
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        foregroundColor: onDark
            ? Colors.white
            : Theme.of(context).colorScheme.primary,
      ).merge(style),
      child: Text(
        '${localize(context, 'Language')}: $currentLanguage',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: isBangla ? 'NotoSerifBengali' : 'PlusJakartaSans',
          fontFamilyFallback: const ['NotoSerifBengali'],
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
