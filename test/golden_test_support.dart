import 'package:digital_heritage_app/data/models.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Use the bundled fonts in every visual suite, including Material controls.
Future<void> loadGoldenFonts() async {
  for (final font in [
    'PlusJakartaSans',
    'NotoSerif',
    'NotoSerifBengali',
    'JetBrainsMono',
  ]) {
    await (FontLoader(
      font,
    )..addFont(rootBundle.load('assets/fonts/$font.ttf'))).load();
  }
  await (FontLoader(
    'MaterialIcons',
  )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
}

/// Await real data/image work rather than guessing an elapsed startup delay.
/// Call again after scrolling, since a lazy list may have built new images.
Future<void> settleGoldenScreen(
  WidgetTester tester,
  HeritageCatalog catalog, {
  Future<void> Function()? ready,
}) async {
  // Start providers in the test zone, then let their subscriptions/frame work
  // finish before joining their futures from outside FakeAsync.
  final dataReady = ready?.call();
  await tester.pumpAndSettle();
  if (dataReady != null) await tester.runAsync(() => dataReady);
  await tester.pump();
  final context = tester.element(find.byType(Scaffold).first);
  await tester.runAsync(() async {
    for (final path in [
      'assets/images/heritage-logo.png',
      ...catalog.images.values.map((image) => image.assetPath),
    ]) {
      await precacheImage(
        AssetImage(path),
        context,
        onError: (error, stack) =>
            Error.throwWithStackTrace(error, stack ?? StackTrace.current),
      );
    }
  });
  await tester.pumpAndSettle();
  expectGoldenScreenReady();
}

/// Loading frames must never be accepted as page regression references.
/// The intentional splash golden uses its own pending-initialization assertion.
void expectGoldenScreenReady() {
  expect(
    find.byKey(const Key('startup-logo')),
    findsNothing,
    reason: 'Finish application startup before taking a page snapshot.',
  );
  expect(
    find.byType(CircularProgressIndicator),
    findsNothing,
    reason: 'Finish page data loading before taking a page snapshot.',
  );
}
