import 'dart:async';
import 'dart:convert';
import 'package:digital_heritage_app/app.dart';
import 'package:digital_heritage_app/data/bookmark_store.dart';
import 'package:digital_heritage_app/data/heritage_repository.dart';
import 'package:digital_heritage_app/data/heritage_search.dart';
import 'package:digital_heritage_app/data/models.dart';
import 'package:digital_heritage_app/data/providers.dart';
import 'package:digital_heritage_app/data/external_links.dart';
import 'package:digital_heritage_app/l10n/heritage_localizations.dart';
import 'package:digital_heritage_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

const discoveryRoutes = [
  '/food',
  '/culture',
  '/food/gopal-mishty-ghor-sylhet',
  '/culture/sylheti-dhamail',
  '/places/shah-jalal-dargah-complex',
  '/places/ali-amjad-clock-keane-bridge',
  '/places/irabati-panthashala',
];

class _TestLocale extends LocaleController {
  _TestLocale(this.code);
  final String code;
  @override
  Locale? build() => Locale(code);
}

class _MemoryBookmarks implements BookmarkStore {
  Set<String> ids = {};
  bool available = true;
  Completer<BookmarkReadResult>? delayed;
  @override
  Future<BookmarkReadResult> load() async => delayed == null
      ? BookmarkReadResult(ids: Set.of(ids), storageAvailable: available)
      : delayed!.future;
  @override
  Future<bool> save(Set<String> values) async {
    if (!available) return false;
    ids = Set.of(values);
    return true;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late HeritageCatalog catalog;
  setUpAll(() async {
    catalog = await FixtureHeritageRepository().loadCatalog();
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
  });
  setUp(
    () => SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty(),
  );
  Future<ProviderContainer> open(
    WidgetTester tester,
    String route, {
    String locale = 'en',
    Size size = const Size(390, 844),
    _MemoryBookmarks? store,
    LinkLauncher? launcher,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    appRouter.go(route);
    final container = ProviderContainer(
      overrides: [
        catalogProvider.overrideWith((ref) => catalog),
        localeProvider.overrideWith(() => _TestLocale(locale)),
        bookmarkStoreProvider.overrideWithValue(store ?? _MemoryBookmarks()),
        if (launcher != null) linkLauncherProvider.overrideWithValue(launcher),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const DigitalHeritageApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 40)),
    );
    await tester.pumpAndSettle();
    return container;
  }

  Future<void> switchLanguage(WidgetTester tester, String code) async {
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('change-language')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('change-language')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key('choose-$code')));
    await tester.pumpAndSettle();
  }

  test('six typed dossiers share canonical IDs and registered assets', () {
    expect(catalog.dossiers, hasLength(6));
    expect(catalog.food, hasLength(1));
    expect(catalog.culture, hasLength(2));
    expect(
      catalog.dossiers.values.whereType<MonumentDetailRecord>(),
      hasLength(4),
    );
    expect(catalog.dossiers['sylheti-dhamail'], isA<CultureDetailRecord>());
    expect(
      catalog.dossiers['gopal-mishty-ghor-sylhet'],
      isA<FoodVaultRecord>(),
    );
    expect(catalog.savableIds, hasLength(7));
    expect(catalog.routeFor('khasi-seng-kut-snem'), isNull);
    expect(catalog.dataStatus, 'NON_AUTHORITATIVE_PROTOTYPE');
    for (final place in catalog.places) {
      expect(catalog.routeFor(place.id), '/places/${place.id}');
      expect(catalog.images, contains(place.imageId));
      final detail = catalog.dossiers[place.id]! as MonumentDetailRecord;
      expect(detail.sources, isNotEmpty);
      for (final source in detail.sources) {
        expect(Uri.parse(source.url).hasScheme, true);
      }
    }
    expect(
      (catalog.dossiers['irabati-panthashala']! as MonumentDetailRecord)
          .coordinateValue,
      isNull,
    );
    expect(() => catalog.dossiers.clear(), throwsUnsupportedError);
  });
  test(
    'Food and Culture search both languages without changing filter values',
    () {
      for (final query in ['gopal', 'গোপাল']) {
        expect(filterFood(catalog.food, query: query), hasLength(1));
      }
      expect(filterFood(catalog.food, area: 'Kulaura'), isEmpty);
      for (final query in ['Dhamail', 'ধামাইল']) {
        expect(
          filterCulture(catalog.culture, query: query).single.id,
          'sylheti-dhamail',
        );
      }
      expect(
        filterCulture(
          catalog.culture,
          classification: 'Community Traditions',
          area: 'Moulvibazar',
        ).single.id,
        'khasi-seng-kut-snem',
      );
      expect(
        filterCulture(catalog.culture, classification: 'Traditional Craft'),
        isEmpty,
      );
      expect(filterFood(catalog.food, query: 'satkara'), isEmpty);
    },
  );
  ProviderContainer bookmarkContainer(BookmarkStore store) {
    final container = ProviderContainer(
      overrides: [
        catalogProvider.overrideWith((ref) => catalog),
        bookmarkStoreProvider.overrideWithValue(store),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test(
    'shared bookmarks persist across containers and ignore unknown IDs',
    () async {
      final store = _MemoryBookmarks();
      final first = bookmarkContainer(store);
      first.read(bookmarksProvider);
      await first.read(bookmarksProvider.notifier).ready;
      expect(
        await first
            .read(bookmarksProvider.notifier)
            .toggle('gopal-mishty-ghor-sylhet'),
        true,
      );
      expect(
        await first.read(bookmarksProvider.notifier).toggle('sylheti-dhamail'),
        true,
      );
      expect(
        await first.read(bookmarksProvider.notifier).toggle('not-a-record'),
        false,
      );
      final next = bookmarkContainer(store);
      next.read(bookmarksProvider);
      await next.read(bookmarksProvider.notifier).ready;
      expect(next.read(bookmarksProvider), {
        'gopal-mishty-ghor-sylhet',
        'sylheti-dhamail',
      });
    },
  );
  test(
    'late bookmark restore merges early toggles without losing them',
    () async {
      final store = _MemoryBookmarks()
        ..delayed = Completer<BookmarkReadResult>();
      final container = bookmarkContainer(store);
      container.read(bookmarksProvider);
      await container.read(catalogProvider.future);
      final controller = container.read(bookmarksProvider.notifier);
      final first = controller.toggle('sylheti-dhamail');
      final second = controller.toggle('sylheti-dhamail');
      final third = controller.toggle('gopal-mishty-ghor-sylhet');
      store.delayed!.complete(
        const BookmarkReadResult(ids: {'prithimpasha-zamindar-bari'}),
      );
      await Future.wait([first, second, third]);
      expect(container.read(bookmarksProvider), {
        'prithimpasha-zamindar-bari',
        'gopal-mishty-ghor-sylhet',
      });
      expect(store.ids, container.read(bookmarksProvider));
    },
  );
  test(
    'corrupt bookmarks remain untouched on read, explicit toggle repairs format',
    () async {
      final preferences = SharedPreferencesAsync();
      await preferences.setString(
        PreferencesBookmarkStore.storageKey,
        '{broken',
      );
      final store = PreferencesBookmarkStore();
      expect((await store.load()).invalid, true);
      expect(
        await preferences.getString(PreferencesBookmarkStore.storageKey),
        '{broken',
      );
      final container = bookmarkContainer(store);
      container.read(bookmarksProvider);
      await container.read(bookmarksProvider.notifier).ready;
      await container
          .read(bookmarksProvider.notifier)
          .toggle('sylheti-dhamail');
      final json = jsonDecode(
        (await preferences.getString(PreferencesBookmarkStore.storageKey))!,
      );
      expect(json, {
        'version': 1,
        'ids': ['sylheti-dhamail'],
      });
    },
  );
  test(
    'unavailable storage keeps bookmarks in memory and reports failure',
    () async {
      final store = _MemoryBookmarks()..available = false;
      final container = bookmarkContainer(store);
      container.read(bookmarksProvider);
      await container.read(bookmarksProvider.notifier).ready;
      expect(
        await container
            .read(bookmarksProvider.notifier)
            .toggle('sylheti-dhamail'),
        false,
      );
      expect(container.read(bookmarksProvider), contains('sylheti-dhamail'));
    },
  );
  testWidgets('Explore Food and Culture pillars navigate to the real vaults', (
    tester,
  ) async {
    await open(tester, '/');
    await tester.tap(find.text('Food'));
    await tester.pumpAndSettle();
    expect(appRouter.routeInformationProvider.value.uri.path, '/food');
    expect(find.text('Food Heritage Vault'), findsOneWidget);
    appRouter.go('/');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Culture'));
    await tester.pumpAndSettle();
    expect(appRouter.routeInformationProvider.value.uri.path, '/culture');
    expect(find.text('Culture Vault'), findsOneWidget);
  });
  testWidgets(
    'food filters and literal query survive footer language changes',
    (tester) async {
      await open(tester, '/food');
      await tester.enterText(find.byKey(const Key('vault-search')), 'গোপাল');
      await tester.pumpAndSettle();
      await switchLanguage(tester, 'bn');
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('vault-search')))
            .controller!
            .text,
        'গোপাল',
      );
      expect(find.text('গোপাল মিষ্টি ঘর'), findsOneWidget);
      final kulaura = find.byKey(const Key('filter-Kulaura'));
      await tester.ensureVisible(kulaura);
      await tester.pumpAndSettle();
      await tester.tap(kulaura);
      await tester.pumpAndSettle();
      expect(
        find.text(
          translated(
            'No food candidates found',
            lookupAppLocalizations(const Locale('bn')),
          ),
        ),
        findsOneWidget,
      );
      await switchLanguage(tester, 'en');
      expect(find.text('No food candidates found'), findsOneWidget);
      await tester.ensureVisible(find.text('Show all candidates'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show all candidates'));
      await tester.pumpAndSettle();
      expect(find.text('Gopal Mishty Ghor'), findsOneWidget);
    },
  );
  testWidgets(
    'Culture classification/area, bookmark and deferred festival work',
    (tester) async {
      final container = await open(tester, '/culture');
      final community = find.byKey(const Key('filter-Community Traditions'));
      await tester.ensureVisible(community);
      await tester.pumpAndSettle();
      await tester.tap(community);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('filter-Moulvibazar')));
      await tester.pumpAndSettle();
      expect(find.text('Sylheti Dhamail Folk Dance'), findsNothing);
      final save = find.byKey(const Key('save-khasi-seng-kut-snem'));
      await tester.ensureVisible(save);
      await tester.pumpAndSettle();
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(
        container.read(bookmarksProvider),
        contains('khasi-seng-kut-snem'),
      );
      await tester.ensureVisible(find.text('Review Candidate'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Review Candidate'));
      await tester.pump();
      expect(appRouter.routeInformationProvider.value.uri.path, '/culture');
      expect(
        find.textContaining('will be available in a later build step.'),
        findsOneWidget,
      );
    },
  );
  testWidgets(
    'Gopal dossier keeps candidate boundaries and deferred directions',
    (tester) async {
      await open(tester, '/food/gopal-mishty-ghor-sylhet');
      expect(
        find.text('Non-authoritative prototype candidate'),
        findsOneWidget,
      );
      expect(find.text('Under Review'), findsWidgets);
      expect(find.text('What is currently known'), findsOneWidget);
      await tester.tap(find.text('Directions'));
      await tester.pump();
      expect(
        find.text('Directions remain deferred until the map phase.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Report Evidence'));
      await tester.pumpAndSettle();
      expect(appRouter.routeInformationProvider.value.uri.query, 'mode=report');
    },
  );
  testWidgets(
    'related place links use the correct dossier and copying uses its coordinates',
    (tester) async {
      String? copied;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
            if (call.method == 'Clipboard.setData') {
              copied = (call.arguments as Map)['text'] as String?;
            }
            return null;
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null),
      );
      await open(tester, '/places/shah-jalal-dargah-complex');
      await tester.ensureVisible(find.text('Copy'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Copy'));
      await tester.pump();
      expect(copied, '24.902592, 91.866589');
      final related = find.text("Ali Amjad's Clock & Keane Bridge");
      await tester.ensureVisible(related);
      await tester.pumpAndSettle();
      await tester.tap(related);
      await tester.pumpAndSettle();
      expect(
        appRouter.routeInformationProvider.value.uri.path,
        '/places/ali-amjad-clock-keane-bridge',
      );
    },
  );
  testWidgets('Irabati never offers invented or copyable coordinates', (
    tester,
  ) async {
    await open(tester, '/places/irabati-panthashala');
    expect(find.text('Copy'), findsNothing);
    expect(find.text('Irabati Panthashala'), findsWidgets);
  });
  testWidgets('unknown and wrong-kind dossier IDs show a safe fallback', (
    tester,
  ) async {
    for (final route in [
      '/food/missing',
      '/places/sylheti-dhamail',
      '/culture/gopal-mishty-ghor-sylhet',
    ]) {
      appRouter.go(route);
      if (route == '/food/missing') {
        await open(tester, route);
      } else {
        await tester.pumpAndSettle();
      }
      expect(
        find.text('The requested screen does not exist in this prototype.'),
        findsOneWidget,
      );
    }
  });
  for (final route in ['/food', '/culture']) {
    testWidgets('$route keyboard keeps enlarged bilingual search visible', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await open(tester, route, locale: 'bn', size: const Size(320, 844));
      tester.view.viewInsets = const FakeViewPadding(bottom: 320);
      addTearDown(tester.view.resetViewInsets);
      final search = find.byKey(const Key('vault-search'));
      await tester.enterText(search, route == '/food' ? 'গোপাল' : 'ধামাইল');
      await tester.pumpAndSettle();
      await tester.ensureVisible(search);
      await tester.pumpAndSettle();
      expect(tester.getRect(search).bottom, lessThanOrEqualTo(524));
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets('failed bookmark storage shows localized session-only feedback', (
    tester,
  ) async {
    final container = await open(
      tester,
      '/food',
      locale: 'bn',
      store: _MemoryBookmarks()..available = false,
    );
    final save = find.byKey(const Key('save-gopal-mishty-ghor-sylhet'));
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(
      container.read(bookmarksProvider),
      contains('gopal-mishty-ghor-sylhet'),
    );
    expect(
      find.text(
        translated(
          'Device storage is unavailable. Your bookmarks are kept for this session only.',
          lookupAppLocalizations(const Locale('bn')),
        ),
      ),
      findsOneWidget,
    );
  });
  testWidgets(
    'candidate source opens the supplied listing and handles launcher failure',
    (tester) async {
      Uri? destination;
      await open(
        tester,
        '/food/gopal-mishty-ghor-sylhet',
        launcher: (uri) async {
          destination = uri;
          return false;
        },
      );
      final link = find.text(catalog.food.single.source.label);
      await tester.ensureVisible(link);
      await tester.pumpAndSettle();
      await tester.tap(link);
      await tester.pumpAndSettle();
      expect(destination?.toString(), catalog.food.single.source.url);
      expect(find.text('The link could not be opened.'), findsOneWidget);
    },
  );

  for (final route in discoveryRoutes) {
    for (final locale in ['en', 'bn']) {
      for (final scale in [1.0, 1.3, 2.0]) {
        testWidgets('$locale $route 320px at $scale text is contained', (
          tester,
        ) async {
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          await open(tester, route, locale: locale, size: const Size(320, 844));
          expect(tester.takeException(), isNull);
          await tester.ensureVisible(find.byKey(const Key('change-language')));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        });
      }
    }
    for (final width in [390.0, 540.0, 820.0, 1280.0]) {
      testWidgets('bn $route at $width responsive', (tester) async {
        await open(
          tester,
          route,
          locale: 'bn',
          size: Size(width, width == 820 ? 1180 : 900),
        );
        expect(tester.takeException(), isNull);
      });
    }
  }
}
