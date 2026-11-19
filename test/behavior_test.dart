import 'localized_test_support.dart';
import 'package:digital_heritage_app/app.dart';
import 'package:digital_heritage_app/data/heritage_repository.dart';
import 'package:digital_heritage_app/data/models.dart';
import 'package:digital_heritage_app/data/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late HeritageCatalog catalog;

  setUpAll(() async {
    catalog = await FixtureHeritageRepository().loadCatalog();
  });

  Future<void> pumpRoute(WidgetTester tester, String route) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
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
    await tester.pump(const Duration(milliseconds: 800));
  }

  tearDown(() {
    appRouter.go('/');
  });

  testWidgets('Explore supports empty search and pilot location selection', (
    tester,
  ) async {
    await pumpRoute(tester, '/');
    await tester.enterText(find.byType(TextField).first, 'satkara');
    await tester.pump();
    expect(find.text('No heritage records found'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, '');
    await tester.tap(find.byTooltip('Choose pilot location'));
    await tester.pumpAndSettle();
    final kulauraFilter = find.text('Kulaura');
    await tester.ensureVisible(kulauraFilter);
    await tester.pumpAndSettle();
    await tester.tap(kulauraFilter);
    await tester.pumpAndSettle();
    expect(find.text('Sylhet Division · Kulaura'), findsOneWidget);
  });

  testWidgets('Places filters Kulaura and toggles a session bookmark', (
    tester,
  ) async {
    await pumpRoute(tester, '/places');
    final areaScroller = find.byWidgetPredicate(
      (widget) =>
          widget is ListView && widget.scrollDirection == Axis.horizontal,
    );
    await tester.drag(areaScroller, const Offset(-900, 0));
    await tester.pumpAndSettle();
    final kulauraFilter = find.text('Kulaura');
    await tester.tap(kulauraFilter);
    await tester.pump();
    expect(find.text('Prithimpasha Zamindar Bari'), findsOneWidget);
    expect(find.text('Shah Jalal Dargah Complex'), findsNothing);

    final bookmarkAction = find.byTooltip('Bookmark place');
    await tester.ensureVisible(bookmarkAction);
    await tester.pumpAndSettle();
    await tester.tap(bookmarkAction);
    await tester.pump();
    expect(find.byTooltip('Remove bookmark'), findsOneWidget);
  });

  testWidgets('Legacy route redirects and coordinates copy from record data', (
    tester,
  ) async {
    String? copiedCoordinates;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'Clipboard.setData') {
            copiedCoordinates =
                (call.arguments as Map<Object?, Object?>)['text'] as String?;
          }
          return null;
        });
    await pumpRoute(tester, '/places/jaintiapur-megalithic-tombs');
    expect(find.text('Heritage Place Detail'), findsOneWidget);
    final coordinates = find.text('24.440881° N, 91.995096° E');
    await tester.ensureVisible(coordinates);
    await tester.pumpAndSettle();
    await tester.tap(coordinates);
    await tester.pump();
    expect(copiedCoordinates, '24.440881, 91.995096');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  testWidgets('Add renders a contained Tradition Bearer switch', (
    tester,
  ) async {
    await pumpRoute(tester, '/add');
    final switchFinder = find.byType(Switch);
    final traditionSwitch = tester.widget<Switch>(switchFinder);
    expect(traditionSwitch.value, isTrue);
    await tester.ensureVisible(switchFinder);
    await tester.pumpAndSettle();
    await tester.tap(switchFinder);
    await tester.pump();
    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
    expect(tester.takeException(), isNull);
  });
}
