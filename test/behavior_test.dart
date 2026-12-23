import 'localized_test_support.dart';
import 'package:digital_heritage_app/app.dart';
import 'package:digital_heritage_app/data/heritage_repository.dart';
import 'package:digital_heritage_app/data/models.dart';
import 'package:digital_heritage_app/data/providers.dart';
import 'package:digital_heritage_app/features/shared/app_chrome.dart';
import 'package:digital_heritage_app/features/places/places_screen.dart';
import 'package:flutter/material.dart';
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

  Future<void> pumpRoute(
    WidgetTester tester,
    String route, {
    double width = 390,
  }) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    tester.view.physicalSize = Size(width, 844);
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

  testWidgets('Header logos return to Explore', (tester) async {
    await pumpRoute(tester, '/places');
    for (final route in [
      '/places',
      '/food',
      '/culture',
      '/places/prithimpasha-zamindar-bari',
      '/profile',
      '/registry',
      '/add',
    ]) {
      appRouter.go(route);
      await tester.pumpAndSettle();
      final logo = find.byType(HeaderHomeLogo);
      expect(logo, findsOneWidget, reason: route);
      await tester.tap(logo);
      await tester.pumpAndSettle();
      expect(appRouter.routeInformationProvider.value.uri.path, '/');
    }
  });

  testWidgets(
    'desktop Places shows four loaded photos and aligned record actions',
    (tester) async {
      await pumpRoute(tester, '/places', width: 1280);
      final imageContext = tester.element(find.byType(PlacesScreen));
      await tester.runAsync(
        () => Future.wait(
          catalog.places.map(
            (record) => precacheImage(
              AssetImage(catalog.images[record.imageId]!.assetPath),
              imageContext,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final titles = [
        'Prithimpasha Zamindar Bari',
        'Shah Jalal Dargah Complex',
        "Ali Amjad's Clock & Keane Bridge",
        'Irabati Panthashala',
      ];
      final positions = titles
          .map((title) => tester.getTopLeft(find.text(title)))
          .toList();
      for (var i = 1; i < positions.length; i++) {
        expect(positions[i].dx, greaterThan(positions[i - 1].dx));
        expect((positions[i].dy - positions[0].dy).abs(), lessThan(5));
      }
      final actions = find.text('Explore Record');
      expect(actions, findsNWidgets(4));
      final baseline = tester.getTopLeft(actions.first).dy;
      for (var i = 1; i < 4; i++) {
        expect(
          (tester.getTopLeft(actions.at(i)).dy - baseline).abs(),
          lessThan(1),
        );
      }
      expect(
        tester
            .widgetList<RawImage>(
              find.descendant(
                of: find.byType(HeritageAssetImage),
                matching: find.byType(RawImage),
              ),
            )
            .where((image) => image.image != null)
            .length,
        equals(4),
      );
    },
  );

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

  for (final width in [390.0, 1280.0]) {
    testWidgets('Explore and Places offer the header map at $width', (
      tester,
    ) async {
      await pumpRoute(tester, '/', width: width);
      await tester.pumpAndSettle();
      expect(find.byTooltip('Heritage Map'), findsOneWidget);
      expect(find.text('Territorial Topography'), findsNothing);
      expect(find.text('Demo distances'), findsNothing);
      for (final label in ['Explore', 'Places', 'Add', 'Registry']) {
        expect(find.text(label), findsWidgets);
      }

      appRouter.go('/places');
      await tester.pumpAndSettle();
      expect(find.byTooltip('Heritage Map'), findsOneWidget);
      expect(find.text('Switch to Map View (Coming Later)'), findsNothing);
      expect(find.text('Prithimpasha Zamindar Bari'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Legacy route redirects to a dossier with its written location', (
    tester,
  ) async {
    await pumpRoute(tester, '/places/jaintiapur-megalithic-tombs');
    expect(find.text('Heritage Place Detail'), findsOneWidget);
    expect(
      find.text('Prithimpasha, Kulaura, Moulvibazar, Bangladesh'),
      findsOneWidget,
    );
    expect(find.text('24.440881° N, 91.995096° E'), findsNothing);
    expect(find.text('Get Directions'), findsNothing);
    expect(find.text('Report Update'), findsOneWidget);
  });

  testWidgets('Add renders a contained attribution switch', (tester) async {
    await pumpRoute(tester, '/add');
    expect(find.text('Re-detect'), findsNothing);
    expect(find.textContaining('Location', findRichText: true), findsWidgets);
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
