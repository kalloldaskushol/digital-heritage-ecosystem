import 'package:digital_heritage_app/app.dart';
import 'package:digital_heritage_app/data/account_repository.dart';
import 'package:digital_heritage_app/data/contribution_repository.dart';
import 'package:digital_heritage_app/data/heritage_repository.dart';
import 'package:digital_heritage_app/data/models.dart';
import 'package:digital_heritage_app/data/providers.dart';
import 'package:digital_heritage_app/features/admin/admin_routes.dart';
import 'package:digital_heritage_app/l10n/heritage_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'admin_consolidation_test_support.dart';
import 'connected_record_test_support.dart';
import 'connected_review_test_support.dart';

class _Locale extends LocaleController {
  _Locale(this.code);
  final String code;
  @override
  Locale? build() => Locale(code);
}

const retiredDestinations = {
  '/admin/verification': '/admin',
  '/admin/verification/prithimpasha-zamindar-bari': '/admin',
  '/admin/verification/unknown': '/admin',
  '/admin/status': '/admin',
  '/admin/status/prithimpasha-zamindar-bari/publication': '/admin',
  '/admin/tags': '/admin',
  '/admin/tags/historic-estates': '/admin',
  '/admin/activity-audit': '/admin',
  '/admin/activity-audit/record-edit': '/admin',
  '/admin/media-library': '/admin',
  '/admin/media-library/jaintapurMegaliths': '/admin',
  '/admin/review-queue?preview=samples': '/admin',
  '/admin/review-queue/example-place': '/admin',
  '/admin/review-queue/example-food': '/admin',
  '/admin/review-queue/example-culture': '/admin',
  '/admin?preview=samples': '/admin',
  '/admin?source=demo': '/admin',
  '/admin/heritage-records?source=demo': '/admin/heritage-records',
  '/admin/heritage-records?source=demo&record=example&edit=1':
      '/admin/heritage-records',
  '/admin/heritage-records/prithimpasha-zamindar-bari':
      '/admin/heritage-records',
  '/admin/heritage-records/prithimpasha-zamindar-bari/edit':
      '/admin/heritage-records',
};
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late HeritageCatalog catalog;
  late WorkspaceTestGateway gateway;
  late ReviewTestAccounts accounts;
  setUpAll(() async {
    catalog = await FixtureHeritageRepository().loadCatalog();
  });
  setUp(() {
    gateway = WorkspaceTestGateway();
    accounts = ReviewTestAccounts(gateway);
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });
  tearDown(() async {
    appRouter.go('/');
    await accounts.events.close();
  });
  Future<void> open(
    WidgetTester tester,
    String route,
    String code, {
    bool connected = false,
  }) async {
    appRouter.go(route);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localeProvider.overrideWith(() => _Locale(code)),
          catalogProvider.overrideWith((ref) => catalog),
          if (connected) accountRepositoryProvider.overrideWithValue(accounts),
          if (connected) contributionGatewayProvider.overrideWithValue(gateway),
        ],
        child: const DigitalHeritageApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  test(
    'retired queue removes sample selectors but preserves filters and fragment',
    () {
      expect(
        legacyQueueDestination(
          Uri.parse('/admin/review-queue?area=x&preview=samples#queue'),
        ),
        '/admin?area=x#queue',
      );
    },
  );
  test(
    'live record redirects preserve identity, revision and unrelated parameters',
    () {
      final target = Uri.parse(
        legacyRecordDestination(
          Uri.parse(
            '/admin/heritage-records/$accountRecordId?version=2&area=x&source=demo#history',
          ),
          accountRecordId,
        ),
      );
      expect(target.path, heritageRecordsWorkspacePath);
      expect(target.queryParameters, {
        'version': '2',
        'area': 'x',
        'record': accountRecordId,
      });
      expect(target.fragment, 'history');
      expect(RecordSelection.fromUri(target).version, 2);
      expect(
        recordsDirectoryPath(target),
        '/admin/heritage-records?area=x#history',
      );
    },
  );
  test('legacy editor opens latest and slugs cannot select a fake record', () {
    final live = Uri.parse(
      legacyRecordDestination(
        Uri.parse(
          '/admin/heritage-records/$accountRecordId/edit?version=1&source=demo',
        ),
        accountRecordId,
        editing: true,
      ),
    );
    expect(live.queryParameters, {'record': accountRecordId, 'edit': '1'});
    expect(RecordSelection.fromUri(live).version, isNull);
    final retired = legacyRecordDestination(
      Uri.parse(
        '/admin/heritage-records/prithimpasha-zamindar-bari/edit?version=1&area=x#record',
      ),
      'prithimpasha-zamindar-bari',
      editing: true,
    );
    expect(retired, '/admin/heritage-records?area=x#record');
  });
  for (final version in ['0', '-1', 'x', '01', '9999999999']) {
    test(
      'invalid revision $version cannot silently select latest',
      () => expect(
        RecordSelection.fromUri(
          Uri.parse(
            '/admin/heritage-records?record=$accountRecordId&version=$version',
          ),
        ).invalidVersion,
        isTrue,
      ),
    );
  }
  for (final code in ['en', 'bn']) {
    for (final connected in [false, true]) {
      testWidgets(
        'retired links $code connected=$connected use protected live screens',
        (tester) async {
          await open(tester, '/admin', code, connected: connected);
          for (final entry in retiredDestinations.entries) {
            appRouter.go(entry.key);
            await tester.pumpAndSettle();
            final uri = appRouter.routeInformationProvider.value.uri;
            expect(uri.path, entry.value, reason: entry.key);
            expect(uri.queryParameters, isNot(contains('preview')));
            expect(uri.queryParameters, isNot(contains('source')));
            for (final key in [
              'workflow-preview',
              'tag-new',
              'record-preview',
              'queue-show-samples',
              'review-confirm',
              'record-field-title',
            ]) {
              expect(find.byKey(Key(key)), findsNothing, reason: entry.key);
            }
            expect(find.text('Prithimpasha Zamindar Bari'), findsNothing);
            expect(tester.takeException(), isNull);
          }
          expect(
            gateway.calls.where(
              (call) => [
                'transition_submission',
                'update_heritage_record',
              ].contains(call.$1),
            ),
            isEmpty,
          );
          if (!connected) {
            expect(gateway.calls, isEmpty);
          }
        },
      );
    }
    testWidgets(
      'citizen cannot gain Admin access through retired selectors in $code',
      (tester) async {
        gateway.role = 'USER';
        await open(tester, '/admin?preview=samples', code, connected: true);
        expect(
          appRouter.routeInformationProvider.value.uri.toString(),
          '/admin',
        );
        expect(gateway.countRequests, 0);
        expect(gateway.calls, isEmpty);
        appRouter.go(
          '/admin/heritage-records?source=demo&record=$accountRecordId&edit=1',
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('account-record-title')), findsNothing);
        expect(gateway.calls, isEmpty);
      },
    );
  }
  testWidgets(
    'UUID record and review deep links still use the live repositories',
    (tester) async {
      await open(
        tester,
        '/admin/heritage-records/$accountRecordId?version=1&source=demo#history',
        'en',
        connected: true,
      );
      final uri = appRouter.routeInformationProvider.value.uri;
      expect(uri.queryParameters, {'version': '1', 'record': accountRecordId});
      expect(uri.fragment, 'history');
      expect(
        gateway.calls
            .lastWhere((call) => call.$1 == 'read_heritage_record')
            .$2['p_version'],
        1,
      );
      appRouter.go(
        '/admin/review-queue/60000000-0000-4000-8000-000000000000?preview=samples',
      );
      await tester.pumpAndSettle();
      expect(appRouter.routeInformationProvider.value.uri.query, '');
      expect(
        gateway.calls.any((call) => call.$1 == 'read_review_submission'),
        isTrue,
      );
    },
  );
}
