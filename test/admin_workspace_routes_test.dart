import 'package:digital_heritage_app/app.dart';
import 'package:digital_heritage_app/data/admin_review.dart';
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

import 'connected_record_test_support.dart';
import 'localized_test_support.dart';

class _Bangla extends LocaleController {
  @override
  Locale? build() => const Locale('bn');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late HeritageCatalog catalog;
  late AdminReviewCatalog review;
  setUpAll(() async {
    catalog = await FixtureHeritageRepository().loadCatalog();
    review = await FixtureAdminReviewRepository().load();
  });

  test('legacy queue preserves query parameters and fragment', () {
    expect(
      legacyQueueDestination(Uri.parse('/admin/review-queue?area=x#queue')),
      '/admin?area=x#queue',
    );
  });
  test(
    'record redirect preserves identity, revision and unrelated parameters',
    () {
      final result = Uri.parse(
        legacyRecordDestination(
          Uri.parse(
            '/admin/heritage-records/$accountRecordId?version=2&area=x#history',
          ),
          accountRecordId,
        ),
      );
      expect(result.path, heritageRecordsWorkspacePath);
      expect(result.queryParameters, {
        'version': '2',
        'area': 'x',
        'record': accountRecordId,
      });
      expect(result.fragment, 'history');
      expect(RecordSelection.fromUri(result).version, 2);
      expect(
        recordsDirectoryPath(result),
        '/admin/heritage-records?area=x#history',
      );
    },
  );
  test(
    'old editor opens latest; a source flag cannot turn a live ID into demo',
    () {
      final result = Uri.parse(
        legacyRecordDestination(
          Uri.parse(
            '/admin/heritage-records/$accountRecordId/edit?version=1&source=demo',
          ),
          accountRecordId,
          editing: true,
        ),
      );
      expect(result.queryParameters, {'record': accountRecordId, 'edit': '1'});
      expect(RecordSelection.fromUri(result).version, isNull);
      final demo = Uri.parse(
        legacyRecordDestination(
          Uri.parse('/admin/heritage-records/prithimpasha-zamindar-bari/edit'),
          'prithimpasha-zamindar-bari',
          editing: true,
        ),
      );
      expect(demo.queryParameters['source'], 'demo');
    },
  );
  for (final version in ['0', '-1', 'x', '01', '9999999999']) {
    test('invalid revision $version cannot silently select latest', () {
      expect(
        RecordSelection.fromUri(
          Uri.parse(
            '/admin/heritage-records?record=$accountRecordId&version=$version',
          ),
        ).invalidVersion,
        isTrue,
      );
    });
  }

  for (final language in ['en', 'bn']) {
    for (final old in [
      '/admin/review-queue',
      '/admin/media-library',
      '/admin/media-library/jaintapurMegaliths',
      '/admin/media-library/unknown',
    ]) {
      testWidgets('$language $old redirects to combined workspace', (
        tester,
      ) async {
        SharedPreferencesAsyncPlatform.instance =
            InMemorySharedPreferencesAsync.empty();
        appRouter.go(old);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              if (language == 'en')
                englishLocaleOverride
              else
                localeProvider.overrideWith(_Bangla.new),
              catalogProvider.overrideWith((ref) => catalog),
              adminReviewCatalogProvider.overrideWith((ref) => review),
            ],
            child: const DigitalHeritageApp(),
          ),
        );
        await tester.pumpAndSettle();
        expect(appRouter.routeInformationProvider.value.uri.path, '/admin');
        expect(find.byKey(const Key('admin-scroll')), findsOneWidget);
        expect(find.text('Media Library'), findsNothing);
        expect(find.text('Media Detail'), findsNothing);
        expect(tester.takeException(), isNull);
        appRouter.go('/');
        await tester.pumpAndSettle();
      });
    }
  }
}
