import 'package:digital_heritage_app/l10n/heritage_localizations.dart';
import 'package:flutter/widgets.dart';

class EnglishTestLocale extends LocaleController {
  @override
  Locale? build() => const Locale('en');
}

final englishLocaleOverride = localeProvider.overrideWith(
  EnglishTestLocale.new,
);
