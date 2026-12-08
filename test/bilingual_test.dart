import 'dart:convert';
import 'package:digital_heritage_app/app.dart';
import 'package:digital_heritage_app/features/add/add_screen.dart';
import 'package:digital_heritage_app/data/draft_store.dart';
import 'package:digital_heritage_app/data/evidence_picker.dart';
import 'package:digital_heritage_app/data/external_links.dart';
import 'package:digital_heritage_app/data/heritage_repository.dart';
import 'package:digital_heritage_app/data/models.dart';
import 'package:digital_heritage_app/data/providers.dart';
import 'package:digital_heritage_app/l10n/heritage_localizations.dart';
import 'package:digital_heritage_app/l10n/generated/app_localizations.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late HeritageCatalog catalog;
  setUpAll(() async {
    catalog = await FixtureHeritageRepository().loadCatalog();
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
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });
  Future<ProviderContainer> open(
    WidgetTester tester,
    String route, {
    String? language,
    Size size = const Size(390, 844),
    EvidencePicker? picker,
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
        if (picker != null) evidencePickerProvider.overrideWithValue(picker),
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
    if (language != null) {
      await tester.tap(find.byKey(Key('choose-$language')));
      await tester.pumpAndSettle();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)),
      );
      await tester.pump(const Duration(seconds: 1));
    }
    return container;
  }

  Future<void> switchUsingFooter(WidgetTester tester, String language) async {
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('change-language')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('change-language')));
    await tester.pumpAndSettle();
    final current = Localizations.localeOf(
      tester.element(find.byType(AlertDialog)),
    ).languageCode;
    expect(
      find.text(lookupAppLocalizations(Locale(current)).m1ee9cc3793a0),
      findsOneWidget,
    );
    expect(
      find.text('Choose your language / আপনার ভাষা নির্বাচন করুন'),
      findsNothing,
    );
    await tester.tap(find.byKey(Key('choose-$language')));
    await tester.pumpAndSettle();
    expect(
      find.text(language == 'en' ? 'Language: English' : 'ভাষা: বাংলা'),
      findsOneWidget,
    );
  }

  test('English and Bangla content search share stable identifiers', () {
    expect(bilingualMatches(['Gopal Mishty Ghor'], 'গোপাল'), true);
    expect(
      translated('Under Review', lookupAppLocalizations(const Locale('bn'))),
      'পর্যালোচনাধীন',
    );
    expect(catalog.detail.id, 'prithimpasha-zamindar-bari');
    expect(
      catalog.images.values
          .where((e) => e.rightsStatus == RightsStatus.prototypeOnly)
          .length,
      6,
    );
  });
  testWidgets(
    'opening is immediate, preserves query and locale survives navigation/resume only',
    (tester) async {
      final container = await open(tester, '/add?mode=report');
      expect(
        find.text('Choose your language\nআপনার ভাষা নির্বাচন করুন'),
        findsOneWidget,
      );
      expect(find.byType(TextFormField), findsNothing);
      await tester.tap(find.byKey(const Key('choose-bn')));
      await tester.pumpAndSettle();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(
        appRouter.routeInformationProvider.value.uri.toString(),
        '/add?mode=report',
      );
      expect(container.read(localeProvider), const Locale('bn'));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      expect(container.read(localeProvider), const Locale('bn'));
      appRouter.go('/places');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('choose-bn')), findsNothing);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(const ProviderScope(child: DigitalHeritageApp()));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('choose-en')), findsOneWidget);
    },
  );
  testWidgets(
    'switching preserves literal form entries and real local attachments',
    (tester) async {
      final png = Uint8List.fromList(
        base64Decode(
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+jfWQAAAAASUVORK5CYII=',
        ),
      );
      await open(
        tester,
        '/add',
        language: 'en',
        picker: (_) => Future.value([
          XFile.fromData(
            png,
            path: 'Under Review.png',
            name: 'Under Review.png',
            mimeType: 'image/png',
          ),
        ]),
      );
      final title = find.byType(TextFormField).first;
      await tester.enterText(title, 'Under Review');
      tester.testTextInput.hide();
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Photo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Photo'));
      await tester.pumpAndSettle();
      expect(find.text('3 / 3 added'), findsOneWidget);
      final stateBefore = tester.state(find.byType(AddScreen));
      await switchUsingFooter(tester, 'bn');
      expect(
        identical(stateBefore, tester.state(find.byType(AddScreen))),
        true,
        reason: 'Language changes must retain Add screen state',
      );
      expect(
        tester.widget<TextFormField>(title).controller!.text,
        'Under Review',
      );
      expect(find.text('Under Review.png'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      expect(
        (await SharedPreferencesAsync().getString(
          PreferencesContributionDraftStore.storageKey,
        ))!,
        contains('Under Review'),
      );
    },
  );
  testWidgets(
    'file cancellation and unsupported picker leave evidence unchanged',
    (tester) async {
      var fail = false;
      await open(
        tester,
        '/add',
        language: 'en',
        picker: (_) async {
          if (fail) throw UnsupportedError('No picker');
          return [];
        },
      );
      await tester.ensureVisible(find.text('Photo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Photo'));
      await tester.pumpAndSettle();
      expect(find.text('2 / 3 added'), findsOneWidget);
      fail = true;
      await tester.tap(find.text('Photo'));
      await tester.pumpAndSettle();
      expect(
        find.text('File selection is not available on this device.'),
        findsOneWidget,
      );
      expect(find.text('2 / 3 added'), findsOneWidget);
    },
  );
  testWidgets(
    'Bangla and English searches keep query, filters, and bookmarks across switching',
    (tester) async {
      await open(tester, '/places', language: 'en');
      await tester.tap(find.byTooltip('Search archive'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'পৃথিমপাশা');
      await tester.pumpAndSettle();
      expect(find.text('Prithimpasha Zamindar Bari'), findsOneWidget);
      await tester.ensureVisible(find.byTooltip('Bookmark place'));
      await tester.tap(find.byTooltip('Bookmark place'));
      await tester.pump();
      await switchUsingFooter(tester, 'bn');
      expect(find.text('পৃথিমপাশা জমিদার বাড়ি'), findsOneWidget);
      expect(find.byTooltip('বুকমার্ক সরান'), findsOneWidget);
      expect(
        tester
                .widget<TextField>(find.byType(TextField).first)
                .controller
                ?.text ??
            tester
                .widget<EditableText>(find.byType(EditableText).first)
                .controller
                .text,
        'পৃথিমপাশা',
      );
    },
  );
  testWidgets(
    'corrupt draft survives edits and locale switching until manual save',
    (tester) async {
      final preferences = SharedPreferencesAsync();
      const invalid = '{do not destroy my interrupted draft';
      await preferences.setString(
        PreferencesContributionDraftStore.storageKey,
        invalid,
      );
      await open(tester, '/add', language: 'en');
      expect(
        find.textContaining('Existing data was left untouched'),
        findsOneWidget,
      );
      await tester.enterText(
        find.byType(TextFormField).first,
        'My untouched বাংলা edit',
      );
      await tester.pump(const Duration(seconds: 1));
      await switchUsingFooter(tester, 'bn');
      expect(
        await preferences.getString(
          PreferencesContributionDraftStore.storageKey,
        ),
        invalid,
      );
      await switchUsingFooter(tester, 'en');
      final save = find.text('Save Offline Draft');
      await tester.ensureVisible(save);
      await tester.pumpAndSettle();
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(
        (await PreferencesContributionDraftStore().load()).draft!.title,
        'My untouched বাংলা edit',
      );
    },
  );

  for (final throws in [false, true]) {
    testWidgets(
      'external link ${throws ? 'exception' : 'failure'} has localized feedback',
      (tester) async {
        await open(
          tester,
          '/places/irabati-panthashala',
          language: 'bn',
          launcher: (_) async {
            if (throws) throw UnsupportedError('No browser');
            return false;
          },
        );
        await tester.ensureVisible(find.byTooltip('ছবির কৃতজ্ঞতা').first);
        await tester.tap(find.byTooltip('ছবির কৃতজ্ঞতা').first);
        await tester.pumpAndSettle();
        final source = find
            .text(
              translated('Source', lookupAppLocalizations(const Locale('bn'))),
            )
            .first;
        await tester.ensureVisible(source);
        await tester.pumpAndSettle();
        await tester.tap(source);
        await tester.pump();
        expect(find.text('লিংকটি খোলা যায়নি।'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('back flushes edits pending inside the 700ms debounce', (
    tester,
  ) async {
    await open(tester, '/add', language: 'en');
    await tester.enterText(
      find.byType(TextFormField).first,
      'Saved before debounce',
    );
    appRouter.go('/');
    await tester.pumpAndSettle();
    expect(
      (await PreferencesContributionDraftStore().load()).draft?.title,
      'Saved before debounce',
    );
  });

  for (final alias in ['jaintapur', 'jaintiapur']) {
    testWidgets('$alias legacy URL redirects after language selection', (
      tester,
    ) async {
      await open(
        tester,
        '/places/$alias-megalithic-tombs?review=1',
        language: 'bn',
      );
      expect(
        appRouter.routeInformationProvider.value.uri.path,
        '/places/prithimpasha-zamindar-bari',
      );
      expect(appRouter.routeInformationProvider.value.uri.query, 'review=1');
      expect(find.text('পৃথিমপাশা জমিদার বাড়ি'), findsWidgets);
    });
  }
  testWidgets(
    'new Bangla example is seeded once and restored text is never translated',
    (tester) async {
      await open(tester, '/add', language: 'bn');
      expect(
        tester
            .widget<TextFormField>(find.byType(TextFormField).first)
            .controller!
            .text,
        'ভবানীপুরের প্রাচীন খাড়া পাথর',
      );
      await tester.enterText(
        find.byType(TextFormField).first,
        'Gopal Mishty Ghor',
      );
      await switchUsingFooter(tester, 'en');
      expect(
        tester
            .widget<TextFormField>(find.byType(TextFormField).first)
            .controller!
            .text,
        'Gopal Mishty Ghor',
      );
    },
  );
  for (final route in [
    '/',
    '/places',
    '/places/prithimpasha-zamindar-bari',
    '/add',
  ]) {
    for (final scale in [1.0, 1.3, 2.0]) {
      testWidgets('Bangla $route at 320px/${scale}x wraps without exceptions', (
        tester,
      ) async {
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await open(tester, route, language: 'bn', size: const Size(320, 844));
        expect(tester.takeException(), isNull);
        await tester.ensureVisible(find.byKey(const Key('change-language')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
    for (final width in [390.0, 540.0, 820.0, 1280.0]) {
      testWidgets('Bangla $route responsive at $width', (tester) async {
        await open(tester, route, language: 'bn', size: Size(width, 900));
        expect(tester.takeException(), isNull);
      });
    }
  }
}
