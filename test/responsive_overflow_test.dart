import 'localized_test_support.dart';
import 'dart:io';

import 'package:digital_heritage_app/app.dart';
import 'package:digital_heritage_app/data/heritage_repository.dart';
import 'package:digital_heritage_app/data/models.dart';
import 'package:digital_heritage_app/data/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late HeritageCatalog catalog;

  setUpAll(() async {
    for (final entry in <String, String>{
      'PlusJakartaSans': 'assets/fonts/PlusJakartaSans.ttf',
      'NotoSerif': 'assets/fonts/NotoSerif.ttf',
      'NotoSerifBengali': 'assets/fonts/NotoSerifBengali.ttf',
      'JetBrainsMono': 'assets/fonts/JetBrainsMono.ttf',
    }.entries) {
      final loader = FontLoader(entry.key)
        ..addFont(rootBundle.load(entry.value));
      await loader.load();
    }
    final flutterCache = File(
      Platform.resolvedExecutable,
    ).parent.parent.parent.parent;
    final materialIconBytes = await File(
      '${flutterCache.path}${Platform.pathSeparator}artifacts${Platform.pathSeparator}material_fonts${Platform.pathSeparator}MaterialIcons-Regular.otf',
    ).readAsBytes();
    final materialIcons = FontLoader(
      'MaterialIcons',
    )..addFont(Future<ByteData>.value(ByteData.sublistView(materialIconBytes)));
    await materialIcons.load();
    catalog = await FixtureHeritageRepository().loadCatalog();
  });

  const routes = <String>[
    '/',
    '/places',
    '/places/prithimpasha-zamindar-bari',
    '/add',
    '/image-credits',
  ];

  for (final scale in <double>[1, 1.3, 2]) {
    for (final route in routes) {
      testWidgets('320px $route at ${scale}x has no render overflow', (
        tester,
      ) async {
        SharedPreferencesAsyncPlatform.instance =
            InMemorySharedPreferencesAsync.empty();
        tester.view.physicalSize = const Size(320, 780);
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        appRouter.go(route);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              englishLocaleOverride,
              catalogProvider.overrideWith((ref) => catalog),
            ],
            child: const DigitalHeritageApp(),
          ),
        );
        await tester.pump();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        );
        await tester.pump(const Duration(milliseconds: 900));
        _expectNoRenderException(tester);

        final verticalScrollable = find.byWidgetPredicate(
          (widget) =>
              widget is Scrollable &&
              widget.axisDirection == AxisDirection.down,
        );
        if (verticalScrollable.evaluate().isNotEmpty) {
          final state = tester.state<ScrollableState>(verticalScrollable.first);
          for (final fraction in <double>[.5, 1]) {
            state.position.jumpTo(state.position.maxScrollExtent * fraction);
            await tester.pumpAndSettle();
            _expectNoRenderException(tester);
          }
        }
      });
    }
  }
}

void _expectNoRenderException(WidgetTester tester) {
  final exception = tester.takeException();
  if (exception case final FlutterError error) {
    // Printed only on failure so the responsible widget and constraints remain
    // visible in CI output.
    debugPrint(error.toStringDeep());
  }
  expect(exception, isNull);
}
