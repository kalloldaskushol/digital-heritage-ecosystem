import 'package:digital_heritage_app/app.dart';
import 'package:digital_heritage_app/data/draft_store.dart';
import 'package:digital_heritage_app/data/evidence_picker.dart';
import 'package:digital_heritage_app/data/external_links.dart';
import 'package:digital_heritage_app/data/bookmark_store.dart';
import 'package:digital_heritage_app/data/providers.dart';
import 'package:digital_heritage_app/l10n/heritage_localizations.dart';
import 'package:digital_heritage_app/data/admin_media.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'Retired Admin demos redirect through live authorization guards',
    (tester) async {
      final preferences = SharedPreferencesAsync();
      final keys = [
        PreferencesContributionDraftStore.storageKey,
        PreferencesBookmarkStore.storageKey,
      ];
      final originals = {
        for (final key in keys) key: await preferences.getString(key),
      };
      final container = ProviderContainer();
      addTearDown(container.dispose);
      appRouter.go('/admin/verification?review=retired');
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const DigitalHeritageApp(),
        ),
      );
      await tester.pumpAndSettle();
      container.read(localeProvider.notifier).choose('en');
      await tester.pumpAndSettle();
      for (final language in ['en', 'bn']) {
        container.read(localeProvider.notifier).choose(language);
        for (final route in [
          '/admin/verification',
          '/admin/status/example/publication',
          '/admin/tags',
          '/admin/activity-audit/example',
          '/admin?preview=samples',
          '/admin/review-queue/example-place',
          '/admin/heritage-records?source=demo&record=example',
        ]) {
          appRouter.go(route);
          await tester.pumpAndSettle();
          expect(
            appRouter.routeInformationProvider.value.uri.queryParameters
                .containsKey('source'),
            false,
          );
          expect(
            appRouter.routeInformationProvider.value.uri.queryParameters
                .containsKey('preview'),
            false,
          );
          expect(find.byKey(const Key('review-confirm')), findsNothing);
          expect(find.byKey(const Key('record-preview')), findsNothing);
          expect(tester.takeException(), isNull);
        }
      }
      for (final key in keys) {
        expect(await preferences.getString(key), originals[key]);
      }
    },
  );

  testWidgets(
    'Retired Super Admin URLs use People without illustrative access grants',
    (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      appRouter.go('/super-admin/requests');
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const DigitalHeritageApp(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('choose-en')));
      await tester.pumpAndSettle();
      for (final route in [
        '/super-admin/requests',
        '/super-admin/requests/applicant-a',
        '/super-admin/administrators',
        '/super-admin/administrators/administrator-a',
      ]) {
        appRouter.go(route);
        await tester.pumpAndSettle();
        expect(
          appRouter.routeInformationProvider.value.uri.path,
          '/super-admin/people',
        );
        expect(find.byKey(const Key('access-preview')), findsNothing);
        expect(find.byKey(const Key('super-confirm-access')), findsNothing);
      }
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Retired Admin media links return to the combined workspace', (
    tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    appRouter.go('/admin/media-library?review=part4c');
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const DigitalHeritageApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('choose-en')));
    await tester.pumpAndSettle();
    expect(appRouter.routeInformationProvider.value.uri.path, '/admin');
    expect(find.byKey(const Key('media-search')), findsNothing);
    for (final route in [
      '/admin/media-library/gopalMishtyGhor',
      '/admin/media-library/unknown',
    ]) {
      appRouter.go(route);
      await tester.pumpAndSettle();
      expect(appRouter.routeInformationProvider.value.uri.path, '/admin');
      expect(find.byKey(const Key('media-open-record')), findsNothing);
    }
    container.read(localeProvider.notifier).choose('bn');
    await tester.pumpAndSettle();
    expect(appRouter.routeInformationProvider.value.uri.path, '/admin');
    final media = await container.read(adminMediaProvider.future);
    expect(media.records.length, 24);
    expect(
      media.records
          .where((r) => r.image.rightsStatus.name == 'prototypeOnly')
          .length,
      13,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Android bilingual navigation, native drafts, back navigation, and source links',
    (tester) async {
      final preferences = SharedPreferencesAsync();
      final original = await preferences.getString(
        PreferencesContributionDraftStore.storageKey,
      );
      addTearDown(() async {
        if (original == null) {
          await preferences.remove(
            PreferencesContributionDraftStore.storageKey,
          );
        } else {
          await preferences.setString(
            PreferencesContributionDraftStore.storageKey,
            original,
          );
        }
      });
      var pickerCalls = 0;
      var failedLinks = 0;
      final container = ProviderContainer(
        overrides: [
          // Simulate cancellation/failure only at the OS boundary. All widgets,
          // navigation and SharedPreferences run on the real Android emulator.
          evidencePickerProvider.overrideWithValue((kind) async {
            pickerCalls++;
            return [];
          }),
          linkLauncherProvider.overrideWithValue((uri) async {
            failedLinks++;
            return false;
          }),
        ],
      );
      addTearDown(container.dispose);
      appRouter.go('/add?mode=report');
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const DigitalHeritageApp(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('choose-en')), findsOneWidget);
      await tester.tap(find.byKey(const Key('choose-en')));
      await tester.pumpAndSettle();
      expect(appRouter.routeInformationProvider.value.uri.query, 'mode=report');
      expect(find.textContaining('Report Heritage'), findsOneWidget);
      await tester.enterText(
        find.byType(TextFormField).first,
        'Android literal draft বাংলা',
      );
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 800));
      expect(
        (await PreferencesContributionDraftStore().load()).draft?.title,
        'Android literal draft বাংলা',
      );

      await tester.ensureVisible(find.text('Photo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Photo'));
      await tester.pumpAndSettle();
      expect(pickerCalls, 1);
      expect(find.text('IMG_0921.jpg'), findsOneWidget);
      await tester.ensureVisible(find.byKey(const Key('change-language')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('change-language')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('choose-bn')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextFormField>(find.byType(TextFormField).first)
            .controller!
            .text,
        'Android literal draft বাংলা',
      );
      appRouter.go('/');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('bottom-nav-places')));
      await tester.pumpAndSettle();
      expect(find.text('পৃথিমপাশা জমিদার বাড়ি'), findsOneWidget);
      appRouter.push('/places/prithimpasha-zamindar-bari');
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(appRouter.routeInformationProvider.value.uri.path, '/places');
      appRouter.go('/add');
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextFormField>(find.byType(TextFormField).first)
            .controller!
            .text,
        'Android literal draft বাংলা',
      );
      await tester.ensureVisible(find.byKey(const Key('change-language')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('change-language')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('choose-en')));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Photo attribution'), findsNothing);
      appRouter.go('/places/prithimpasha-zamindar-bari');
      await tester.pumpAndSettle();
      final source = find.text(
        '• Prithimpasha Nawab Bari, Kulaura — Moulvibazar District Administration',
      );
      await tester.ensureVisible(source);
      await tester.pumpAndSettle();
      await tester.tap(source);
      await tester.pumpAndSettle();
      expect(failedLinks, 1);
      expect(find.text('The link could not be opened.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'Part 2 Android discovery, dossier links and persistent bilingual saves',
    (tester) async {
      final preferences = SharedPreferencesAsync();
      final original = await preferences.getString(
        PreferencesBookmarkStore.storageKey,
      );
      await preferences.setString(
        PreferencesBookmarkStore.storageKey,
        jsonEncode({'version': 1, 'ids': <String>[]}),
      );
      addTearDown(() async {
        if (original == null) {
          await preferences.remove(PreferencesBookmarkStore.storageKey);
        } else {
          await preferences.setString(
            PreferencesBookmarkStore.storageKey,
            original,
          );
        }
      });
      final container = ProviderContainer();
      addTearDown(container.dispose);
      appRouter.go('/');
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const DigitalHeritageApp(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('choose-en')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Food'));
      await tester.pumpAndSettle();
      expect(appRouter.routeInformationProvider.value.uri.path, '/food');
      final save = find.byKey(const Key('save-gopal-mishty-ghor-sylhet'));
      await tester.ensureVisible(save);
      await tester.pumpAndSettle();
      await tester.tap(save);
      await tester.pumpAndSettle();
      await container.read(bookmarksProvider.notifier).flush();
      expect(
        container.read(bookmarksProvider),
        contains('gopal-mishty-ghor-sylhet'),
      );
      await tester.ensureVisible(find.text('Review Candidate'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Review Candidate'));
      await tester.pumpAndSettle();
      expect(
        find.text('Non-authoritative prototype candidate'),
        findsOneWidget,
      );
      expect(find.text('Directions'), findsNothing);
      expect(find.text('Report Evidence'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(appRouter.routeInformationProvider.value.uri.path, '/food');
      appRouter.go('/culture');
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('vault-search')), 'ধামাইল');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      final cultureSave = find.byKey(const Key('save-sylheti-dhamail'));
      await tester.ensureVisible(cultureSave);
      await tester.pumpAndSettle();
      await tester.tap(cultureSave);
      await tester.pumpAndSettle();
      await container.read(bookmarksProvider.notifier).flush();
      await tester.ensureVisible(find.text('Explore Culture Record'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Explore Culture Record'));
      await tester.pumpAndSettle();
      expect(
        appRouter.routeInformationProvider.value.uri.path,
        '/culture/sylheti-dhamail',
      );
      expect(find.text('Responsible Documentation'), findsOneWidget);
      await tester.ensureVisible(find.byKey(const Key('change-language')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('change-language')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('choose-bn')));
      await tester.pumpAndSettle();
      expect(
        container.read(bookmarksProvider),
        containsAll(['gopal-mishty-ghor-sylhet', 'sylheti-dhamail']),
      );
      final stored = jsonDecode(
        (await preferences.getString(PreferencesBookmarkStore.storageKey))!,
      );
      expect(
        stored['ids'],
        containsAll(['gopal-mishty-ghor-sylhet', 'sylheti-dhamail']),
      );
      await tester.pumpWidget(const SizedBox.shrink());
      final restarted = ProviderContainer();
      addTearDown(restarted.dispose);
      appRouter.go('/culture');
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: restarted,
          child: const DigitalHeritageApp(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('choose-bn')), findsOneWidget);
      await tester.tap(find.byKey(const Key('choose-bn')));
      await tester.pumpAndSettle();
      await restarted.read(bookmarksProvider.notifier).ready;
      expect(
        restarted.read(bookmarksProvider),
        containsAll(['gopal-mishty-ghor-sylhet', 'sylheti-dhamail']),
      );
      appRouter.go('/places/irabati-panthashala');
      await tester.pumpAndSettle();
      expect(find.text('Copy'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'Part 3 citizen collections, draft recovery and disconnected form previews',
    (tester) async {
      final preferences = SharedPreferencesAsync();
      final originals = <String, String?>{};
      for (final key in [
        PreferencesBookmarkStore.storageKey,
        PreferencesContributionDraftStore.storageKey,
      ]) {
        originals[key] = await preferences.getString(key);
      }
      addTearDown(() async {
        for (final entry in originals.entries) {
          if (entry.value == null) {
            await preferences.remove(entry.key);
          } else {
            await preferences.setString(entry.key, entry.value!);
          }
        }
      });
      await preferences.setString(
        PreferencesBookmarkStore.storageKey,
        jsonEncode({
          'version': 1,
          'ids': ['gopal-mishty-ghor-sylhet'],
        }),
      );
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final catalog = await container.read(catalogProvider.future);
      await preferences.setString(
        PreferencesContributionDraftStore.storageKey,
        catalog.contribution.defaultDraft
            .copyWith(
              title: 'Android Part3 literal বাংলা',
              description: 'Literal field notes',
            )
            .encode(),
      );
      appRouter.go('/profile?review=part3');
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const DigitalHeritageApp(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('choose-en')));
      await tester.pumpAndSettle();
      Future<void> tap(Finder finder) async {
        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pumpAndSettle();
        await tester.ensureVisible(finder);
        await tester.pumpAndSettle();
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      await tap(find.byKey(const Key('profile-link-/registry')));
      expect(find.text('Gopal Mishty Ghor'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('saved-search')), 'গোপাল');
      await tester.pumpAndSettle();
      await tap(find.byKey(const Key('change-language')));
      await tester.tap(find.byKey(const Key('choose-bn')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('saved-search')))
            .controller!
            .text,
        'গোপাল',
      );
      await tap(
        find.byTooltip(
          MaterialLocalizations.of(
            tester.element(find.byType(Scaffold).last),
          ).backButtonTooltip,
        ),
      );
      await tester.pumpAndSettle();
      expect(appRouter.routeInformationProvider.value.uri.path, '/profile');
      container.read(localeProvider.notifier).choose('en');
      await tester.pumpAndSettle();
      await tap(find.byKey(const Key('profile-link-/my-submissions')));
      expect(find.text('Android Part3 literal বাংলা'), findsOneWidget);
      await tap(find.byKey(const Key('view-draft')));
      expect(find.text('Literal field notes'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Draft Summary'), findsNothing);
      appRouter.go('/submission-status');
      await tester.pumpAndSettle();
      await tap(find.byKey(const Key('workspace-tab-1')));
      expect(find.text('Workflow Preview — Example Only'), findsOneWidget);
      appRouter.go('/auth');
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('auth-email')),
        'example@example.com',
      );
      await tester.enterText(
        find.byKey(const Key('auth-password')),
        'not-real',
      );
      await tap(find.byKey(const Key('auth-submit')));
      expect(
        find.text(
          'Authentication is not connected. No login or account creation occurred.',
        ),
        findsOneWidget,
      );
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('auth-password')))
            .controller!
            .text,
        isEmpty,
      );
      appRouter.go('/request-admin');
      await tester.pumpAndSettle();
      expect(appRouter.routeInformationProvider.value.uri.path, '/profile');
      expect(find.byKey(const Key('request-name')), findsNothing);
      expect(
        (await PreferencesContributionDraftStore().load()).draft!.title,
        'Android Part3 literal বাংলা',
      );
      expect((await PreferencesBookmarkStore().load()).ids, {
        'gopal-mishty-ghor-sylhet',
      });
      expect(tester.takeException(), isNull);
    },
  );
}
