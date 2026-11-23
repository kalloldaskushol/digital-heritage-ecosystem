import 'dart:convert';
import 'package:digital_heritage_app/app.dart';
import 'package:digital_heritage_app/data/admin_media.dart';
import 'package:digital_heritage_app/data/administration.dart';
import 'package:digital_heritage_app/data/admin_records.dart';
import 'package:digital_heritage_app/data/bookmark_store.dart';
import 'package:digital_heritage_app/data/draft_store.dart';
import 'package:digital_heritage_app/data/heritage_repository.dart';
import 'package:digital_heritage_app/data/models.dart';
import 'package:digital_heritage_app/data/providers.dart';
import 'package:digital_heritage_app/l10n/heritage_localizations.dart';
import 'package:digital_heritage_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Locale extends LocaleController {
  _Locale(this.code);
  final String code;
  @override
  Locale? build() => Locale(code);
}

class _RetryMedia implements AdminMediaRepository {
  _RetryMedia(this.catalog);
  final AdminMediaCatalog catalog;
  int calls = 0;
  @override
  Future<AdminMediaCatalog> load(Map<String, HeritageImage> images) async {
    if (calls++ == 0) throw const FormatException('Synthetic media error');
    return catalog;
  }
}

class _GuardDraft implements ContributionDraftStore {
  int accesses = 0;
  @override
  Future<DraftReadResult> load() async {
    accesses++;
    return const DraftReadResult();
  }

  @override
  Future<bool> save(
    ContributionDraft draft, {
    bool replaceInvalid = false,
  }) async {
    accesses++;
    return false;
  }

  @override
  Future<bool> clear() async {
    accesses++;
    return false;
  }
}

class _GuardBookmarks implements BookmarkStore {
  int accesses = 0;
  @override
  Future<BookmarkReadResult> load() async {
    accesses++;
    return const BookmarkReadResult();
  }

  @override
  Future<bool> save(Set<String> ids) async {
    accesses++;
    return false;
  }
}

const library = '/admin/media-library';
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late HeritageCatalog heritage;
  late AdminMediaCatalog media;
  late AdministrationCatalog administration;
  late Map<String, dynamic> raw;
  setUpAll(() async {
    heritage = await FixtureHeritageRepository().loadCatalog();
    media = await FixtureAdminMediaRepository().load(heritage.images);
    administration = AdministrationCatalog(
      await FixtureAdminExamplesRepository().load(),
      await FixtureAdminRecordsRepository().load(),
      heritage,
    );
    raw =
        jsonDecode(
              await rootBundle.loadString(
                'assets/data/admin_media_library.json',
              ),
            )
            as Map<String, dynamic>;
    for (final name in [
      'PlusJakartaSans',
      'NotoSerif',
      'NotoSerifBengali',
      'JetBrainsMono',
    ]) {
      await (FontLoader(
        name,
      )..addFont(rootBundle.load('assets/fonts/$name.ttf'))).load();
    }
  });
  Future<ProviderContainer> open(
    WidgetTester tester,
    String route, {
    String language = 'en',
    Size size = const Size(390, 844),
    double scale = 1,
    bool opening = false,
    AdminMediaRepository? repository,
    _GuardDraft? drafts,
    _GuardBookmarks? bookmarks,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    appRouter.go(route);
    final container = ProviderContainer(
      overrides: [
        catalogProvider.overrideWith((ref) => heritage),
        administrationProvider.overrideWith((ref) => administration),
        adminRecordsProvider.overrideWith((ref) => administration.records),
        if (repository == null)
          adminMediaProvider.overrideWith((ref) => media)
        else
          adminMediaRepositoryProvider.overrideWithValue(repository),
        if (!opening) localeProvider.overrideWith(() => _Locale(language)),
        draftStoreProvider.overrideWithValue(drafts ?? _GuardDraft()),
        bookmarkStoreProvider.overrideWithValue(bookmarks ?? _GuardBookmarks()),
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
    return container;
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    FocusManager.instance.primaryFocus?.unfocus();
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.byKey(const Key('media-search')));
    await tester.enterText(find.byKey(const Key('media-search')), text);
    await tester.pumpAndSettle();
  }

  test(
    'nine media records project registered images without inventing rights',
    () {
      expect(media.records, hasLength(9));
      expect(
        media.records.map((r) => r.key).toSet(),
        heritage.images.keys.toSet(),
      );
      for (final r in media.records) {
        expect(identical(r.image, heritage.images[r.key]), isTrue);
        expect(r.image.assetPath, startsWith('assets/images/'));
        expect(r.usages, isNotEmpty);
        expect(r.usages.map((u) => u.href).toSet(), hasLength(r.usages.length));
      }
      expect(
        media.records.where(
          (r) => r.image.rightsStatus == RightsStatus.prototypeOnly,
        ),
        hasLength(6),
      );
      expect(
        media.records.where(
          (r) => r.image.rightsStatus == RightsStatus.cleared,
        ),
        hasLength(3),
      );
      expect(media.find('gopalMishtyGhor')!.format, 'PNG');
      expect(media.find('shahJalalDargah')!.format, 'JPEG');
      expect(media.find('unknown'), isNull);
      expect(() => media.records.clear(), throwsUnsupportedError);
      expect(() => media.records.first.usages.clear(), throwsUnsupportedError);
    },
  );
  test(
    'search matches English Bangla and alt text regardless display language',
    () {
      expect(media.filter('', RecordPillar.places), hasLength(6));
      expect(media.filter('', RecordPillar.food), hasLength(1));
      expect(media.filter('', RecordPillar.culture), hasLength(2));
      for (final search in [' GOPAL ', 'গোপাল']) {
        expect(media.filter(search, null).single.key, 'gopalMishtyGhor');
      }
      expect(
        media.filter('standing stones', RecordPillar.places).single.key,
        'jaintapurMegaliths',
      );
      expect(media.filter('gopal', RecordPillar.culture), isEmpty);
    },
  );
  test(
    'evidence related and conditional uses remain distinct from dossier links',
    () {
      final evidence = media.find('jaintapurMegaliths')!;
      expect(evidence.evidenceOnly, isTrue);
      expect(evidence.recordHref, isNull);
      expect(evidence.usages.single.href, '/add');
      expect(
        evidence.usages.single.context,
        'Sample evidence, not a published heritage record',
      );
      expect(media.find('jaintapurRajbari')!.recordHref, isNull);
      expect(media.find('sengKutSnem')!.recordHref, isNull);
      final estate = media.find('prithimpashaZamindarBari')!;
      expect(estate.recordHref, '/places/prithimpasha-zamindar-bari');
      expect(
        estate.usages.firstWhere((u) => u.href == '/registry').context,
        contains('only when'),
      );
      expect(
        estate.usages
            .firstWhere((u) => u.href == '/places/ali-amjad-clock-keane-bridge')
            .context,
        'Related heritage photograph',
      );
    },
  );
  for (final defect in [
    'missing',
    'duplicate',
    'unregistered',
    'remote',
    'empty-usages',
    'duplicate-usage',
    'remote-record',
    'wrong-format',
  ]) {
    test('rejects invalid media projection: $defect', () {
      final copy = jsonDecode(jsonEncode(raw)) as Map<String, dynamic>;
      final records = copy['records'] as List;
      final first = records.first as Map<String, dynamic>;
      switch (defect) {
        case 'missing':
          records.removeLast();
        case 'duplicate':
          records.add(records.first);
        case 'unregistered':
          first['imageId'] = 'unknown';
        case 'remote':
          (first['usages'] as List).first['href'] = 'https://example.com';
        case 'empty-usages':
          first['usages'] = [];
        case 'duplicate-usage':
          (first['usages'] as List).add(first['usages'][0]);
        case 'remote-record':
          first['recordHref'] = '//example.com';
        case 'wrong-format':
          first['format'] = 'GIF';
      }
      expect(
        () => AdminMediaCatalog.fromJson(copy, heritage.images),
        throwsFormatException,
      );
    });
  }
  testWidgets(
    'gallery contains nine large contain photos and no editing controls',
    (tester) async {
      await open(tester, library);
      expect(find.byKey(const Key('media-search')), findsOneWidget);
      expect(find.text('9 OF 9 PHOTOGRAPHS'), findsOneWidget);
      expect(find.text('Field Evidence'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
      for (final record in media.records) {
        final finder = find.byKey(Key('media-image-${record.key}'));
        final image = tester.widget<Image>(finder);
        expect(image.fit, BoxFit.contain);
        expect(image.semanticLabel, record.image.alt);
        expect((image.image as AssetImage).assetName, record.image.assetPath);
        // 250px photograph frame includes 8px padding on each side.
        expect(tester.getSize(finder).height, 234);
        final context = tester.element(finder);
        await tester.runAsync(
          () => precacheImage(
            image.image,
            context,
            onError: (e, s) => Error.throwWithStackTrace(e, s!),
          ),
        );
      }
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('search pillar filter empty and clear compose locally', (
    tester,
  ) async {
    await open(tester, library);
    await type(tester, ' GOPAL ');
    expect(find.text('1 OF 9 PHOTOGRAPHS'), findsOneWidget);
    await tap(tester, find.byKey(const Key('media-filter-Culture')));
    expect(find.text('No photographs found'), findsOneWidget);
    await tap(tester, find.byKey(const Key('media-clear')));
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('media-search')))
          .controller!
          .text,
      '',
    );
    expect(find.text('9 OF 9 PHOTOGRAPHS'), findsOneWidget);
    for (final (pillar, count) in [
      ('Places', 6),
      ('Food', 1),
      ('Culture', 2),
    ]) {
      await tap(tester, find.byKey(Key('media-filter-$pillar')));
      expect(find.text('$count OF 9 PHOTOGRAPHS'), findsOneWidget);
    }
  });
  testWidgets('switching language retains literal search filters and query', (
    tester,
  ) async {
    await open(tester, '$library?review=4c');
    await type(tester, 'গোপাল');
    await tap(tester, find.byKey(const Key('media-filter-Food')));
    await tap(tester, find.byKey(const Key('change-language')));
    await tester.tap(find.byKey(const Key('choose-bn')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('media-search')))
          .controller!
          .text,
      'গোপাল',
    );
    expect(find.byKey(const Key('media-card-gopalMishtyGhor')), findsOneWidget);
    expect(find.byKey(const Key('media-card-sylhetiDhamail')), findsNothing);
    expect(find.text('1 OF 9 PHOTOGRAPHS'), findsNothing);
    expect(appRouter.routeInformationProvider.value.uri.query, 'review=4c');
  });
  testWidgets('opening selector preserves a direct detail and query', (
    tester,
  ) async {
    const route = '$library/prithimpashaZamindarBari?review=4c';
    await open(tester, route, opening: true);
    expect(find.byKey(const Key('choose-bn')), findsOneWidget);
    await tester.tap(find.byKey(const Key('choose-bn')));
    await tester.pumpAndSettle();
    expect(appRouter.routeInformationProvider.value.uri.toString(), route);
    expect(
      find.byKey(const Key('media-image-prithimpashaZamindarBari')),
      findsOneWidget,
    );
  });
  for (final language in ['en', 'bn']) {
    for (final key in [
      'jaintapurRajbari',
      'prithimpashaZamindarBari',
      'shahJalalDargah',
      'keaneBridgeClock',
      'irabatiPanthashala',
      'jaintapurMegaliths',
      'gopalMishtyGhor',
      'sylhetiDhamail',
      'sengKutSnem',
    ]) {
      testWidgets(
        'detail $key $language retains full photograph and read-only usage',
        (tester) async {
          await open(tester, '$library/$key', language: language);
          final record = media.find(key)!;
          expect(find.byType(TextField), findsNothing);
          final image = tester.widget<Image>(
            find.byKey(Key('media-image-$key')),
          );
          expect(image.fit, BoxFit.contain);
          expect((image.image as AssetImage).assetName, record.image.assetPath);
          for (final usage in record.usages) {
            expect(
              find.byKey(Key('media-usage-${usage.href}')),
              findsOneWidget,
            );
          }
          expect(
            find.byKey(const Key('media-open-record')),
            record.recordHref == null ? findsNothing : findsOneWidget,
          );
          await tap(tester, find.byKey(const Key('media-back')));
          expect(appRouter.routeInformationProvider.value.uri.path, library);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
  testWidgets('citizen dossier edit preview credits and gallery links work', (
    tester,
  ) async {
    const detail = '$library/prithimpashaZamindarBari';
    await open(tester, detail);
    await tap(tester, find.byKey(const Key('media-open-record')));
    expect(
      appRouter.routeInformationProvider.value.uri.path,
      '/places/prithimpasha-zamindar-bari',
    );
    appRouter.go(detail);
    await tester.pumpAndSettle();
    await tap(
      tester,
      find.byKey(
        const Key(
          'media-usage-/admin/heritage-records/prithimpasha-zamindar-bari/edit',
        ),
      ),
    );
    expect(find.byKey(const Key('record-field-title')), findsOneWidget);
    appRouter.go(detail);
    await tester.pumpAndSettle();
    await tap(tester, find.byKey(const Key('media-credits')));
    expect(appRouter.routeInformationProvider.value.uri.path, '/image-credits');
    expect(find.text('Prototype media—rights review pending'), findsOneWidget);
  });
  testWidgets('dashboard menu active state and deferred workspace actions', (
    tester,
  ) async {
    await open(tester, '/admin');
    await tap(tester, find.byKey(const Key('admin-tool-Media Library')));
    expect(appRouter.routeInformationProvider.value.uri.path, library);
    await tap(tester, find.byTooltip('Open workspace menu'));
    final nav = find.byKey(const Key('admin-nav-media-library'));
    final semantics = tester.widget<Semantics>(
      find.ancestor(of: nav, matching: find.byType(Semantics)).first,
    );
    expect(semantics.properties.selected, isTrue);
    expect(
      find.byKey(const Key('admin-nav-verification-manager')),
      findsNothing,
    );
    expect(find.byKey(const Key('admin-nav-status-manager')), findsNothing);
    await tap(tester, find.byKey(const Key('admin-nav-dashboard')));
    expect(appRouter.routeInformationProvider.value.uri.path, '/admin');
  });
  testWidgets('unknown key has deterministic branded recovery', (tester) async {
    await open(tester, '$library/unknown');
    expect(find.text('Photograph not found'), findsOneWidget);
    await tap(tester, find.text('Back to Media Library'));
    expect(appRouter.routeInformationProvider.value.uri.path, library);
  });
  testWidgets(
    'fixture failure supports retry without touching citizen storage',
    (tester) async {
      final drafts = _GuardDraft(),
          bookmarks = _GuardBookmarks(),
          repository = _RetryMedia(media);
      await open(
        tester,
        library,
        repository: repository,
        drafts: drafts,
        bookmarks: bookmarks,
      );
      expect(find.text('Photographs could not be loaded'), findsOneWidget);
      await tap(tester, find.text('Try again'));
      expect(find.byKey(const Key('media-search')), findsOneWidget);
      expect(repository.calls, 2);
      expect(drafts.accesses, 0);
      expect(bookmarks.accesses, 0);
    },
  );
  for (final width in [320.0, 540.0, 820.0, 1280.0]) {
    for (final scale in [1.0, 1.3, 2.0]) {
      for (final route in [library, '$library/prithimpashaZamindarBari']) {
        testWidgets('no overflow at $width $scale $route', (tester) async {
          await open(
            tester,
            route,
            language: 'bn',
            size: Size(width, 900),
            scale: scale,
          );
          expect(tester.takeException(), isNull);
          final scroll = find.byKey(const Key('admin-scroll'));
          await tester.drag(scroll, const Offset(0, -10000));
          await tester.pumpAndSettle();
          expect(find.byKey(const Key('change-language')), findsOneWidget);
          expect(tester.takeException(), isNull);
        });
      }
    }
  }
  test('media strings have bilingual generated translations', () {
    final bn = lookupAppLocalizations(const Locale('bn'));
    for (final text in [
      'Media Library',
      'Media Detail Preview',
      'No photographs found',
      'Photograph not found',
      '9 of 9 photographs',
      '2 destinations',
      'Photographs could not be loaded',
      'The local media library could not be loaded. Try again.',
    ]) {
      expect(translated(text, bn), isNot(text), reason: text);
    }
  });
}
