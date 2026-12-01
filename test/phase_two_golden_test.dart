import 'dart:async';

import 'package:digital_heritage_app/app.dart';
import 'package:digital_heritage_app/core/app_startup.dart';
import 'package:digital_heritage_app/data/account_repository.dart';
import 'package:digital_heritage_app/data/contribution_repository.dart';
import 'package:digital_heritage_app/data/heritage_repository.dart';
import 'package:digital_heritage_app/data/models.dart';
import 'package:digital_heritage_app/data/pilot_location_repository.dart';
import 'package:digital_heritage_app/data/providers.dart';
import 'package:digital_heritage_app/features/workspace/home_area_picker.dart';
import 'package:digital_heritage_app/features/workspace/profile_home_area.dart';
import 'package:digital_heritage_app/l10n/generated/app_localizations.dart';
import 'package:digital_heritage_app/l10n/heritage_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'connected_account_test.dart' show FakeAccounts;
import 'contribution_test_support.dart';
import 'golden_test_support.dart';
import 'home_upazila_repository_test.dart' show selectedHome;

class _Locale extends LocaleController {
  _Locale(this.code);
  final String code;
  @override
  Locale? build() => Locale(code);
}

void main() {
  late HeritageCatalog catalog;
  setUpAll(() async {
    catalog = await FixtureHeritageRepository().loadCatalog();
    await loadGoldenFonts();
  });
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  Future<void> open(
    WidgetTester tester,
    String route,
    String code,
    Size size, {
    bool locationError = false,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final profile = route == '/profile';
    final accounts = FakeAccounts();
    if (profile) {
      accounts.identity = const AccountIdentity(
        id: citizenId,
        role: 'USER',
        email: 'citizen@example.test',
      );
    }
    addTearDown(accounts.events.close);
    final source = TestContributionGateway();
    final gateway = TestContributionGateway()
      ..userId = profile ? citizenId : null;
    gateway.intercept = (name, params) async {
      if (name == 'read_own_home_upazila') return selectedHome();
      if (name == 'list_locations' && locationError) {
        throw StateError('Synthetic unavailable lookup');
      }
      return source.rpc(name, params);
    };
    appRouter.go(route);
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          localeProvider.overrideWith(() => _Locale(code)),
          catalogProvider.overrideWith((ref) => catalog),
          accountRepositoryProvider.overrideWithValue(accounts),
          contributionGatewayProvider.overrideWithValue(gateway),
          pilotLocationRepositoryProvider.overrideWithValue(
            PilotLocationRepository(gateway.rpc),
          ),
        ],
        child: const DigitalHeritageApp(),
      ),
    );
    await settleGoldenScreen(tester, catalog);
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> alignArea(WidgetTester tester) async {
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await Scrollable.ensureVisible(
      tester.element(
        find.byType(ProfileHomeArea).evaluate().isNotEmpty
            ? find.byType(ProfileHomeArea)
            : find.byType(HomeAreaPicker),
      ),
      alignment: 0,
    );
    await settleGoldenScreen(tester, catalog);
  }

  Future<void> selectBangladeshi(WidgetTester tester, String code) async {
    await tap(tester, find.byKey(const Key('registration-nationality')));
    await tap(tester, find.text(code == 'en' ? 'Yes' : 'হ্যাঁ').last);
  }

  Future<void> capture(WidgetTester tester, String name) async {
    expectGoldenScreenReady();
    expect(tester.takeException(), isNull);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/phase2_$name.png'),
    );
  }

  for (final code in ['en', 'bn']) {
    for (final (width, height) in [
      (390.0, 844.0),
      (540.0, 870.0),
      (820.0, 1180.0),
      (1280.0, 900.0),
    ]) {
      testWidgets('Phase 2 connected Signup $code $width golden', (
        tester,
      ) async {
        await open(tester, '/auth', code, Size(width, height));
        await tap(tester, find.byKey(const Key('workspace-tab-1')));
        await selectBangladeshi(tester, code);
        for (final (id, en, bn) in [
          ('division', 'Sylhet Division', 'সিলেট বিভাগ'),
          ('district', 'Sylhet', 'সিলেট'),
          ('upazila', 'Jaintiapur', 'জৈন্তাপুর'),
        ]) {
          await tap(
            tester,
            find.byWidgetPredicate(
              (w) =>
                  w is DropdownButtonFormField<String> &&
                  w.key.toString().contains('home-$id-'),
            ),
          );
          await tap(tester, find.text(code == 'en' ? en : bn).last);
        }
        await alignArea(tester);
        await capture(tester, 'signup_${code}_${width.toInt()}');
      });

      testWidgets('Phase 2 connected Profile $code $width golden', (
        tester,
      ) async {
        await open(tester, '/profile', code, Size(width, height));
        await tap(tester, find.byKey(const Key('profile-home-edit')));
        await alignArea(tester);
        await capture(tester, 'profile_${code}_${width.toInt()}');
      });
    }
    testWidgets('Phase 2 Signup location error $code golden', (tester) async {
      await open(
        tester,
        '/auth',
        code,
        const Size(390, 844),
        locationError: true,
      );
      await tap(tester, find.byKey(const Key('workspace-tab-1')));
      await selectBangladeshi(tester, code);
      await alignArea(tester);
      expect(
        find.text(lookupAppLocalizations(Locale(code)).homeLocationsError),
        findsOneWidget,
      );
      await capture(tester, 'signup_${code}_location_error');
    });
    testWidgets('Phase 2 saved Profile $code golden', (tester) async {
      await open(tester, '/profile', code, const Size(390, 844));
      await Scrollable.ensureVisible(
        tester.element(find.byType(ProfileHomeArea)),
        alignment: 0,
      );
      await settleGoldenScreen(tester, catalog);
      expect(
        find.text(code == 'en' ? 'Jaintiapur' : 'জৈন্তাপুর'),
        findsOneWidget,
      );
      await capture(tester, 'profile_${code}_saved');
    });
    testWidgets('Phase 2 photo attribution $code golden', (tester) async {
      await open(
        tester,
        '/places/prithimpasha-zamindar-bari',
        code,
        const Size(390, 844),
      );
      await tap(
        tester,
        find.byKey(
          const ValueKey('photo-attribution-prithimpashaZamindarBari'),
        ),
      );
      expect(find.byType(BottomSheet), findsOneWidget);
      await capture(tester, 'photo_attribution_$code');
    });
  }

  testWidgets(
    'Phase 2 delayed startup splash then language deep-link goldens',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final initialized = Completer<Widget>();
      const path = '/add?mode=report';
      appRouter.go(path);
      await tester.pumpWidget(
        RepaintBoundary(
          key: const Key('startup-frame'),
          child: AppStartup(initialize: () => initialized.future),
        ),
      );
      await tester.runAsync(
        () => precacheImage(
          const AssetImage('assets/images/heritage-logo.png'),
          tester.element(find.byKey(const Key('startup-logo'))),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('startup-logo')), findsOneWidget);
      expect(expectGoldenScreenReady, throwsA(isA<TestFailure>()));
      await expectLater(
        find.byKey(const Key('startup-frame')),
        matchesGoldenFile('goldens/phase2_startup_logo.png'),
      );
      initialized.complete(
        ProviderScope(
          overrides: [catalogProvider.overrideWith((ref) => catalog)],
          child: const DigitalHeritageApp(),
        ),
      );
      await tester.pumpAndSettle();
      await settleGoldenScreen(tester, catalog);
      expect(find.byType(LanguageOpening), findsOneWidget);
      expect(appRouter.routeInformationProvider.value.uri.toString(), path);
      await capture(tester, 'startup_ready_language');
    },
  );

  testWidgets('page snapshot guard rejects a data-loading frame', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: CircularProgressIndicator())),
    );
    expect(expectGoldenScreenReady, throwsA(isA<TestFailure>()));
  });
}
