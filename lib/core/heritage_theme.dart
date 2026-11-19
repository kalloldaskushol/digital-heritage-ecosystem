import 'package:flutter/material.dart';

@immutable
class HeritageTheme extends ThemeExtension<HeritageTheme> {
  const HeritageTheme({
    required this.heritage,
    required this.heritageDeep,
    required this.heritageSoft,
    required this.terracotta,
    required this.terracottaDeep,
    required this.parchment,
    required this.ink,
    required this.muted,
    required this.line,
  });

  final Color heritage;
  final Color heritageDeep;
  final Color heritageSoft;
  final Color terracotta;
  final Color terracottaDeep;
  final Color parchment;
  final Color ink;
  final Color muted;
  final Color line;

  static const light = HeritageTheme(
    heritage: Color(0xFF1B4332),
    heritageDeep: Color(0xFF0B3222),
    heritageSoft: Color(0xFFE7F4EC),
    terracotta: Color(0xFFEB5737),
    terracottaDeep: Color(0xFFB74026),
    parchment: Color(0xFFF6F7FB),
    ink: Color(0xFF172019),
    muted: Color(0xFF6E756F),
    line: Color(0xFFE5E8E5),
  );

  @override
  HeritageTheme copyWith({
    Color? heritage,
    Color? heritageDeep,
    Color? heritageSoft,
    Color? terracotta,
    Color? terracottaDeep,
    Color? parchment,
    Color? ink,
    Color? muted,
    Color? line,
  }) => HeritageTheme(
    heritage: heritage ?? this.heritage,
    heritageDeep: heritageDeep ?? this.heritageDeep,
    heritageSoft: heritageSoft ?? this.heritageSoft,
    terracotta: terracotta ?? this.terracotta,
    terracottaDeep: terracottaDeep ?? this.terracottaDeep,
    parchment: parchment ?? this.parchment,
    ink: ink ?? this.ink,
    muted: muted ?? this.muted,
    line: line ?? this.line,
  );

  @override
  HeritageTheme lerp(covariant HeritageTheme? other, double t) {
    if (other == null) return this;
    return HeritageTheme(
      heritage: Color.lerp(heritage, other.heritage, t)!,
      heritageDeep: Color.lerp(heritageDeep, other.heritageDeep, t)!,
      heritageSoft: Color.lerp(heritageSoft, other.heritageSoft, t)!,
      terracotta: Color.lerp(terracotta, other.terracotta, t)!,
      terracottaDeep: Color.lerp(terracottaDeep, other.terracottaDeep, t)!,
      parchment: Color.lerp(parchment, other.parchment, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      line: Color.lerp(line, other.line, t)!,
    );
  }
}

extension HeritageContext on BuildContext {
  HeritageTheme get heritage => Theme.of(this).extension<HeritageTheme>()!;
  TextStyle get serif => TextStyle(
    fontFamily: Localizations.localeOf(this).languageCode == 'bn'
        ? 'NotoSerifBengali'
        : 'NotoSerif',
  );
  TextStyle get mono => const TextStyle(fontFamily: 'JetBrainsMono');
  TextStyle get bangla => const TextStyle(fontFamily: 'NotoSerifBengali');
}

ThemeData buildHeritageTheme({bool bangla = false}) {
  const tokens = HeritageTheme.light;
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    fontFamily: bangla ? 'NotoSerifBengali' : 'PlusJakartaSans',
    scaffoldBackgroundColor: tokens.parchment,
    colorScheme: ColorScheme.fromSeed(
      seedColor: tokens.heritage,
      primary: tokens.heritage,
      secondary: tokens.terracotta,
      surface: Colors.white,
      onSurface: tokens.ink,
    ),
    visualDensity: VisualDensity.standard,
  );
  return base.copyWith(
    extensions: const <ThemeExtension<dynamic>>[tokens],
    textTheme: base.textTheme.apply(
      bodyColor: tokens.ink,
      displayColor: tokens.ink,
      fontFamily: bangla ? 'NotoSerifBengali' : 'PlusJakartaSans',
      fontFamilyFallback: const <String>['NotoSerifBengali'],
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFFF0F2F5),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: tokens.terracotta, width: 2),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: const Color(0xFF17201C),
      contentTextStyle: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w600,
        fontSize: 12,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    focusColor: tokens.terracotta.withValues(alpha: .18),
  );
}
