import 'package:digital_heritage_app/app.dart';
import 'package:digital_heritage_app/data/external_links.dart';
import 'package:digital_heritage_app/data/heritage_map.dart';
import 'package:digital_heritage_app/data/heritage_repository.dart';
import 'package:digital_heritage_app/data/models.dart';
import 'package:digital_heritage_app/data/providers.dart';
import 'package:digital_heritage_app/data/public_catalog_repository.dart';
import 'package:digital_heritage_app/features/map/heritage_map_screen.dart';
import 'package:digital_heritage_app/l10n/heritage_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'localized_test_support.dart';
import 'publication_workflow_test.dart' show publicRecord;

class _FixtureTiles extends TileProvider {
  _FixtureTiles({this.fail = false});

  final bool fail;

  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) =>
      AssetImage(
        fail ? 'missing-map-tile.png' : 'assets/images/heritage-logo.png',
      );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late HeritageCatalog catalog;
  const publicId = '73100000-0000-4000-8000-000000000002';
  const pairId = '73100000-0000-4000-8000-000000000004';
  const fixtureId = 'prithimpasha-zamindar-bari';

  setUpAll(() async {
    catalog = await FixtureHeritageRepository().loadCatalog();
  });
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  tearDown(() => appRouter.go('/'));

  test('coordinates reject invalid values and keep the bundled precision', () {
    expect(parseMapCoordinates('24.440881, 91.995096')?.latitude, 24.440881);
    for (final invalid in [
      null,
      '',
      'not a location',
      'NaN, 90',
      '24, Infinity',
      '-90, 91',
      '24, 181',
      '24, 91, 12',
    ]) {
      expect(parseMapCoordinates(invalid), isNull, reason: invalid);
    }
  });

  test(
    'connected map loads all pages and splits a combined record into two pins',
    () async {
      final calls = <Object?>[];
      final rows = [
        publicRecord(id: publicId),
        for (var i = 1; i < 20; i++)
          publicRecord(
            id: '74000000-0000-4000-8000-${i.toString().padLeft(12, '0')}',
          )..['location']['upazilaId'] = '73000000-0000-4000-8000-000000000006',
        publicRecord(id: pairId),
      ];
      final container = ProviderContainer(
        overrides: [
          catalogProvider.overrideWith((ref) => catalog),
          publicCatalogRepositoryProvider.overrideWithValue(
            PublicCatalogRepository((name, params) async {
              expect(name, 'list_public_catalog');
              expect(params['p_category'], 'PLACE');
              expect(params['p_include_examples'], true);
              calls.add(params['p_before_id']);
              return {
                'total': rows.length,
                'items': calls.length == 1
                    ? rows.take(20).toList()
                    : rows.skip(20).toList(),
              };
            }),
          ),
        ],
      );
      addTearDown(container.dispose);
      final result = await container.read(heritageMapPlacesProvider.future);
      expect(calls, [null, rows[19]['id']]);
      expect(result, hasLength(22));
      expect(result.first.recordRoute, '/places/$publicId');
      expect(
        result.first.directions?.queryParameters['destination'],
        '24.440881,91.995096',
      );
      expect(result[1].approximate, isTrue);
      expect(result[1].point, isNotNull);
      expect(result[1].directions, isNull);
      final pair = result.where((pin) => pin.recordId == pairId).toList();
      expect(pair.map((pin) => pin.title), [
        "Ali Amjad's Clock",
        'Keane Bridge',
      ]);
      expect(pair.first.point, isNot(pair.last.point));
      expect(pair.map((pin) => pin.recordRoute).toSet(), {'/places/$pairId'});
    },
  );

  testWidgets(
    'header opens the map, pin focuses a place and record keeps back history',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      appRouter.go('/places');
      final links = <Uri>[];
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            englishLocaleOverride,
            catalogProvider.overrideWith((ref) => catalog),
            heritageMapTileProvider.overrideWithValue(_FixtureTiles.new),
            linkLauncherProvider.overrideWithValue((url) async {
              links.add(url);
              return true;
            }),
          ],
          child: const DigitalHeritageApp(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('archive-open-map')));
      await tester.pumpAndSettle();
      expect(find.byType(FlutterMap), findsOneWidget);
      expect(find.byType(ListTile), findsNWidgets(5));
      await tester.tap(find.byTooltip('Zoom to 3 nearby places'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Zoom to 3 nearby places'), findsNothing);
      await tester.tap(find.byTooltip('Show all places'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ValueKey('map-pin-$fixtureId')));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Zoom in'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Get Directions'));
      await tester.tap(find.text('Get Directions'));
      expect(
        links.single.queryParameters['destination'],
        '24.440881,91.995096',
      );
      await tester.ensureVisible(find.text('Open record'));
      await tester.tap(find.text('Open record'));
      await tester.pumpAndSettle();
      expect(
        appRouter.routeInformationProvider.value.uri.path,
        '/places/$fixtureId',
      );
      appRouter.pop();
      await tester.pumpAndSettle();
      expect(appRouter.routeInformationProvider.value.uri.path, '/map');
      expect(find.text('Open record'), findsOneWidget);
    },
  );

  testWidgets(
    'combined place deep link shows two separate pins and their names',
    (tester) async {
      appRouter.go(heritageMapRoute('ali-amjad-clock-keane-bridge'));
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            englishLocaleOverride,
            catalogProvider.overrideWith((ref) => catalog),
            heritageMapTileProvider.overrideWithValue(_FixtureTiles.new),
          ],
          child: const DigitalHeritageApp(),
        ),
      );
      await tester.pumpAndSettle();
      final clock = find.byKey(
        const ValueKey('map-pin-ali-amjad-clock-keane-bridge-clock'),
      );
      final bridge = find.byKey(
        const ValueKey('map-pin-ali-amjad-clock-keane-bridge-bridge'),
      );
      expect(clock, findsOneWidget);
      expect(bridge, findsOneWidget);
      expect(tester.getCenter(clock), isNot(tester.getCenter(bridge)));
      expect(
        tester
            .widget<Text>(
              find.byKey(
                const ValueKey('map-name-ali-amjad-clock-keane-bridge-clock'),
              ),
            )
            .data,
        "Ali Amjad's Clock",
      );
      expect(
        tester
            .widget<Text>(
              find.byKey(
                const ValueKey('map-name-ali-amjad-clock-keane-bridge-bridge'),
              ),
            )
            .data,
        'Keane Bridge',
      );
      expect(find.byType(PolylineLayer), findsOneWidget);
      await tester.tap(bridge);
      await tester.pumpAndSettle();
      expect(find.text('Keane Bridge'), findsWidgets);
      expect(find.text('B · Keane Bridge'), findsNothing);
    },
  );

  testWidgets(
    'Bangla deep link keeps its selected place when tiles fail on a narrow screen',
    (tester) async {
      tester.view.physicalSize = const Size(320, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      appRouter.go(heritageMapRoute(fixtureId));
      final container = ProviderContainer(
        overrides: [
          catalogProvider.overrideWith((ref) => catalog),
          heritageMapTileProvider.overrideWithValue(
            () => _FixtureTiles(fail: true),
          ),
        ],
      );
      addTearDown(container.dispose);
      container.read(localeProvider.notifier).choose('bn');
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const DigitalHeritageApp(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('ঐতিহ্যের মানচিত্র'), findsOneWidget);
      expect(find.text('রেকর্ড দেখুন'), findsOneWidget);
      expect(
        find.textContaining('মানচিত্রের কিছু অংশ লোড হয়নি'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
