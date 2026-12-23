import 'dart:convert';
import 'package:digital_heritage_app/app.dart';
import 'package:digital_heritage_app/data/account_repository.dart';
import 'package:digital_heritage_app/data/admin_records.dart';
import 'package:digital_heritage_app/data/contribution_repository.dart';
import 'package:digital_heritage_app/data/heritage_repository.dart';
import 'package:digital_heritage_app/data/models.dart';
import 'package:digital_heritage_app/data/providers.dart';
import 'package:digital_heritage_app/features/admin/connected_record_widgets.dart';
import 'package:digital_heritage_app/l10n/heritage_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'connected_record_test_support.dart';
import 'connected_review_test_support.dart';
import 'localized_test_support.dart';

void main() {
  late HeritageCatalog catalog;
  late AdminRecordsCatalog demoCatalog;
  late RecordTestGateway gateway;
  late ReviewTestAccounts accounts;
  setUpAll(() async {
    catalog = await FixtureHeritageRepository().loadCatalog();
    demoCatalog = await FixtureAdminRecordsRepository().load();
  });
  setUp(() {
    gateway = RecordTestGateway();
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
          englishLocaleOverride,
          catalogProvider.overrideWith((ref) => catalog),
          adminRecordsProvider.overrideWith((ref) => demoCatalog),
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

  Future<void> click(WidgetTester tester, String text) async {
    final finder = find.text(text).last;
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, String key, String value) async {
    final finder = find.byKey(Key(key));
    await tester.ensureVisible(finder);
    await tester.enterText(finder, value);
    await tester.pumpAndSettle();
  }

  String value(WidgetTester tester, String key) =>
      tester.widget<TextField>(find.byKey(Key(key))).controller!.text;
  Future<void> proposal(WidgetTester tester) async {
    await type(tester, 'account-record-title', 'Editor literal বাংলা proposal');
    await type(tester, 'account-record-note', 'Documented private correction');
  }

  testWidgets(
    'signed-out record deep link preserves version/query through sign-in',
    (tester) async {
      gateway.userId = null;
      final route = accountRecordPath(accountRecordId, version: 1);
      await open(tester, route);
      expect(find.text('Sign in to manage records'), findsOneWidget);
      expect(gateway.calls, isEmpty);
      await click(tester, 'Sign In');
      expect(
        appRouter.routeInformationProvider.value.uri.queryParameters['next'],
        route,
      );
    },
  );
  testWidgets('citizens cannot load account records or editing forms', (
    tester,
  ) async {
    gateway.role = 'USER';
    await open(tester, accountRecordPath(accountRecordId, editing: true));
    expect(find.text('Record maintenance access required'), findsOneWidget);
    expect(gateway.calls, isEmpty);
    expect(find.byKey(const Key('account-record-title')), findsNothing);
  });
  testWidgets(
    'no maintenance grant yields empty live records, never demo data',
    (tester) async {
      gateway.denyRead = true;
      await open(tester, accountRecordsPath);
      expect(find.text('No account records on this page'), findsOneWidget);
      expect(find.text('Prithimpasha Zamindar Bari'), findsNothing);
      expect(find.text('Demo Records'), findsNothing);
    },
  );
  testWidgets('directory shows five records with only usable page arrows', (
    tester,
  ) async {
    gateway.recordRows = [
      for (var i = 1; i <= 11; i++)
        {
          ...gateway.summary,
          'id': '40000000-0000-4000-8000-${i.toString().padLeft(12, '0')}',
          'title': 'Registry record $i',
        },
    ];
    await open(tester, accountRecordsPath);
    final previous = find.text('Previous');
    final next = find.text('Next');
    expect(previous, findsNothing);
    expect(next, findsOneWidget);
    expect(find.text('Registry record 5'), findsOneWidget);
    expect(find.text('Registry record 6'), findsNothing);
    await click(tester, 'Next');
    expect(find.text('Registry record 10'), findsOneWidget);
    expect(tester.getCenter(previous).dx, lessThan(tester.getCenter(next).dx));
    expect(
      tester.getCenter(previous).dy,
      closeTo(tester.getCenter(next).dy, 1),
    );
    await click(tester, 'Next');
    expect(find.text('Registry record 11'), findsOneWidget);
    expect(next, findsNothing);
    await click(tester, 'Previous');
    expect(find.text('Registry record 6'), findsOneWidget);
  });
  testWidgets('registered catalog entry opens with its own source and editor', (
    tester,
  ) async {
    gateway.catalogImported = true;
    await open(tester, accountRecordsPath);
    expect(find.text('Registered in the app'), findsOneWidget);
    await click(tester, 'Open Account Record');
    expect(find.text('Original catalog entry'), findsOneWidget);
    expect(find.text('Original approved submission snapshot'), findsNothing);
    await click(tester, 'Edit Account Record');
    expect(value(tester, 'account-record-title'), 'Citizen literal title');
  });
  testWidgets(
    'retired demo flags open the protected live directory, never samples',
    (tester) async {
      await open(tester, '/admin/heritage-records?source=demo');
      expect(
        appRouter.routeInformationProvider.value.uri.queryParameters
            .containsKey('source'),
        false,
      );
      expect(find.text('Prithimpasha Zamindar Bari'), findsNothing);
      expect(
        gateway.calls.any((call) => call.$1 == 'list_heritage_records'),
        isTrue,
      );
      expect(find.text('Citizen literal title'), findsOneWidget);
    },
  );
  testWidgets(
    'bilingual directory search/pillar filters survive locale changes',
    (tester) async {
      gateway.editorial['titleBangla'] = 'প্রাচীন মেনহির';
      final container = await open(tester, accountRecordsPath);
      await type(tester, 'account-record-search', 'প্রাচীন');
      expect(find.text('Citizen literal title'), findsOneWidget);
      container.read(localeProvider.notifier).choose('bn');
      await tester.pumpAndSettle();
      expect(value(tester, 'account-record-search'), 'প্রাচীন');
      expect(find.text('প্রাচীন মেনহির'), findsOneWidget);
      expect(find.text('Citizen literal title'), findsNothing);
      container.read(localeProvider.notifier).choose('en');
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const Key('account-record-pillar')),
      );
      await tester.tap(find.byKey(const Key('account-record-pillar')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Food').last);
      await tester.pumpAndSettle();
      expect(find.text('No account records on this page'), findsOneWidget);
      expect(value(tester, 'account-record-search'), 'প্রাচীন');
    },
  );
  testWidgets(
    'directory opens private record, original snapshot, history and back preserves search',
    (tester) async {
      await open(tester, accountRecordsPath);
      await type(tester, 'account-record-search', 'Citizen');
      await click(tester, 'Open Account Record');
      expect(find.text('Not Published'), findsOneWidget);
      expect(find.text('Source Review Pending'), findsOneWidget);
      expect(find.text('Record revision history'), findsOneWidget);
      await click(tester, 'Original approved submission snapshot');
      expect(
        find.text(
          'Record edits do not change the citizen’s submitted evidence or the original approval.',
        ),
        findsOneWidget,
      );
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(value(tester, 'account-record-search'), 'Citizen');
    },
  );
  testWidgets(
    'required fields and change note stop invalid saves before confirmation',
    (tester) async {
      await open(tester, accountRecordPath(accountRecordId, editing: true));
      await type(tester, 'account-record-title', 'Changed');
      await click(tester, 'Review and Save Changes');
      expect(find.byType(AlertDialog), findsNothing);
      expect(
        find.text(recordFeedback(const ContributionFailure('INVALID_INPUT'))),
        findsOneWidget,
      );
      await type(tester, 'account-record-note', 'Reason');
      await type(tester, 'account-record-description', '');
      await click(tester, 'Review and Save Changes');
      expect(gateway.recordWrites, 0);
      expect(find.byType(AlertDialog), findsNothing);
    },
  );
  testWidgets(
    'confirmation previews exact changed text; cancel and locale changes keep proposals',
    (tester) async {
      final container = await open(
        tester,
        accountRecordPath(accountRecordId, editing: true),
      );
      await proposal(tester);
      await click(tester, 'Review and Save Changes');
      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Editor literal বাংলা proposal'),
        ),
        findsOneWidget,
      );
      await click(tester, 'Keep editing');
      expect(gateway.recordWrites, 0);
      container.read(localeProvider.notifier).choose('bn');
      await tester.pumpAndSettle();
      expect(
        value(tester, 'account-record-title'),
        'Editor literal বাংলা proposal',
      );
      expect(
        value(tester, 'account-record-note'),
        'Documented private correction',
      );
    },
  );
  testWidgets(
    'explicit confirmed save creates a private revision and does not publish',
    (tester) async {
      await open(tester, accountRecordPath(accountRecordId, editing: true));
      await proposal(tester);
      await click(tester, 'Review and Save Changes');
      expect(gateway.recordWrites, 0);
      await click(tester, 'Confirm Record Save');
      expect(gateway.recordWrites, 1);
      expect(gateway.version, 2);
      expect(value(tester, 'account-record-note'), '');
      expect(
        value(tester, 'account-record-title'),
        'Editor literal বাংলা proposal',
      );
      expect(find.text('Not Published'), findsOneWidget);
      expect(find.text('Publish Record'), findsNothing);
      expect(find.text('Verify Record'), findsNothing);
      expect(
        gateway.calls.where((c) => c.$1 == 'list_heritage_records'),
        hasLength(2),
      );
      await tester.ensureVisible(
        find.byKey(const Key('view-record-revision-1')),
      );
      await tester.tap(find.byKey(const Key('view-record-revision-1')));
      await tester.pumpAndSettle();
      expect(
        appRouter.routeInformationProvider.value.uri.queryParameters['record'],
        accountRecordId,
      );
      expect(
        appRouter.routeInformationProvider.value.uri.queryParameters['version'],
        '1',
      );
      expect(find.byKey(const Key('account-record-title')), findsNothing);
      await tester.ensureVisible(find.byKey(const Key('records-directory')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('records-directory')));
      await tester.pumpAndSettle();
      expect(
        appRouter.routeInformationProvider.value.uri.queryParameters['record'],
        isNull,
      );
      expect(find.text('Citizen literal title'), findsNothing);
      expect(find.textContaining('proposal'), findsOneWidget);
      expect(gateway.recordWrites, 1);
    },
  );
  testWidgets(
    'version conflict retains text and requires comparison before a new save',
    (tester) async {
      await open(tester, accountRecordPath(accountRecordId, editing: true));
      await proposal(tester);
      gateway.version = 2;
      gateway.content = {...gateway.content, 'title': 'Latest saved elsewhere'};
      await click(tester, 'Review and Save Changes');
      await click(tester, 'Confirm Record Save');
      expect(gateway.recordWrites, 0);
      expect(
        value(tester, 'account-record-title'),
        'Editor literal বাংলা proposal',
      );
      expect(
        tester
            .widget<TextButton>(find.byKey(const Key('account-record-save')))
            .onPressed,
        isNull,
      );
      await click(tester, 'Reload latest record');
      expect(find.text('Latest saved elsewhere'), findsWidgets);
      expect(
        value(tester, 'account-record-title'),
        'Editor literal বাংলা proposal',
      );
      expect(
        value(tester, 'account-record-note'),
        'Documented private correction',
      );
      expect(
        tester
            .widget<TextButton>(find.byKey(const Key('account-record-save')))
            .onPressed,
        isNotNull,
      );
    },
  );
  testWidgets(
    'uncertain save freezes fields and retries the same command across locale changes',
    (tester) async {
      final container = await open(
        tester,
        accountRecordPath(accountRecordId, editing: true),
      );
      gateway.loseResponseOn = 'update_heritage_record';
      await proposal(tester);
      await click(tester, 'Review and Save Changes');
      await click(tester, 'Confirm Record Save');
      final payload = jsonEncode(
        gateway.calls.lastWhere((v) => v.$1 == 'update_heritage_record').$2,
      );
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('account-record-title')))
            .enabled,
        isFalse,
      );
      container.read(localeProvider.notifier).choose('bn');
      await tester.pumpAndSettle();
      expect(
        value(tester, 'account-record-note'),
        'Documented private correction',
      );
      container.read(localeProvider.notifier).choose('en');
      await tester.pumpAndSettle();
      await click(tester, 'Retry same record save');
      expect(
        jsonEncode(
          gateway.calls.lastWhere((v) => v.$1 == 'update_heritage_record').$2,
        ),
        payload,
      );
      expect(gateway.recordWrites, 1);
      expect(gateway.version, 2);
    },
  );
  testWidgets('revoked permission hides the private form after a denied save', (
    tester,
  ) async {
    await open(tester, accountRecordPath(accountRecordId, editing: true));
    await proposal(tester);
    gateway.denyDecision = true;
    await click(tester, 'Review and Save Changes');
    await click(tester, 'Confirm Record Save');
    expect(find.byKey(const Key('account-record-title')), findsNothing);
    expect(find.text('Editor literal বাংলা proposal'), findsNothing);
    expect(gateway.recordWrites, 0);
  });
  testWidgets('sign-out closes record confirmation and sends no save', (
    tester,
  ) async {
    await open(tester, accountRecordPath(accountRecordId, editing: true));
    await proposal(tester);
    await click(tester, 'Review and Save Changes');
    await accounts.signOut();
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Editor literal বাংলা proposal'), findsNothing);
    expect(find.text('Documented private correction'), findsNothing);
    expect(find.text('Sign in to manage records'), findsOneWidget);
    expect(gateway.recordWrites, 0);
  });
  testWidgets(
    'historical URL is read-only; edit always opens latest and invalid versions make no private read',
    (tester) async {
      gateway.version = 2;
      gateway.content = {...gateway.content, 'title': 'Latest saved title'};
      await open(tester, accountRecordPath(accountRecordId, version: 1));
      expect(find.text('Citizen literal title'), findsWidgets);
      expect(find.byKey(const Key('account-record-title')), findsNothing);
      await click(tester, 'Edit Account Record');
      expect(value(tester, 'account-record-title'), 'Latest saved title');
      gateway.calls.clear();
      appRouter.go('/admin/heritage-records/$accountRecordId?version=-1');
      await tester.pumpAndSettle();
      expect(gateway.calls, isEmpty);
      expect(
        find.text(recordFeedback(const ContributionFailure('NOT_FOUND'))),
        findsOneWidget,
      );
    },
  );
  for (final width in [320.0, 540.0, 820.0, 1280.0]) {
    for (final route in [
      accountRecordsPath,
      accountRecordPath(accountRecordId, editing: true),
    ]) {
      testWidgets('account records bn 200% $width $route stays contained', (
        tester,
      ) async {
        final container = await open(tester, route, width: width, scale: 2);
        container.read(localeProvider.notifier).choose('bn');
        await tester.pumpAndSettle();
        await tester.drag(
          find.byKey(const Key('admin-scroll')),
          const Offset(0, -600),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }
  for (final scale in [1.3, 2.0]) {
    for (final language in ['en', 'bn']) {
      testWidgets(
        'record form, sticky actions and confirmation with keyboard $language $scale',
        (tester) async {
          final container = await open(
            tester,
            accountRecordPath(accountRecordId, editing: true),
            width: 320,
            scale: scale,
          );
          container.read(localeProvider.notifier).choose(language);
          await tester.pumpAndSettle();
          tester.view.viewInsets = const FakeViewPadding(bottom: 290);
          addTearDown(tester.view.resetViewInsets);
          await proposal(tester);
          final save = find.byKey(const Key('account-record-save'));
          expect(tester.getRect(save).bottom, lessThanOrEqualTo(844 - 290));
          await tester.tap(save);
          await tester.pumpAndSettle();
          expect(find.byType(AlertDialog), findsOneWidget);
          expect(tester.takeException(), isNull);
          Navigator.of(tester.element(find.byType(AlertDialog))).pop();
          await tester.pumpAndSettle();
          expect(
            value(tester, 'account-record-title'),
            'Editor literal বাংলা proposal',
          );
          expect(gateway.recordWrites, 0);
        },
      );
    }
  }
}
