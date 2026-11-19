import 'package:digital_heritage_app/app.dart';
import 'package:digital_heritage_app/data/draft_store.dart';
import 'package:digital_heritage_app/data/evidence_picker.dart';
import 'package:digital_heritage_app/data/external_links.dart';
import 'package:digital_heritage_app/data/bookmark_store.dart';
import 'package:digital_heritage_app/data/providers.dart';
import 'package:digital_heritage_app/l10n/heritage_localizations.dart';
import 'package:digital_heritage_app/data/admin_review.dart';
import 'package:digital_heritage_app/data/admin_records.dart';
import 'package:digital_heritage_app/data/admin_media.dart';
import 'package:digital_heritage_app/data/administration.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Remaining Android workflows and tags never mutate pilot data', (
    tester,
  ) async {
    final preferences = SharedPreferencesAsync();
    final originals = <String, String?>{};
    for (final key in [
      PreferencesContributionDraftStore.storageKey,
      PreferencesBookmarkStore.storageKey,
    ]) {
      originals[key] = await preferences.getString(key);
    }
    final container = ProviderContainer();
    addTearDown(container.dispose);
    appRouter.go('/admin/verification?review=remaining');
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const DigitalHeritageApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('choose-en')));
    await tester.pumpAndSettle();
    Future<void> tap(String key) async {
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      final finder = find.byKey(Key(key));
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await tester.enterText(
      find.byKey(const Key('workflow-search')),
      'পৃথিমপাশা',
    );
    await tester.pumpAndSettle();
    await tap('manage-open-prithimpasha-zamindar-bari');
    await tap('workflow-preview');
    expect(
      find.text('Choose a proposed review outcome for this preview.'),
      findsOneWidget,
    );
    await tap('workflow-choice-0');
    await tap('verification-check-0');
    final notes = find.byKey(const Key('workflow-notes'));
    await tester.ensureVisible(notes);
    await tester.enterText(notes, 'Android local বাংলা');
    await tap('change-language');
    await tester.tap(find.byKey(const Key('choose-bn')));
    await tester.pumpAndSettle();
    await tap('workflow-preview');
    expect(find.text('Android local বাংলা'), findsOneWidget);
    await tap('workflow-confirm');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('workflow-search')))
          .controller!
          .text,
      'পৃথিমপাশা',
    );
    expect(
      appRouter.routeInformationProvider.value.uri.query,
      'review=remaining',
    );
    appRouter.go('/admin/status/prithimpasha-zamindar-bari/publication');
    await tester.pumpAndSettle();
    await tap('workflow-choice-2');
    await tap('workflow-preview');
    await tap('workflow-confirm');
    appRouter.go('/admin/tags');
    await tester.pumpAndSettle();
    await tap('tag-new');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tag-name')), findsNothing);
    await tap('tag-open-historic-estates');
    final tag = find.byKey(const Key('tag-name'));
    await tester.ensureVisible(tag);
    await tester.enterText(tag, 'Android raw tag বাংলা');
    await tap('tag-preview');
    await tap('tag-confirm');
    final catalog = await container.read(administrationProvider.future);
    expect(catalog.examples.tags.first.fields.name, 'Historic Estates');
    expect(
      catalog.records.find('prithimpasha-zamindar-bari')!.status,
      RecordContentStatus.sourceReviewed,
    );
    for (final entry in originals.entries) {
      expect(await preferences.getString(entry.key), entry.value);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Remaining Android access previews preserve language state and permissions',
    (tester) async {
      final preferences = SharedPreferencesAsync();
      final originals = <String, String?>{};
      for (final key in [
        PreferencesContributionDraftStore.storageKey,
        PreferencesBookmarkStore.storageKey,
      ]) {
        originals[key] = await preferences.getString(key);
      }
      final container = ProviderContainer();
      addTearDown(container.dispose);
      appRouter.go('/super-admin/requests/applicant-a?review=remaining');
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

      Future<void> keyed(String key) => tap(find.byKey(Key(key)));
      Future<void> pick(String key, String value) async {
        await tap(
          find.descendant(
            of: find.byKey(Key(key)),
            matching: find.byType(DropdownButtonFormField<String>),
          ),
        );
        await tester.tap(find.text(value).last);
        await tester.pumpAndSettle();
      }

      await keyed('access-preview');
      expect(find.text('Choose a proposed decision.'), findsOneWidget);
      await keyed('access-decision-approve');
      await pick('access-district', 'Moulvibazar');
      await pick('access-upazila', 'Kulaura');
      await keyed('access-preview');
      expect(find.text('None selected'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await keyed('access-preview');
      await keyed('access-confirm');
      await keyed('access-sheet-edit');
      expect(
        appRouter.routeInformationProvider.value.uri.query,
        'review=remaining',
      );
      appRouter.go('/super-admin/administrators/administrator-a');
      await tester.pumpAndSettle();
      await keyed('access-preview');
      expect(find.text('No changes to preview.'), findsOneWidget);
      await keyed('access-permission-5');
      await keyed('access-status-Suspended');
      final notes = find.byKey(const Key('access-notes'));
      await tester.ensureVisible(notes);
      await tester.enterText(notes, 'Android literal permission বাংলা');
      await keyed('change-language');
      await tester.tap(find.byKey(const Key('choose-bn')));
      await tester.pumpAndSettle();
      await keyed('access-preview');
      expect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text('Android literal permission বাংলা'),
        ),
        findsOneWidget,
      );
      await keyed('access-confirm');
      final catalog = await container.read(administrationProvider.future);
      expect(catalog.examples.administrators.first.access, 'Active');
      expect(catalog.examples.administrators.first.permissions, hasLength(2));
      for (final entry in originals.entries) {
        expect(await preferences.getString(entry.key), entry.value);
      }
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Part 4C Android media browsing is bilingual and read-only', (
    tester,
  ) async {
    final preferences = SharedPreferencesAsync();
    final originals = <String, String?>{};
    for (final key in [
      PreferencesContributionDraftStore.storageKey,
      PreferencesBookmarkStore.storageKey,
    ]) {
      originals[key] = await preferences.getString(key);
    }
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
    Future<void> tap(Finder finder) async {
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await tester.enterText(find.byKey(const Key('media-search')), 'গোপাল');
    await tester.pumpAndSettle();
    await tap(find.byKey(const Key('media-filter-Food')));
    expect(find.text('1 OF 9 PHOTOGRAPHS'), findsOneWidget);
    await tap(find.byKey(const Key('change-language')));
    await tester.tap(find.byKey(const Key('choose-bn')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('media-search')))
          .controller!
          .text,
      'গোপাল',
    );
    expect(appRouter.routeInformationProvider.value.uri.query, 'review=part4c');
    await tap(find.byKey(const Key('media-open-gopalMishtyGhor')));
    expect(find.byType(TextField), findsNothing);
    final image = tester.widget<Image>(
      find.byKey(const Key('media-image-gopalMishtyGhor')),
    );
    expect(image.fit, BoxFit.contain);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('media-search')))
          .controller!
          .text,
      'গোপাল',
    );
    await tap(find.byKey(const Key('media-clear')));
    await tap(find.byKey(const Key('media-open-prithimpashaZamindarBari')));
    await tap(find.byKey(const Key('media-open-record')));
    expect(
      appRouter.routeInformationProvider.value.uri.path,
      '/places/prithimpasha-zamindar-bari',
    );
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('media-image-prithimpashaZamindarBari')),
      findsOneWidget,
    );
    final catalog = await container.read(adminMediaProvider.future);
    expect(catalog.records.length, 9);
    expect(
      catalog.records
          .where((r) => r.image.rightsStatus.name == 'prototypeOnly')
          .length,
      6,
    );
    for (final entry in originals.entries) {
      expect(await preferences.getString(entry.key), entry.value);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('Part 4B Android record editing is bilingual and preview-only', (
    tester,
  ) async {
    final preferences = SharedPreferencesAsync();
    final originals = <String, String?>{};
    for (final key in [
      PreferencesContributionDraftStore.storageKey,
      PreferencesBookmarkStore.storageKey,
    ]) {
      originals[key] = await preferences.getString(key);
    }
    final container = ProviderContainer();
    addTearDown(container.dispose);
    appRouter.go('/admin/heritage-records?review=part4b');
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

    await tester.enterText(find.byKey(const Key('record-search')), 'গোপাল');
    await tester.pumpAndSettle();
    expect(find.text('1 of 7 prototype records'), findsOneWidget);
    await tap(find.byKey(const Key('record-edit-gopal-mishty-ghor-sylhet')));
    await tester.ensureVisible(find.byKey(const Key('record-field-title')));
    await tester.enterText(find.byKey(const Key('record-field-title')), '');
    await tap(find.byKey(const Key('record-preview')));
    expect(find.text('Enter an English title.'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('record-field-title')),
      'Android literal বাংলা proposal',
    );
    await tap(find.byKey(const Key('change-language')));
    await tester.tap(find.byKey(const Key('choose-bn')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('record-field-title')))
          .controller!
          .text,
      'Android literal বাংলা proposal',
    );
    await tap(find.byKey(const Key('record-preview')));
    expect(find.byType(Dialog), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
    await tap(find.byKey(const Key('record-preview')));
    await tap(find.byKey(const Key('record-confirm')));
    expect(find.text('Android literal বাংলা proposal'), findsOneWidget);
    final records = await container.read(adminRecordsProvider.future);
    expect(
      records.find('gopal-mishty-ghor-sylhet')!.fields[RecordField.title],
      'Gopal Mishty Ghor',
    );
    expect(
      records.find('gopal-mishty-ghor-sylhet')!.status,
      RecordContentStatus.underReview,
    );
    for (final entry in originals.entries) {
      expect(await preferences.getString(entry.key), entry.value);
    }
    await tap(find.byKey(const Key('record-edit-again')));
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('record-field-title')))
          .controller!
          .text,
      'Android literal বাংলা proposal',
    );
    await tap(find.byKey(const Key('record-cancel')));
    await tap(find.byKey(const Key('record-edit-gopal-mishty-ghor-sylhet')));
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('record-field-title')))
          .controller!
          .text,
      'Gopal Mishty Ghor',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Android bilingual navigation, native storage and back behavior',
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
      appRouter.go('/image-credits');
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Open original source ↗').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open original source ↗').first);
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
      await tester.tap(find.text('Directions'));
      await tester.pump();
      expect(
        find.text('Directions remain deferred until the map phase.'),
        findsOneWidget,
      );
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
      await tester.binding.handlePopRoute();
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
      await tester.enterText(
        find.byKey(const Key('request-name')),
        'Example citizen',
      );
      await tester.enterText(
        find.byKey(const Key('request-email')),
        'example@example.com',
      );
      await tap(find.byKey(const ValueKey('request-upazila-Sylhet')));
      await tester.tap(find.text('Jaintiapur').last);
      await tester.pumpAndSettle();
      await tap(find.byKey(const Key('request-acknowledgement')));
      await tap(find.byKey(const Key('request-submit')));
      expect(find.text('Request not submitted'), findsOneWidget);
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
  testWidgets(
    'Part 4A Android admin queue and decision remain separate from citizen storage',
    (tester) async {
      final preferences = SharedPreferencesAsync();
      final originals = <String, String?>{};
      for (final key in [
        PreferencesContributionDraftStore.storageKey,
        PreferencesBookmarkStore.storageKey,
      ]) {
        originals[key] = await preferences.getString(key);
      }
      final container = ProviderContainer();
      addTearDown(container.dispose);
      appRouter.go('/profile');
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

      await tap(find.text('Admin Workspace Preview'));
      expect(find.text('Administration not connected'), findsOneWidget);
      await tap(find.byKey(const Key('admin-menu-toggle')));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('admin-nav-media-library')), findsNothing);
      expect(appRouter.routeInformationProvider.value.uri.path, '/admin');
      await tap(find.text('Open Review Queue'));
      expect(
        find.text('Queue disconnected · Count unavailable'),
        findsOneWidget,
      );
      await tap(find.byKey(const Key('queue-show-samples')));
      await tap(find.byKey(const Key('review-example-culture')));
      await tap(find.byKey(const Key('evidence-photo')));
      expect(
        find.text(
          'No real attachment exists. This dialog demonstrates evidence inspection only.',
        ),
        findsOneWidget,
      );
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tap(find.byKey(const Key('review-decision-changes')));
      expect(
        find.text('Enter a reason for requesting changes.'),
        findsOneWidget,
      );
      await tester.enterText(
        find.byKey(const Key('review-feedback')),
        'Android local review বাংলা',
      );
      await tap(find.byKey(const Key('review-check-0')));
      await tap(find.byKey(const Key('change-language')));
      await tester.tap(find.byKey(const Key('choose-bn')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('review-feedback')))
            .controller!
            .text,
        'Android local review বাংলা',
      );
      await tap(find.byKey(const Key('review-decision-changes')));
      await tap(find.byKey(const Key('review-confirm')));
      expect(find.text('Android local review বাংলা'), findsOneWidget);
      final previewCatalog = await container.read(
        adminReviewCatalogProvider.future,
      );
      expect(
        previewCatalog.find('example-culture')!.status,
        ReviewStatus.changesRequested,
      );
      for (final entry in originals.entries) {
        expect(await preferences.getString(entry.key), entry.value);
      }
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(
        appRouter.routeInformationProvider.value.uri.query,
        'preview=samples',
      );
      expect(tester.takeException(), isNull);
    },
  );
}
