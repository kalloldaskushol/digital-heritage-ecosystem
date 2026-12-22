import 'package:digital_heritage_app/app.dart';
import 'package:digital_heritage_app/data/account_repository.dart';
import 'package:digital_heritage_app/data/contribution_repository.dart';
import 'package:digital_heritage_app/data/heritage_repository.dart';
import 'package:digital_heritage_app/data/models.dart';
import 'package:digital_heritage_app/data/providers.dart';
import 'package:digital_heritage_app/l10n/heritage_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'admin_consolidation_test_support.dart';
import 'connected_record_test_support.dart';
import 'connected_review_test_support.dart';
import 'golden_test_support.dart';

class _Locale extends LocaleController {
  _Locale(this.code);
  final String code;
  @override
  Locale? build() => Locale(code);
}

void main() {
  late HeritageCatalog catalog;
  late WorkspaceTestGateway gateway;
  late ReviewTestAccounts accounts;
  setUpAll(() async {
    await loadGoldenFonts();
    catalog = await FixtureHeritageRepository().loadCatalog();
  });
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    gateway = WorkspaceTestGateway();
    accounts = ReviewTestAccounts(gateway);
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
          localeProvider.overrideWith(() => _Locale(language)),
          catalogProvider.overrideWith((ref) => catalog),
          accountRepositoryProvider.overrideWithValue(accounts),
          contributionGatewayProvider.overrideWithValue(gateway),
        ],
        child: const DigitalHeritageApp(),
      ),
    );
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(
      tester.element(find.byType(DigitalHeritageApp)),
    );
  }

  Future<void> click(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  final scopeCard = find.byKey(const Key('admin-geographic-scope'));
  Finder scopeText(String text) =>
      find.descendant(of: scopeCard, matching: find.text(text));

  testWidgets('Geographic Scope displays assigned areas in both languages', (
    tester,
  ) async {
    gateway.assignedAreas.add({
      'id': '20000000-0000-4000-8000-000000000004',
      'nameEn': 'Sreemangal',
      'nameBn': 'শ্রীমঙ্গল',
    });
    final container = await open(tester, '/admin', width: 320, scale: 2);
    await tester.ensureVisible(scopeCard);
    await tester.pumpAndSettle();
    expect(scopeText('Sylhet Sadar'), findsOneWidget);
    expect(scopeText('Sreemangal'), findsOneWidget);
    container.read(localeProvider.notifier).choose('bn');
    await tester.pumpAndSettle();
    expect(scopeText('সিলেট সদর'), findsOneWidget);
    expect(scopeText('শ্রীমঙ্গল'), findsOneWidget);
    expect(
      gateway.calls.where((call) => call.$1 == 'read_admin_geographic_scope'),
      hasLength(1),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Geographic Scope can retry and show no assigned areas', (
    tester,
  ) async {
    gateway.scopeUnavailable = true;
    gateway.assignedAreas = [];
    await open(tester, '/admin');
    expect(scopeText('Assigned areas could not be loaded.'), findsOneWidget);
    expect(scopeText('No Admin areas assigned'), findsNothing);
    gateway.scopeUnavailable = false;
    await click(tester, scopeText('Refresh assigned areas'));
    expect(scopeText('No Admin areas assigned'), findsOneWidget);
  });

  testWidgets('Geographic Scope shows all pilot areas for Super Admin', (
    tester,
  ) async {
    gateway.role = 'SUPER_ADMIN';
    await open(tester, '/admin');
    expect(scopeText('All pilot areas'), findsOneWidget);
  });

  testWidgets(
    'combined home keeps page and filters while return refreshes both totals and queue',
    (tester) async {
      await open(tester, '/admin');
      expect(find.byType(Scaffold), findsOneWidget);
      expect(
        tester
            .widget<Text>(find.byKey(const Key('pending-submissions-total')))
            .data,
        '12',
      );
      expect(find.text('Citizen literal title'), findsNWidgets(5));
      await click(tester, find.text('Next').last);
      expect(find.text('Citizen literal title'), findsNWidgets(5));
      await click(tester, find.text('Next').last);
      expect(find.text('Citizen literal title'), findsNWidgets(2));
      expect(find.text('Next'), findsNothing);
      await tester.enterText(
        find.byKey(const Key('live-queue-search')),
        'Citizen',
      );
      await tester.pumpAndSettle();
      final before = gateway.calls
          .where((c) => c.$1 == 'list_review_queue')
          .length;
      await click(tester, find.text('Review Contribution').last);
      expect(
        appRouter.routeInformationProvider.value.uri.path,
        startsWith('/admin/review-queue/'),
      );
      await click(tester, find.text('Back to Review Queue').last);
      expect(appRouter.routeInformationProvider.value.uri.path, '/admin');
      expect(gateway.countRequests, 2);
      expect(
        gateway.calls.where((c) => c.$1 == 'list_review_queue').length,
        before + 1,
      );
      expect(
        gateway.calls
            .lastWhere((c) => c.$1 == 'list_review_queue')
            .$2['p_before_id'],
        isNotNull,
      );
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('live-queue-search')))
            .controller!
            .text,
        'Citizen',
      );
      expect(find.text('Citizen literal title'), findsNWidgets(2));
    },
  );

  testWidgets(
    'review-only Admin sees allowed totals and queue but not private records or editor',
    (tester) async {
      gateway.reviewOnly = true;
      await open(tester, '/admin');
      expect(
        find.byKey(const Key('registered-heritage-total')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('live-queue-search')), findsOneWidget);
      appRouter.go('/admin/heritage-records');
      await tester.pumpAndSettle();
      expect(find.text('No account records on this page'), findsOneWidget);
      for (final suffix in ['', '/edit']) {
        appRouter.go(
          '/admin/heritage-records/$accountRecordId$suffix?version=1',
        );
        await tester.pumpAndSettle();
        expect(
          appRouter.routeInformationProvider.value.uri.path,
          '/admin/heritage-records',
        );
        expect(find.byKey(const Key('account-record-title')), findsNothing);
        expect(find.text('Record revision history'), findsNothing);
        expect(tester.takeException(), isNull);
      }
      expect(gateway.recordWrites, 0);
    },
  );

  testWidgets(
    'legacy revision deep link selects the same record in one screen',
    (tester) async {
      gateway.version = 2;
      await open(
        tester,
        '/admin/heritage-records/$accountRecordId?version=1&return=pilot',
      );
      final uri = appRouter.routeInformationProvider.value.uri;
      expect(uri.path, '/admin/heritage-records');
      expect(uri.queryParameters['record'], accountRecordId);
      expect(uri.queryParameters['version'], '1');
      expect(uri.queryParameters['return'], 'pilot');
      expect(
        gateway.calls
            .lastWhere((c) => c.$1 == 'read_heritage_record')
            .$2['p_version'],
        1,
      );
      expect(find.byType(Scaffold), findsOneWidget);
      expect(find.text('Record revision history'), findsOneWidget);
      expect(find.byKey(const Key('account-record-title')), findsNothing);
    },
  );

  testWidgets(
    'responsive record pane preserves directory search and unsaved bilingual text',
    (tester) async {
      final container = await open(tester, '/admin/heritage-records');
      await tester.enterText(
        find.byKey(const Key('account-record-search')),
        'Citizen',
      );
      await tester.pumpAndSettle();
      await click(tester, find.text('Open Account Record').last);
      await click(tester, find.text('Edit Account Record').last);
      final field = find.byKey(const Key('account-record-title'));
      await tester.ensureVisible(field);
      await tester.enterText(field, 'Literal বাংলা proposal');
      tester.view.physicalSize = const Size(1600, 1000);
      await tester.pumpAndSettle();
      container.read(localeProvider.notifier).choose('bn');
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(field).controller!.text,
        'Literal বাংলা proposal',
      );
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('account-record-search')))
            .controller!
            .text,
        'Citizen',
      );
      expect(gateway.recordWrites, 0);
      expect(tester.takeException(), isNull);
    },
  );

  for (final language in ['en', 'bn']) {
    for (final entry in {
      'dashboard': '/admin',
      'review': '/admin/review-queue/60000000-0000-4000-8000-000000000000',
      'directory': '/admin/heritage-records',
      'record': '/admin/heritage-records?record=$accountRecordId',
      'editor': '/admin/heritage-records?record=$accountRecordId&edit=1',
    }.entries) {
      testWidgets('connected ${entry.key} $language reviewed mobile golden', (
        tester,
      ) async {
        await open(tester, entry.value, language: language);
        await settleGoldenScreen(tester, catalog);
        await tester.runAsync(() => vg.waitForPendingDecodes());
        await tester.pumpAndSettle();
        expect(find.byType(Scaffold), findsOneWidget);
        expect(tester.takeException(), isNull);
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/phase3_${entry.key}_${language}_top.png'),
        );
        final scroll = tester.state<ScrollableState>(
          find
              .descendant(
                of: find.byKey(const Key('admin-scroll')),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        scroll.position.jumpTo(scroll.position.maxScrollExtent);
        await tester.pumpAndSettle();
        await tester.runAsync(() => vg.waitForPendingDecodes());
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile(
            'goldens/phase3_${entry.key}_${language}_bottom.png',
          ),
        );
      });
      for (final width in [320.0, 540.0, 820.0, 1280.0]) {
        testWidgets(
          'connected ${entry.key} $language $width at 200% no clipping',
          (tester) async {
            await open(
              tester,
              entry.value,
              language: language,
              width: width,
              scale: 2,
            );
            expect(tester.takeException(), isNull);
            await tester.drag(
              find.byKey(const Key('admin-scroll')),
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
