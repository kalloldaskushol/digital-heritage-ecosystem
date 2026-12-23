import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:digital_heritage_app/app.dart';
import 'package:digital_heritage_app/core/app_startup.dart';
import 'package:digital_heritage_app/data/account_repository.dart';
import 'package:digital_heritage_app/data/contribution_repository.dart';
import 'package:digital_heritage_app/data/heritage_repository.dart';
import 'package:digital_heritage_app/data/models.dart';
import 'package:digital_heritage_app/data/pilot_location_repository.dart';
import 'package:digital_heritage_app/data/providers.dart';
import 'package:digital_heritage_app/data/external_links.dart';
import 'package:digital_heritage_app/l10n/generated/app_localizations.dart';
import 'package:digital_heritage_app/l10n/heritage_localizations.dart';
import 'package:digital_heritage_app/features/shared/app_chrome.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'connected_account_test.dart' show FakeAccounts;
import 'contribution_test_support.dart';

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
  });
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  Future<ProviderContainer> open(
    WidgetTester tester,
    String route,
    String code,
    FakeAccounts accounts,
    TestContributionGateway gateway, {
    bool opening = false,
    bool connected = true,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    appRouter.go(route);
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          if (!opening) localeProvider.overrideWith(() => _Locale(code)),
          catalogProvider.overrideWith((ref) => catalog),
          accountRepositoryProvider.overrideWithValue(
            connected ? accounts : null,
          ),
          contributionGatewayProvider.overrideWithValue(
            connected ? gateway : null,
          ),
          pilotLocationRepositoryProvider.overrideWithValue(
            PilotLocationRepository(gateway.rpc),
          ),
          linkLauncherProvider.overrideWithValue((_) async => false),
        ],
        child: const RepaintBoundary(
          key: Key('phase2-screen'),
          child: DigitalHeritageApp(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(
      tester.element(find.byType(DigitalHeritageApp)),
    );
  }

  Future<void> tap(WidgetTester tester, Finder target) async {
    tester.testTextInput.hide();
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Future<void> selectArea(WidgetTester tester, String code) async {
    for (final (id, en, bn) in [
      ('division', 'Sylhet Division', 'সিলেট বিভাগ'),
      ('district', 'Sylhet', 'সিলেট'),
      ('upazila', 'Jaintiapur', 'জৈন্তাপুর'),
    ]) {
      final field = find.byWidgetPredicate(
        (w) =>
            w is DropdownButtonFormField<String> &&
            w.key.toString().contains('home-$id-'),
      );
      await tap(tester, field);
      await tap(tester, find.text(code == 'en' ? en : bn).last);
    }
  }

  Future<void> chooseNationality(
    WidgetTester tester,
    String code,
    bool bangladeshi,
  ) async {
    await tap(tester, find.byKey(const Key('registration-nationality')));
    await tap(
      tester,
      find
          .text(
            code == 'en'
                ? (bangladeshi ? 'Yes' : 'No')
                : (bangladeshi ? 'হ্যাঁ' : 'না'),
          )
          .last,
    );
  }

  for (final code in ['en', 'bn']) {
    final m = lookupAppLocalizations(Locale(code));
    testWidgets(
      'Signup $code requires home and preserves literal inputs through locale switching',
      (tester) async {
        final accounts = FakeAccounts();
        addTearDown(accounts.events.close);
        final gateway = TestContributionGateway()..userId = null;
        final container = await open(
          tester,
          '/auth?next=%2Fadd%3Fmode%3Dreport',
          code,
          accounts,
          gateway,
        );
        await tap(tester, find.byKey(const Key('workspace-tab-1')));
        for (final (key, value) in [
          ('name', 'Literal বাংলা name'),
          ('email', 'new@example.test'),
          ('password', 'Password-123'),
          ('confirmation', 'Password-123'),
        ]) {
          await tester.enterText(find.byKey(Key('connected-$key')), value);
        }
        await tap(tester, find.byKey(const Key('connected-auth-submit')));
        expect(
          find.text(
            code == 'en' ? 'Select Yes or No.' : 'হ্যাঁ বা না বেছে নিন।',
          ),
          findsOneWidget,
        );
        expect(accounts.submittedEmail, isNull);
        await chooseNationality(tester, code, true);
        await tap(tester, find.byKey(const Key('connected-auth-submit')));
        expect(find.text(m.homeAreaRequired), findsOneWidget);
        expect(accounts.submittedEmail, isNull);
        expect(gateway.userId, isNull);
        await selectArea(tester, code);
        container
            .read(localeProvider.notifier)
            .choose(code == 'en' ? 'bn' : 'en');
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<TextFormField>(find.byKey(const Key('connected-name')))
              .controller!
              .text,
          'Literal বাংলা name',
        );
        await tap(tester, find.byKey(const Key('connected-auth-submit')));
        expect(accounts.submittedHomeUpazila, upazilaId);
        expect(accounts.submittedPassword, 'Password-123');
        expect(
          gateway.calls.every((call) => call.$1 == 'list_locations'),
          isTrue,
        );
        expect(
          appRouter.routeInformationProvider.value.uri.queryParameters['next'],
          '/add?mode=report',
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Signup $code shows location failure and retries without losing inputs',
      (tester) async {
        final accounts = FakeAccounts();
        addTearDown(accounts.events.close);
        final source = TestContributionGateway();
        var fail = true;
        final gateway = TestContributionGateway()..userId = null;
        gateway.intercept = (name, params) async {
          if (fail) throw StateError('Private server detail');
          return source.rpc(name, params);
        };
        await open(tester, '/auth', code, accounts, gateway);
        await tap(tester, find.byKey(const Key('workspace-tab-1')));
        await tester.enterText(
          find.byKey(const Key('connected-email')),
          'retained@example.test',
        );
        await chooseNationality(tester, code, true);
        expect(find.text(m.homeLocationsError), findsOneWidget);
        expect(find.textContaining('Private server detail'), findsNothing);
        fail = false;
        await tap(tester, find.byKey(const Key('home-locations-retry')));
        await selectArea(tester, code);
        expect(
          tester
              .widget<TextFormField>(find.byKey(const Key('connected-email')))
              .controller!
              .text,
          'retained@example.test',
        );
      },
    );

    testWidgets('Signup $code can omit home area after choosing No', (
      tester,
    ) async {
      final accounts = FakeAccounts();
      addTearDown(accounts.events.close);
      final gateway = TestContributionGateway()..userId = null;
      await open(tester, '/auth', code, accounts, gateway);
      await tap(tester, find.byKey(const Key('workspace-tab-1')));
      await chooseNationality(tester, code, true);
      await selectArea(tester, code);
      await chooseNationality(tester, code, false);
      expect(find.byType(DropdownButtonFormField<String>), findsNothing);
      for (final (key, value) in [
        ('name', 'Example citizen'),
        ('email', 'visitor@example.test'),
        ('password', 'Password-123'),
        ('confirmation', 'Password-123'),
      ]) {
        await tester.enterText(find.byKey(Key('connected-$key')), value);
      }
      await tap(tester, find.byKey(const Key('connected-auth-submit')));
      expect(accounts.submittedEmail, 'visitor@example.test');
      expect(accounts.submittedHomeUpazila, isNull);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'Profile $code permits unset area, saves, and reloads from the repository on reopening',
      (tester) async {
        final accounts = FakeAccounts()
          ..identity = const AccountIdentity(
            id: citizenId,
            role: 'USER',
            email: 'citizen@example.test',
          );
        addTearDown(accounts.events.close);
        final source = TestContributionGateway();
        final gateway = TestContributionGateway();
        String? stored;
        var reads = 0, updates = 0;
        gateway.intercept = (name, params) async {
          if (name == 'list_locations') return source.rpc(name, params);
          if (name == 'read_own_home_upazila' ||
              name == 'update_own_home_upazila') {
            if (name.startsWith('read_')) {
              reads++;
            } else {
              updates++;
              stored = params['p_upazila_id'] as String;
            }
            return {
              'homeUpazila': stored == null
                  ? null
                  : {
                      'id': stored,
                      'code': 'jaintiapur',
                      'nameEn': 'Jaintiapur',
                      'nameBn': 'জৈন্তাপুর',
                      'geography': geography,
                      'selectable': true,
                    },
            };
          }
          throw StateError('Unexpected command');
        };
        await open(tester, '/profile', code, accounts, gateway);
        expect(find.text(m.homeAreaUnset), findsOneWidget);
        await tap(tester, find.byKey(const Key('profile-home-edit')));
        await tap(tester, find.byKey(const Key('profile-home-save')));
        expect(find.text(m.homeAreaRequired), findsOneWidget);
        expect(updates, 0);
        await selectArea(tester, code);
        await tap(tester, find.byKey(const Key('profile-home-save')));
        expect(stored, upazilaId);
        expect(find.text(m.homeAreaSaved), findsOneWidget);
        expect(updates, 1);
        await tester.pumpWidget(const SizedBox());
        await open(tester, '/profile', code, accounts, gateway);
        expect(
          find.text(code == 'en' ? 'Jaintiapur' : 'জৈন্তাপুর'),
          findsOneWidget,
        );
        expect(reads, 2);
        expect(accounts.identity!.role, 'USER');
        expect(
          gateway.calls.every(
            (call) => [
              'list_locations',
              'read_own_home_upazila',
              'update_own_home_upazila',
            ].contains(call.$1),
          ),
          isTrue,
        );
      },
    );
  }

  for (final code in ['en', 'bn']) {
    for (final (role, workspace) in [
      ('USER', null),
      ('ADMIN', 'Admin Workspace'),
      ('SUPER_ADMIN', 'Super Admin Workspace'),
    ]) {
      testWidgets('Profile $code shows the right workspace order for $role', (
        tester,
      ) async {
        final gateway = TestContributionGateway();
        final accounts = FakeAccounts()
          ..identity = AccountIdentity(
            id: gateway.userId!,
            role: role,
            email: 'citizen@example.test',
          );
        addTearDown(accounts.events.close);
        await open(tester, '/profile', code, accounts, gateway);
        final saved = find.byKey(const Key('profile-link-/registry'));
        final profileContext = tester.element(saved);
        final staff = find.byKey(const Key('profile-staff-workspace'));
        final personal = find.text(localize(profileContext, 'Your Workspace'));
        expect(personal, findsOneWidget);
        if (workspace == null) {
          expect(staff, findsNothing);
        } else {
          expect(
            tester.getBottomLeft(staff).dy,
            lessThan(tester.getTopLeft(personal).dy),
          );
        }
        for (final label in ['Admin Workspace', 'Super Admin Workspace']) {
          expect(
            find.text(localize(profileContext, label)),
            label == workspace ? findsOneWidget : findsNothing,
          );
        }
        expect(find.text('Support local heritage'), findsNothing);
        expect(find.text('On this device'), findsNothing);
        if (code == 'en') {
          expect(find.text('ব্যবহারকারীর প্রোফাইল'), findsNothing);
        }
      });
    }
  }

  testWidgets('retired URLs fall back safely without a photo credits control', (
    tester,
  ) async {
    final accounts = FakeAccounts();
    addTearDown(accounts.events.close);
    final gateway = TestContributionGateway()..userId = null;
    await open(tester, '/request-admin', 'en', accounts, gateway);
    expect(appRouter.routeInformationProvider.value.uri.path, '/profile');
    expect(find.text('Request to Become Admin'), findsNothing);
    expect(find.byKey(const Key('request-submit')), findsNothing);
    appRouter.go('/image-credits');
    await tester.pumpAndSettle();
    expect(appRouter.routeInformationProvider.value.uri.path, '/');
    expect(find.text('Image credits & media rights'), findsNothing);
    expect(find.byTooltip('Photo attribution'), findsNothing);
    expect(find.byType(HeritageAssetImage), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Add still shows its evidence photo without a photo credits control',
    (tester) async {
      final accounts = FakeAccounts();
      addTearDown(accounts.events.close);
      final gateway = TestContributionGateway()..userId = null;
      await open(tester, '/add', 'en', accounts, gateway, connected: false);
      final preview = find.byType(RegisteredAssetPreview);
      expect(preview, findsOneWidget);
      expect(
        find.descendant(of: preview, matching: find.byType(HeritageAssetImage)),
        findsOneWidget,
      );
      await tap(tester, preview);
      expect(find.byTooltip('Photo attribution'), findsNothing);
      expect(find.byType(BottomSheet), findsNothing);
    },
  );

  for (final code in ['en', 'bn']) {
    for (final (route, imageId) in [
      ('/food', 'gopalMishtyGhor'),
      ('/culture', 'sylhetiDhamail'),
      ('/culture/sylheti-dhamail', 'sylhetiDhamail'),
      ('/registry', 'keaneBridgeClock'),
      ('/places/prithimpasha-zamindar-bari', 'keaneBridgeClock'),
    ]) {
      testWidgets(
        '$route $code keeps its photo and hides the photo credits control',
        (tester) async {
          final accounts = FakeAccounts();
          addTearDown(accounts.events.close);
          final gateway = TestContributionGateway()..userId = null;
          final container = await open(
            tester,
            route,
            code,
            accounts,
            gateway,
            connected: false,
          );
          if (route == '/registry') {
            await container
                .read(bookmarksProvider.notifier)
                .toggle('ali-amjad-clock-keane-bridge');
            await tester.pumpAndSettle();
          }
          expect(
            find.byWidgetPredicate(
              (widget) =>
                  widget is HeritageAssetImage && widget.image.id == imageId,
            ),
            findsWidgets,
          );
          final label = code == 'en' ? 'Photo attribution' : 'ছবির কৃতজ্ঞতা';
          expect(find.byTooltip(label), findsNothing);
          if (route == '/food') {
            final save = find.byKey(const Key('save-gopal-mishty-ghor-sylhet'));
            await tap(tester, save);
            expect(
              container.read(bookmarksProvider),
              contains('gopal-mishty-ghor-sylhet'),
            );
            expect(find.byType(BottomSheet), findsNothing);
          } else if (route == '/registry') {
            final remove = find.byKey(
              const Key('remove-saved-ali-amjad-clock-keane-bridge'),
            );
            await tap(tester, remove);
            expect(container.read(bookmarksProvider), isEmpty);
            expect(find.byType(BottomSheet), findsNothing);
          }
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets(
    'startup shows logo only while initialization is pending and preserves language/deep link flow',
    (tester) async {
      appRouter.go('/add?mode=report');
      final ready = Completer<Widget>();
      await tester.pumpWidget(AppStartup(initialize: () => ready.future));
      expect(find.byKey(const Key('startup-logo')), findsOneWidget);
      expect(find.byKey(const Key('choose-en')), findsNothing);
      await tester.pump(const Duration(seconds: 3));
      expect(find.byKey(const Key('startup-logo')), findsOneWidget);
      ready.complete(
        ProviderScope(
          overrides: [catalogProvider.overrideWith((ref) => catalog)],
          child: const DigitalHeritageApp(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('startup-logo')), findsNothing);
      expect(find.byKey(const Key('choose-en')), findsOneWidget);
      await tap(tester, find.byKey(const Key('choose-en')));
      expect(
        appRouter.routeInformationProvider.value.uri.toString(),
        '/add?mode=report',
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('startup failure is recoverable without exposing server errors', (
    tester,
  ) async {
    var calls = 0;
    await tester.pumpWidget(
      AppStartup(
        initialize: () async {
          if (++calls == 1) throw StateError('Secret configuration');
          return const Directionality(
            textDirection: TextDirection.ltr,
            child: Text('Ready'),
          );
        },
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Secret configuration'), findsNothing);
    await tester.tap(find.byKey(const Key('startup-retry')));
    await tester.pumpAndSettle();
    expect(find.text('Ready'), findsOneWidget);
  });

  for (final code in ['en', 'bn']) {
    for (final width in [320.0, 390.0, 540.0, 820.0, 1280.0]) {
      testWidgets(
        'Signup and Profile $code $width with 200% text and keyboard',
        (tester) async {
          final accounts = FakeAccounts();
          addTearDown(accounts.events.close);
          final source = TestContributionGateway();
          final gateway = TestContributionGateway()..userId = null;
          await open(tester, '/auth', code, accounts, gateway);
          tester.view.physicalSize = Size(width, 900);
          tester.platformDispatcher.textScaleFactorTestValue = 2;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          await tap(tester, find.byKey(const Key('workspace-tab-1')));
          await chooseNationality(tester, code, true);
          await selectArea(tester, code);
          tester.view.viewInsets = const FakeViewPadding(bottom: 240);
          addTearDown(tester.view.resetViewInsets);
          await tester.ensureVisible(
            find.byKey(const Key('connected-confirmation')),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          tester.view.resetViewInsets();
          tester.platformDispatcher.clearTextScaleFactorTestValue();
          await tester.pumpAndSettle();
          await Scrollable.ensureVisible(
            tester.element(find.byType(DropdownButtonFormField<String>).first),
            alignment: .2,
          );
          await tester.pumpAndSettle();
          Future<void> capture(String label) async {
            final boundary = tester.renderObject<RenderRepaintBoundary>(
              find.byKey(const Key('phase2-screen')),
            );
            final image = await boundary.toImage(pixelRatio: 1);
            final data = await image.toByteData(format: ui.ImageByteFormat.png);
            final file = File(
              'build/phase2-review/$label-$code-${width.toInt()}.png',
            );
            file.parent.createSync(recursive: true);
            file.writeAsBytesSync(data!.buffer.asUint8List());
            image.dispose();
          }

          await tester.runAsync(() => capture('signup'));
          accounts.identity = const AccountIdentity(
            id: citizenId,
            role: 'USER',
            email: 'citizen@example.test',
          );
          gateway.userId = citizenId;
          gateway.intercept = (name, params) => name == 'read_own_home_upazila'
              ? Future.value({'homeUpazila': null})
              : source.rpc(name, params);
          await open(tester, '/profile', code, accounts, gateway);
          tester.view.physicalSize = Size(width, 900);
          tester.platformDispatcher.textScaleFactorTestValue = 2;
          await tap(tester, find.byKey(const Key('profile-home-edit')));
          await selectArea(tester, code);
          expect(tester.takeException(), isNull);
          tester.platformDispatcher.clearTextScaleFactorTestValue();
          await tester.pumpAndSettle();
          await Scrollable.ensureVisible(
            tester.element(find.byType(DropdownButtonFormField<String>).first),
            alignment: .2,
          );
          await tester.pumpAndSettle();
          await tester.runAsync(() => capture('profile'));
        },
      );
    }
  }
  test(
    'web splash uses the existing logo and first-frame removal without a timer',
    () {
      final source = File('web/index.html').readAsStringSync();
      expect(source, contains('assets/assets/images/heritage-logo.png'));
      expect(source, contains('flutter-first-frame'));
      expect(source, isNot(contains('setTimeout')));
    },
  );
}
