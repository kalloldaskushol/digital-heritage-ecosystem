import 'dart:convert';
import 'dart:io';

/// ARB coverage check. Proper names, IDs and user-entered text are not translated.
void main() {
  final english =
      jsonDecode(File('lib/l10n/app_en.arb').readAsStringSync())
          as Map<String, dynamic>;
  final bangla =
      jsonDecode(File('lib/l10n/app_bn.arb').readAsStringSync())
          as Map<String, dynamic>;
  final keys = english.keys.where((key) => !key.startsWith('@')).toSet();
  final translatedKeys = bangla.keys
      .where((key) => !key.startsWith('@'))
      .toSet();
  final errors = <String>[];
  if (keys.difference(translatedKeys).isNotEmpty ||
      translatedKeys.difference(keys).isNotEmpty) {
    errors.add('English and Bangla ARB key sets differ.');
  }
  final placeholders = RegExp(r'\{arg\d+\}');
  // These inherited messages pass an English plural suffix as arg1. Bangla
  // expresses the count directly and deliberately has no English "s" suffix.
  const omittedPluralSuffixes = {
    'me6fbf67e76ea',
    'm25abe32208e0',
    'mff4e286f6b2f',
    'm3db028470eaf',
    'm135106d048bd',
  };
  for (final key in keys) {
    final source = english[key] as String;
    final translation = bangla[key] as String?;
    if (translation == null || translation.trim().isEmpty) {
      errors.add('$key has no Bangla message.');
      continue;
    }
    final expected = placeholders.allMatches(source).map((m) => m[0]).toSet();
    if (omittedPluralSuffixes.contains(key)) expected.remove('{arg1}');
    final actual = placeholders
        .allMatches(translation)
        .map((m) => m[0])
        .toSet();
    if (expected.difference(actual).isNotEmpty ||
        actual.difference(expected).isNotEmpty) {
      errors.add('$key has mismatched placeholders.');
    }
  }
  if (errors.isNotEmpty) {
    stderr.writeln(errors.join('\n'));
    exitCode = 1;
  } else {
    stdout.writeln(
      'Localization check passed: ${keys.length} matched English/Bangla messages.',
    );
  }
}
