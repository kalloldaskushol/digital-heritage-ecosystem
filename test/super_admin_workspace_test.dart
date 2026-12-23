import 'dart:async';
import 'package:digital_heritage_app/app.dart';
import 'package:digital_heritage_app/data/account_repository.dart';
import 'package:digital_heritage_app/data/contribution_repository.dart';
import 'package:digital_heritage_app/data/heritage_repository.dart';
import 'package:digital_heritage_app/data/models.dart';
import 'package:digital_heritage_app/data/pilot_location_repository.dart';
import 'package:digital_heritage_app/data/providers.dart';
import 'package:digital_heritage_app/features/admin/admin_widgets.dart';
import 'package:digital_heritage_app/features/admin/super_admin_routes.dart';
import 'package:digital_heritage_app/features/admin/super_overview_screen.dart';
import 'package:digital_heritage_app/features/shared/reference_icon.dart';
import 'package:digital_heritage_app/features/workspace/home_area_picker.dart';
import 'package:digital_heritage_app/l10n/heritage_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'connected_review_test_support.dart';
import 'contribution_test_support.dart';
import 'golden_test_support.dart';
import 'super_admin_test_support.dart';

class _Locale extends LocaleController {
  _Locale(this.language);
  final String language;
  @override
  Locale? build() => Locale(language);
}

void main() {
  late HeritageCatalog catalog;
  late SuperTestGateway gateway;
  late ReviewTestAccounts accounts;
  setUpAll(() async {
    catalog = await FixtureHeritageRepository().loadCatalog();
    await loadGoldenFonts();
  });
  setUp(() {
    gateway = SuperTestGateway();
    accounts = ReviewTestAccounts(gateway);
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });
  tearDown(() async {
    appRouter.go('/');
    await accounts.events.close();
  });
  Future<ProviderContainer> open(
    WidgetTester tester,
    String route, {
    String language = 'en',
    double width = 390,
    double scale = 1,
    bool settle = true,
    bool opening = false,
  }) async {
    tester.view.physicalSize = Size(width, 844);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    appRouter.go(route);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          if (!opening) localeProvider.overrideWith(() => _Locale(language)),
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
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
    }
    return ProviderScope.containerOf(
      tester.element(find.byType(DigitalHeritageApp)),
    );
  }

  Future<void> click(WidgetTester tester, Finder finder) async {
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> choose(WidgetTester tester, String level, String label) async {
    final picker = find.byWidgetPredicate(
      (w) =>
          w is DropdownButtonFormField<String> &&
          w.key.toString().contains('home-$level-'),
    );
    await click(tester, picker.last);
    await tester.tap(find.text(label).last);
    await tester.pumpAndSettle();
  }

  Future<void> district(WidgetTester tester, {String language = 'en'}) async {
    await choose(
      tester,
      'division',
      language == 'en' ? 'Sylhet Division' : 'সিলেট বিভাগ',
    );
    await choose(tester, 'district', language == 'en' ? 'Sylhet' : 'সিলেট');
  }

  Future<void> reason(WidgetTester tester, String value) async {
    final f = find.byKey(const Key('super-assignment-reason'));
    await tester.ensureVisible(f);
    await tester.enterText(f, value);
    await tester.pumpAndSettle();
  }

  Future<void> grant(WidgetTester tester, {String language = 'en'}) async {
    await district(tester, language: language);
    expect(find.byType(CheckboxListTile), findsNothing);
    await reason(tester, 'Explicit local appointment বাংলা');
    await click(tester, find.byKey(const Key('super-review-access')));
  }

  test(
    'retired detail URLs preserve valid person, query and fragment without inventing an example identity',
    () {
      final uri = Uri.parse(
        retiredSuperPeoplePath(
          Uri.parse(
            '/super-admin/administrators/$selectedPersonId?scope=x#access',
          ),
          selectedPersonId,
        ),
      );
      expect(uri.path, '/super-admin/people');
      expect(uri.queryParameters, {'scope': 'x', 'person': selectedPersonId});
      expect(uri.fragment, 'access');
      expect(
        retiredSuperPeoplePath(
          Uri.parse('/super-admin/requests/applicant-a'),
          'applicant-a',
        ),
        '/super-admin/people',
      );
    },
  );
  testWidgets(
    'zero is rendered only after a successful authorized empty response',
    (tester) async {
      gateway.overviewResponse = Completer<Object?>();
      await open(tester, '/super-admin');
      expect(find.byKey(const Key('super-registered-total')), findsNothing);
      final empty = gateway.overview(districtId);
      empty['registeredHeritageRecords'] = 0;
      empty['pendingSubmissions'] = 0;
      for (final row in empty['rows'] as List) {
        row['registeredHeritageRecords'] = 0;
        row['pendingSubmissions'] = 0;
      }
      gateway.overviewResponse!.complete(empty);
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<Text>(find.byKey(const Key('super-registered-total')))
            .data,
        '0',
      );
      expect(
        tester.widget<Text>(find.byKey(const Key('super-pending-total'))).data,
        '0',
      );
      expect(
        find.byWidgetPredicate((w) => w.key.toString().contains('super-bar-')),
        findsNWidgets(4),
      );
    },
  );
  testWidgets(
    'location loading failure is clear and retry keeps the overview usable',
    (tester) async {
      gateway.failLocations = true;
      await open(tester, '/super-admin');
      expect(find.byKey(const Key('home-locations-error')), findsOneWidget);
      expect(find.byType(SuperAreaChart), findsNothing);
      gateway.failLocations = false;
      await click(tester, find.byKey(const Key('home-locations-retry')));
      expect(find.byType(SuperAreaChart), findsOneWidget);
    },
  );
  testWidgets('a failed People read is not reported as an empty directory', (
    tester,
  ) async {
    gateway.peopleError = StateError('Synthetic directory failure');
    await open(tester, '/super-admin/people');
    expect(
      find.text('No registered people match these filters.'),
      findsNothing,
    );
    expect(find.text('citizen1@example.test'), findsNothing);
    gateway.peopleError = null;
    await click(tester, find.text('Try again').last);
    expect(find.text('citizen1@example.test'), findsOneWidget);
  });
  testWidgets(
    'ineligible people are visible but cannot submit an access change',
    (tester) async {
      gateway.peopleRows.first['eligibleForAdminAccess'] = false;
      await open(tester, superPersonPath(selectedPersonId));
      expect(
        find.text('This account is not eligible for Admin assignment.'),
        findsOneWidget,
      );
      final save = find.byKey(const Key('super-review-access'));
      expect(tester.widget<TextButton>(save).onPressed, isNull);
      expect(gateway.assignmentWrites, 0);
    },
  );
  testWidgets(
    'revoked server access prevents a confirmed grant even if the UI role was Super Admin',
    (tester) async {
      await open(tester, superPersonPath(selectedPersonId));
      await grant(tester);
      gateway.denySuper = true;
      await click(tester, find.byKey(const Key('super-confirm-access')));
      expect(gateway.assignmentWrites, 0);
      expect(
        find.text('Verified, active Super Admin access is required.'),
        findsOneWidget,
      );
    },
  );

  for (final language in ['en', 'bn']) {
    testWidgets(
      'single Upazila and confirmation $language reviewed snapshots',
      (tester) async {
        await open(tester, '/super-admin', language: language);
        await district(tester, language: language);
        await choose(
          tester,
          'upazila',
          language == 'en' ? 'Jaintiapur' : 'জৈন্তাপুর',
        );
        await tester.drag(
          find.byKey(const Key('super-scroll')),
          const Offset(0, -50000),
        );
        await settleGoldenScreen(tester, catalog);
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/phase4_upazila_$language.png'),
        );
        appRouter.go(superPersonPath(selectedPersonId));
        await tester.pumpAndSettle();
        await grant(tester, language: language);
        await settleGoldenScreen(tester, catalog);
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/phase4_confirmation_$language.png'),
        );
      },
    );
    for (final route in [
      '/super-admin/requests',
      '/super-admin/administrators',
      '/super-admin/requests/applicant-a',
      '/super-admin/administrators/$selectedPersonId?source=old',
    ]) {
      testWidgets('$language retired $route lands on People', (tester) async {
        await open(tester, route, language: language, opening: true);
        await tester.tap(find.byKey(Key('choose-$language')));
        await tester.pumpAndSettle();
        expect(
          appRouter.routeInformationProvider.value.uri.path,
          '/super-admin/people',
        );
        if (route.contains(selectedPersonId)) {
          expect(
            appRouter
                .routeInformationProvider
                .value
                .uri
                .queryParameters['person'],
            selectedPersonId,
          );
        }
        expect(find.byKey(const Key('access-preview')), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }
  }
  for (final role in ['SIGNED_OUT', 'USER', 'ADMIN']) {
    for (final route in ['/super-admin', '/super-admin/people']) {
      testWidgets('$role cannot load $route data', (tester) async {
        if (role == 'SIGNED_OUT') {
          gateway.userId = null;
        } else {
          gateway.role = role;
        }
        await open(tester, route);
        expect(
          gateway.calls.where((c) => c.$1.contains('super_admin')),
          isEmpty,
        );
        expect(find.byType(SuperAreaChart), findsNothing);
        expect(
          find.byKey(const Key('super-select-$selectedPersonId')),
          findsNothing,
        );
      });
    }
  }
  testWidgets('signed-out canonical deep link survives sign-in return URL', (
    tester,
  ) async {
    gateway.userId = null;
    final route = superPersonPath(selectedPersonId);
    await open(tester, route);
    await click(tester, find.text('Sign In').last);
    expect(
      appRouter.routeInformationProvider.value.uri.queryParameters['next'],
      route,
    );
  });
  for (final language in ['en', 'bn']) {
    testWidgets(
      'district has paired bars per Upazila and single selection has exact totals $language',
      (tester) async {
        await open(tester, '/super-admin', language: language);
        expect(find.byType(SuperAreaChart), findsOneWidget);
        expect(
          gateway.calls
              .where((call) => call.$1 == 'read_super_admin_overview')
              .map((call) => call.$2),
          [
            {'p_location_id': districtId},
          ],
        );
        expect(
          find.byWidgetPredicate(
            (w) => w.key.toString().contains('super-bar-'),
          ),
          findsNWidgets(4),
        );
        expect(
          tester
              .widget<Text>(find.byKey(const Key('super-pending-total')))
              .data,
          language == 'en' ? '14' : '১৪',
        );
        await choose(
          tester,
          'upazila',
          language == 'en' ? 'Jaintiapur' : 'জৈন্তাপুর',
        );
        expect(
          find.byWidgetPredicate(
            (w) => w.key.toString().contains('super-bar-'),
          ),
          findsNWidgets(2),
        );
        expect(
          tester
              .widget<Text>(find.byKey(const Key('super-pending-total')))
              .data,
          language == 'en' ? '12' : '১২',
        );
        expect(
          gateway.calls
              .lastWhere((c) => c.$1 == 'read_super_admin_overview')
              .$2,
          {'p_location_id': upazilaId},
        );
      },
    );
  }
  testWidgets('loading/error never invent zero; explicit retry shows totals', (
    tester,
  ) async {
    gateway.overviewResponse = Completer<Object?>();
    await open(tester, '/super-admin');
    expect(find.text('Loading area totals…'), findsOneWidget);
    expect(find.byType(SuperAreaChart), findsNothing);
    gateway.overviewResponse!.completeError(
      StateError('Synthetic service failure'),
    );
    await tester.pumpAndSettle();
    expect(find.byType(SuperAreaChart), findsNothing);
    expect(find.textContaining('No zero has been assumed'), findsOneWidget);
    final refresh = find.widgetWithText(AdminButton, 'Refresh totals');
    expect(tester.widget<AdminButton>(refresh).primary, isTrue);
    expect(
      find.descendant(
        of: refresh,
        matching: find.byWidgetPredicate(
          (widget) => widget is ReferenceIcon && widget.name == 'refresh',
        ),
      ),
      findsOneWidget,
    );
    gateway.overviewResponse = null;
    await click(tester, find.text('Refresh totals').last);
    expect(find.byType(SuperAreaChart), findsOneWidget);
  });
  testWidgets(
    'backend Super Admin denial does not expose personal data or a zero chart',
    (tester) async {
      gateway.denySuper = true;
      await open(tester, '/super-admin');
      expect(find.byType(SuperAreaChart), findsNothing);
      appRouter.go('/super-admin/people');
      await tester.pumpAndSettle();
      expect(find.text('citizen1@example.test'), findsNothing);
      expect(
        find.text('No registered people match these filters.'),
        findsNothing,
      );
    },
  );
  testWidgets(
    'People uses real server pages, search and Area not set; returning keeps filters',
    (tester) async {
      await open(tester, '/super-admin/people');
      expect(find.text('citizen1@example.test'), findsOneWidget);
      expect(find.text('citizen11@example.test'), findsNothing);
      final previous = find.byKey(const Key('super-people-previous'));
      final next = find.byKey(const Key('super-people-next'));
      expect(previous, findsNothing);
      final nextPosition = tester.getCenter(next);
      expect(
        find.descendant(
          of: next,
          matching: find.byWidgetPredicate(
            (widget) => widget is ReferenceIcon && widget.name == 'arrow-right',
          ),
        ),
        findsOneWidget,
      );
      await click(tester, next);
      expect(find.text('citizen11@example.test'), findsOneWidget);
      expect(gateway.calls.last.$2['p_after_id'], isNotNull);
      expect(next, findsNothing);
      expect(tester.getCenter(previous).dx, lessThan(nextPosition.dx));
      expect(
        find.descendant(
          of: previous,
          matching: find.byWidgetPredicate(
            (widget) => widget is ReferenceIcon && widget.name == 'arrow-left',
          ),
        ),
        findsOneWidget,
      );
      await tester.enterText(
        find.byKey(const Key('super-people-search')),
        'citizen1@',
      );
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
      expect(gateway.calls.last.$2['p_search'], 'citizen1@');
      expect(gateway.calls.last.$2['p_after_id'], isNull);
      expect(find.text('citizen11@example.test'), findsNothing);
      await click(
        tester,
        find.byKey(const Key('super-select-$selectedPersonId')),
      );
      expect(find.byType(HomeAreaPicker), findsOneWidget);
      expect(
        tester.widget<HomeAreaPicker>(find.byType(HomeAreaPicker)).value,
        isNull,
      ); // Never inherit home or permissions.
      await click(tester, find.byKey(const Key('super-people-back')));
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('super-people-search')))
            .controller!
            .text,
        'citizen1@',
      );
      await tester.enterText(find.byKey(const Key('super-people-search')), '');
      await click(tester, find.byKey(const Key('super-home-filter')));
      await tester.tap(find.text('Area not set').last);
      await tester.pumpAndSettle();
      expect(gateway.calls.last.$2['p_area_not_set'], isTrue);
      expect(find.text('citizen1@example.test'), findsNothing);
    },
  );
  testWidgets('home-area filter uses the enabled picker and server ID', (
    tester,
  ) async {
    await open(tester, '/super-admin/people');
    await click(tester, find.byKey(const Key('super-home-filter')));
    await tester.tap(find.text('Choose home Upazila').last);
    await tester.pumpAndSettle();
    await district(tester);
    await choose(tester, 'upazila', 'Jaintiapur');
    expect(gateway.calls.last.$2['p_home_upazila_id'], upazilaId);
    expect(find.text('citizen1@example.test'), findsOneWidget);
    expect(find.text('citizen2@example.test'), findsNothing);
  });
  for (final language in ['en', 'bn']) {
    testWidgets(
      'grant, update, suspend require explicit scope/permission/reason/confirmation $language',
      (tester) async {
        await open(
          tester,
          superPersonPath(selectedPersonId),
          language: language,
        );
        await click(tester, find.byKey(const Key('super-review-access')));
        expect(find.byType(AlertDialog), findsNothing);
        expect(gateway.assignmentWrites, 0);
        await grant(tester, language: language);
        expect(find.byType(AlertDialog), findsOneWidget);
        expect(gateway.assignmentWrites, 0);
        Navigator.of(tester.element(find.byType(AlertDialog))).pop(false);
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<TextField>(
                find.byKey(const Key('super-assignment-reason')),
              )
              .controller!
              .text,
          'Explicit local appointment বাংলা',
        );
        await click(tester, find.byKey(const Key('super-review-access')));
        await click(tester, find.byKey(const Key('super-confirm-access')));
        expect(gateway.assignmentWrites, 1);
        expect(
          (gateway.peopleRows.first['homeUpazila'] as Map)['id'],
          upazilaId,
        );
        expect(
          (gateway.peopleRows.first['grants'] as List).single['locationId'],
          districtId,
        );
        expect(
          (gateway.peopleRows.first['grants'] as List).single['permissions'],
          ['contributions.review', 'records.maintain'],
        );
        await reason(tester, 'Renew the area assignment');
        await click(tester, find.byKey(const Key('super-review-access')));
        await click(tester, find.byKey(const Key('super-confirm-access')));
        expect(gateway.assignmentWrites, 2);
        final status = find.byWidgetPredicate(
          (w) =>
              w is DropdownButtonFormField<String> &&
              w.key.toString().contains('super-grant-status'),
        );
        await click(tester, status);
        await tester.tap(
          find.text(language == 'en' ? 'Suspended' : 'স্থগিত').last,
        );
        await tester.pumpAndSettle();
        await reason(tester, 'Suspend this area grant');
        await click(tester, find.byKey(const Key('super-review-access')));
        await click(tester, find.byKey(const Key('super-confirm-access')));
        expect(gateway.assignmentWrites, 3);
        expect(
          (gateway.peopleRows.first['grants'] as List).single['status'],
          'SUSPENDED',
        );
        expect(gateway.peopleRows.first['status'], 'ACTIVE');
        expect(gateway.accessAudit, hasLength(3));
      },
    );
  }
  testWidgets(
    'uncertain assignment retries exact request without duplicate audit or lost Bangla reason',
    (tester) async {
      final container = await open(tester, superPersonPath(selectedPersonId));
      gateway.loseResponseOn = 'assign_admin_area';
      await grant(tester);
      await click(tester, find.byKey(const Key('super-confirm-access')));
      final sent = gateway.calls
          .lastWhere((c) => c.$1 == 'assign_admin_area')
          .$2;
      expect(gateway.assignmentWrites, 1);
      container.read(localeProvider.notifier).choose('bn');
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('super-assignment-reason')))
            .controller!
            .text,
        'Explicit local appointment বাংলা',
      );
      container.read(localeProvider.notifier).choose('en');
      await tester.pumpAndSettle();
      await click(tester, find.text('Retry same access change').last);
      expect(gateway.assignmentWrites, 1);
      expect(gateway.accessAudit, hasLength(1));
      expect(
        gateway.calls.lastWhere((c) => c.$1 == 'assign_admin_area').$2,
        sent,
      );
    },
  );
  testWidgets(
    'stale assignment keeps proposal until explicit reload/reconfirmation',
    (tester) async {
      await open(tester, superPersonPath(selectedPersonId));
      await grant(tester);
      gateway.peopleRows.first['version'] = 2;
      await click(tester, find.byKey(const Key('super-confirm-access')));
      expect(gateway.assignmentWrites, 0);
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('super-assignment-reason')))
            .controller!
            .text,
        'Explicit local appointment বাংলা',
      );
      await click(tester, find.text('Reload person').last);
      await click(tester, find.byKey(const Key('super-review-access')));
      await click(tester, find.byKey(const Key('super-confirm-access')));
      expect(gateway.assignmentWrites, 1);
      expect(
        gateway.calls
            .lastWhere((c) => c.$1 == 'assign_admin_area')
            .$2['p_version'],
        2,
      );
    },
  );
  testWidgets('sign-out closes confirmation and cannot send access changes', (
    tester,
  ) async {
    await open(tester, superPersonPath(selectedPersonId));
    await grant(tester);
    await accounts.signOut();
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byKey(const Key('super-assignment-reason')), findsNothing);
    expect(gateway.assignmentWrites, 0);
  });

  for (final language in ['en', 'bn']) {
    testWidgets('Super Admin $language navigation links work directly', (
      tester,
    ) async {
      await open(tester, '/super-admin', language: language, width: 320);
      final overview = find.byKey(const Key('super-nav-/super-admin'));
      final people = find.byKey(const Key('super-nav-/super-admin/people'));
      expect(find.byKey(const Key('super-menu')), findsNothing);
      expect(overview.hitTestable(), findsOneWidget);
      expect(people.hitTestable(), findsOneWidget);
      await click(tester, people);
      expect(
        appRouter.routeInformationProvider.value.uri.path,
        '/super-admin/people',
      );
      expect(find.byKey(const Key('super-menu')), findsNothing);
      await click(tester, overview);
      expect(appRouter.routeInformationProvider.value.uri.path, '/super-admin');
    });

    for (final entry in {
      'overview': '/super-admin',
      'people': '/super-admin/people',
      'person': superPersonPath(selectedPersonId),
    }.entries) {
      testWidgets('${entry.key} $language reviewed Phase 4 golden', (
        tester,
      ) async {
        await open(tester, entry.value, language: language);
        await settleGoldenScreen(tester, catalog);
        final scroll = tester.state<ScrollableState>(
          find
              .descendant(
                of: find.byKey(const Key('super-scroll')),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        for (final stage in {'top': 0.0, 'middle': .5, 'bottom': 1.0}.entries) {
          scroll.position.jumpTo(scroll.position.maxScrollExtent * stage.value);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile(
              'goldens/phase4_${entry.key}_${language}_${stage.key}.png',
            ),
          );
        }
      });
      for (final width in [320.0, 540.0, 820.0, 1280.0]) {
        for (final scale in [1.3, 2.0]) {
          testWidgets(
            '${entry.key} $language width $width scale $scale keyboard safe',
            (tester) async {
              await open(
                tester,
                entry.value,
                language: language,
                width: width,
                scale: scale,
              );
              if (entry.key == 'person') {
                tester.view.viewInsets = const FakeViewPadding(bottom: 300);
                addTearDown(tester.view.resetViewInsets);
                await reason(tester, 'Large text বাংলা reason');
              }
              await tester.drag(
                find.byKey(const Key('super-scroll')),
                const Offset(0, -50000),
              );
              await tester.pumpAndSettle();
              expect(tester.takeException(), isNull);
              expect(find.byType(Scaffold), findsOneWidget);
            },
          );
        }
      }
    }
  }
}
