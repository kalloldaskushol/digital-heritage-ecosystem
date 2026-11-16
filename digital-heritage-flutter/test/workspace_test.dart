import 'dart:convert';
import 'dart:ui' show Tristate;
import 'package:digital_heritage_app/app.dart';
import 'package:digital_heritage_app/data/bookmark_store.dart';
import 'package:digital_heritage_app/data/citizen_workspace.dart';
import 'package:digital_heritage_app/data/draft_store.dart';
import 'package:digital_heritage_app/data/heritage_repository.dart';
import 'package:digital_heritage_app/data/models.dart';
import 'package:digital_heritage_app/data/providers.dart';
import 'package:digital_heritage_app/l10n/heritage_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

class _Locale extends LocaleController {
  _Locale(this.code);
  final String code;
  @override
  Locale? build() => Locale(code);
}

class _DraftStore implements ContributionDraftStore {
  DraftReadResult value = const DraftReadResult();
  int saves = 0, reads = 0;
  @override
  Future<DraftReadResult> load() async {
    reads++;
    return value;
  }

  @override
  Future<bool> save(
    ContributionDraft draft, {
    bool replaceInvalid = false,
  }) async {
    saves++;
    value = DraftReadResult(draft: draft);
    return true;
  }

  @override
  Future<bool> clear() async {
    value = const DraftReadResult();
    return true;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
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
  });
  setUp(
    () => SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty(),
  );
  Future<ProviderContainer> open(
    WidgetTester tester,
    String route, {
    String language = 'en',
    Size size = const Size(390, 844),
    double scale = 1,
    bool opening = false,
    Set<String> saved = const {},
    _DraftStore? drafts,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.runAsync(
      () => SharedPreferencesAsync().setString(
        PreferencesBookmarkStore.storageKey,
        jsonEncode({'version': 1, 'ids': saved.toList()}),
      ),
    );
    appRouter.go(route);
    final container = ProviderContainer(
      overrides: [
        catalogProvider.overrideWith((ref) => catalog),
        if (!opening) localeProvider.overrideWith(() => _Locale(language)),
        if (drafts != null) draftStoreProvider.overrideWithValue(drafts),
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
    return container;
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    tester.testTextInput.hide();
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> language(WidgetTester tester, String code) async {
    await tap(tester, find.byKey(const Key('change-language')));
    await tester.tap(find.byKey(Key('choose-$code')));
    await tester.pumpAndSettle();
  }

  test(
    'saved projections contain exactly the seven existing records and fitting rules',
    () {
      final records = savedRecords(catalog, catalog.savableIds);
      expect(records, hasLength(7));
      expect(
        records.singleWhere((r) => r.kind == SavedKind.food).contain,
        isTrue,
      );
      expect(savedRecords(catalog, {'unknown'}), isEmpty);
      expect(filterSavedRecords(records, SavedKind.culture, ''), hasLength(2));
      expect(
        filterSavedRecords(records, null, 'গোপাল').single.id,
        'gopal-mishty-ghor-sylhet',
      );
      expect(
        filterSavedRecords(records, null, 'ধামাইল').single.id,
        'sylheti-dhamail',
      );
      expect(filterSavedRecords(records, SavedKind.places, 'Gopal'), isEmpty);
      expect(filterSavedRecords(records, null, 'no-match'), isEmpty);
      expect(catalog.routeFor('seng-kut-snem'), isNull);
    },
  );
  test('account validation separates sign in from registration', () {
    expect(
      validateAccountPreview(
        register: false,
        name: '',
        email: '',
        password: '',
        confirmation: '',
      ),
      containsPair('email', 'Please enter an email address.'),
    );
    expect(
      validateAccountPreview(
        register: false,
        name: '',
        email: 'broken',
        password: 'test',
        confirmation: '',
      ),
      contains('email'),
    );
    expect(
      validateAccountPreview(
        register: false,
        name: '',
        email: 'demo@example.com',
        password: 'test',
        confirmation: '',
      ),
      isEmpty,
    );
    expect(
      validateAccountPreview(
        register: true,
        name: 'demo',
        email: 'demo@example.com',
        password: 'test',
        confirmation: 'different',
      ),
      contains('confirmation'),
    );
    expect(
      validateAccountPreview(
        register: true,
        name: 'demo',
        email: 'demo@example.com',
        password: 'test',
        confirmation: 'test',
      ),
      isEmpty,
    );
  });
  test(
    'admin request accepts only the selected pilot district and upazila',
    () {
      expect(
        validateAdminPreview(
          name: 'Demo',
          email: 'demo@example.com',
          district: 'Sylhet',
          upazila: 'Kulaura',
          acknowledged: true,
        ),
        contains('upazila'),
      );
      expect(
        validateAdminPreview(
          name: 'Demo',
          email: 'demo@example.com',
          district: 'Moulvibazar',
          upazila: 'Kulaura',
          acknowledged: false,
        ),
        contains('acknowledgement'),
      );
      expect(
        validateAdminPreview(
          name: 'Demo',
          email: 'demo@example.com',
          district: 'Moulvibazar',
          upazila: 'Kulaura',
          acknowledged: true,
        ),
        isEmpty,
      );
      expect(
        validateAdminPreview(
          name: '',
          email: 'bad',
          district: 'unknown',
          upazila: '',
          acknowledged: false,
        ),
        hasLength(4),
      );
    },
  );
  test('notifying draft store refreshes only successful writes', () async {
    final inner = _DraftStore();
    var changes = 0;
    final store = NotifyingContributionDraftStore(inner, () => changes++);
    await store.load();
    expect(changes, 0);
    await store.save(catalog.contribution.defaultDraft);
    expect(changes, 1);
    await store.clear();
    expect(changes, 2);
  });
  testWidgets(
    'Registry is empty by default, active, and reachable from shared navigation',
    (tester) async {
      await open(tester, '/');
      await tap(tester, find.byKey(const Key('bottom-nav-registry')));
      expect(appRouter.routeInformationProvider.value.uri.path, '/registry');
      expect(find.text('Your saved heritage starts here'), findsOneWidget);
      expect(
        tester
            .getSemantics(find.byKey(const Key('bottom-nav-registry')))
            .flagsCollection
            .isSelected,
        Tristate.isTrue,
      );
    },
  );
  testWidgets(
    'saved search, category filters, removal, and storage persistence',
    (tester) async {
      final container = await open(
        tester,
        '/registry',
        saved: catalog.savableIds,
      );
      await tester.enterText(find.byKey(const Key('saved-search')), 'গোপাল');
      await tester.pumpAndSettle();
      expect(find.text('Gopal Mishty Ghor'), findsOneWidget);
      await tap(tester, find.byKey(const Key('saved-filter-places')));
      expect(find.text('No saved records match your search.'), findsOneWidget);
      await tap(tester, find.text('Clear search'));
      expect(find.text('Prithimpasha Zamindar Bari'), findsOneWidget);
      await tap(
        tester,
        find.byKey(const Key('remove-saved-prithimpasha-zamindar-bari')),
      );
      expect(
        container.read(bookmarksProvider),
        isNot(contains('prithimpasha-zamindar-bari')),
      );
      await tester.runAsync(
        () => container.read(bookmarksProvider.notifier).flush(),
      );
      final restored = await tester.runAsync(
        () => PreferencesBookmarkStore().load(),
      );
      expect(restored!.ids, hasLength(6));
      expect(restored.ids, contains('gopal-mishty-ghor-sylhet'));
    },
  );
  testWidgets(
    'saved search/filter survive language switch and unsupported dossier remains deferred',
    (tester) async {
      await open(tester, '/registry?review=part3', saved: catalog.savableIds);
      await tester.enterText(find.byKey(const Key('saved-search')), 'ধামাইল');
      await tester.pumpAndSettle();
      await tap(tester, find.byKey(const Key('saved-filter-culture')));
      await language(tester, 'bn');
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('saved-search')))
            .controller!
            .text,
        'ধামাইল',
      );
      expect(
        appRouter.routeInformationProvider.value.uri.query,
        'review=part3',
      );
      expect(
        tester
            .widget<ChoiceChip>(find.byKey(const Key('saved-filter-culture')))
            .selected,
        isTrue,
      );
    },
  );
  testWidgets('draft summary is read only, local and dismissible', (
    tester,
  ) async {
    final store = _DraftStore()
      ..value = DraftReadResult(
        draft: catalog.contribution.defaultDraft.copyWith(
          title: 'My exact বাংলা',
          description: 'Literal lore',
          landmark: 'My village',
        ),
      );
    await open(tester, '/my-submissions', drafts: store);
    await tap(tester, find.byKey(const Key('view-draft')));
    expect(find.text('Draft Summary'), findsOneWidget);
    expect(find.text('Literal lore'), findsOneWidget);
    await tap(tester, find.byTooltip('Close draft summary'));
    expect(find.text('Draft Summary'), findsNothing);
    await language(tester, 'bn');
    expect(find.text('My exact বাংলা'), findsOneWidget);
    expect(store.saves, 0);
  });
  for (final entry in [
    ('corrupt', const DraftReadResult(invalid: true)),
    ('unavailable', const DraftReadResult(storageAvailable: false)),
    ('empty', const DraftReadResult()),
  ]) {
    testWidgets('draft ${entry.$1} is not overwritten by reading workspace', (
      tester,
    ) async {
      final store = _DraftStore()..value = entry.$2;
      await open(tester, '/my-submissions', drafts: store);
      expect(store.saves, 0);
      expect(
        find.text(switch (entry.$1) {
          'corrupt' => 'Your saved draft needs attention',
          'unavailable' => 'Drafts are unavailable on this device',
          _ => 'No draft saved yet',
        }),
        findsWidgets,
      );
    });
  }
  testWidgets(
    'successful Add save appears in My Submissions and retains literal draft',
    (tester) async {
      await open(tester, '/add');
      await tester.enterText(
        find.byType(TextFormField).first,
        'Part3 literal saved বাংলা',
      );
      await tester.pump(const Duration(milliseconds: 800));
      await tester.pumpAndSettle();
      await tap(tester, find.text('My Submissions'));
      expect(
        appRouter.routeInformationProvider.value.uri.path,
        '/my-submissions',
      );
      expect(find.text('Part3 literal saved বাংলা'), findsOneWidget);
      await tap(tester, find.byKey(const Key('continue-draft')));
      expect(
        tester
            .widget<TextFormField>(find.byType(TextFormField).first)
            .controller!
            .text,
        'Part3 literal saved বাংলা',
      );
    },
  );
  testWidgets(
    'submission tabs never claim real server records; workflow outcomes are alternatives',
    (tester) async {
      final store = _DraftStore();
      await open(tester, '/submission-status', drafts: store);
      expect(find.text('Submission tracking is coming later'), findsOneWidget);
      await tap(tester, find.byKey(const Key('workspace-tab-1')));
      expect(find.text('Workflow Preview — Example Only'), findsOneWidget);
      await tester.ensureVisible(find.text('Possible Review Outcomes'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'These are alternative outcomes of a review, not consecutive completed stages. Requested changes may return to review.',
        ),
        findsOneWidget,
      );
      await language(tester, 'bn');
      expect(store.reads, 0);
      expect(store.saves, 0);
    },
  );
  testWidgets(
    'profile connects all citizen workspace routes and defers administrative access',
    (tester) async {
      final store = _DraftStore();
      await open(tester, '/profile', drafts: store);
      expect(find.text('Account not connected'), findsOneWidget);
      await tap(tester, find.text('Super Admin Workspace Preview'));
      expect(
        find.textContaining('will be available in a later build step.'),
        findsWidgets,
      );
      expect(appRouter.routeInformationProvider.value.uri.path, '/profile');
      expect(store.reads, 0);
      expect(store.saves, 0);
      await tap(tester, find.text('Request to Become Admin'));
      expect(
        appRouter.routeInformationProvider.value.uri.path,
        '/request-admin',
      );
      expect(find.text('Experience & Motivation'), findsNothing);
    },
  );
  testWidgets(
    'account validation, visibility, language switch, reset and result remain disconnected',
    (tester) async {
      final store = _DraftStore();
      await open(tester, '/auth', drafts: store);
      await tap(tester, find.byKey(const Key('auth-submit')));
      expect(find.text('Please enter an email address.'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('auth-email')),
        'demo@example.com',
      );
      await tester.enterText(
        find.byKey(const Key('auth-password')),
        'example-only',
      );
      await tap(tester, find.byTooltip('Show password'));
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('auth-password')))
            .obscureText,
        isFalse,
      );
      await language(tester, 'bn');
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('auth-email')))
            .controller!
            .text,
        'demo@example.com',
      );
      await language(tester, 'en');
      await tap(tester, find.byKey(const Key('auth-submit')));
      expect(
        find.text(
          'Authentication is not connected. No login or account creation occurred.',
        ),
        findsOneWidget,
      );
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('auth-email')))
            .controller!
            .text,
        isEmpty,
      );
      await tap(tester, find.byKey(const Key('workspace-tab-1')));
      expect(find.byKey(const Key('auth-confirmation')), findsOneWidget);
      await tester.enterText(find.byKey(const Key('auth-name')), 'Example');
      await tester.enterText(
        find.byKey(const Key('auth-email')),
        'example@test.com',
      );
      await tester.enterText(find.byKey(const Key('auth-password')), 'one');
      await tester.enterText(find.byKey(const Key('auth-confirmation')), 'two');
      await tap(tester, find.byKey(const Key('auth-submit')));
      expect(find.text('Passwords do not match.'), findsOneWidget);
      expect(store.reads, 0);
      expect(store.saves, 0);
    },
  );
  testWidgets(
    'admin request validation, dependent scope, acknowledgement and local read-only preview',
    (tester) async {
      final store = _DraftStore();
      await open(tester, '/request-admin', drafts: store);
      await tap(tester, find.byKey(const Key('request-submit')));
      expect(find.text('Please enter your full name.'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('request-name')),
        'Literal applicant বাংলা',
      );
      await tester.enterText(
        find.byKey(const Key('request-email')),
        'demo@example.com',
      );
      await tap(tester, find.byKey(const Key('workspace-tab-1')));
      await tap(
        tester,
        find.byKey(const ValueKey('request-upazila-Moulvibazar')),
      );
      await tester.tap(find.text('Kulaura').last);
      await tester.pumpAndSettle();
      await tap(tester, find.byKey(const Key('request-acknowledgement')));
      await language(tester, 'bn');
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('request-name')))
            .controller!
            .text,
        'Literal applicant বাংলা',
      );
      await language(tester, 'en');
      await tap(tester, find.byKey(const Key('request-submit')));
      expect(find.text('Request not submitted'), findsOneWidget);
      expect(find.text('Literal applicant বাংলা'), findsOneWidget);
      expect(find.text('Experience & Motivation'), findsNothing);
      expect(store.reads, 0);
      expect(store.saves, 0);
      await tap(tester, find.byKey(const Key('edit-request')));
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('request-name')))
            .controller!
            .text,
        'Literal applicant বাংলা',
      );
      await tap(tester, find.byKey(const Key('workspace-tab-0')));
      expect(
        tester
            .widget<DropdownButtonFormField<String>>(
              find.byKey(const ValueKey('request-upazila-Sylhet')),
            )
            .initialValue,
        isNull,
      );
    },
  );

  const routes = [
    '/registry',
    '/my-submissions',
    '/submission-status',
    '/profile',
    '/auth',
    '/request-admin',
  ];
  for (final route in routes) {
    testWidgets('$route opening choice preserves direct URL and query', (
      tester,
    ) async {
      await open(tester, '$route?review=part3', opening: true);
      expect(find.byKey(const Key('choose-bn')), findsOneWidget);
      await tester.tap(find.byKey(const Key('choose-bn')));
      await tester.pumpAndSettle();
      expect(
        appRouter.routeInformationProvider.value.uri.toString(),
        '$route?review=part3',
      );
      expect(tester.takeException(), isNull);
    });
    for (final code in ['en', 'bn']) {
      for (final scale in [1.0, 1.3, 2.0]) {
        testWidgets(
          '$route $code 320px text $scale no overflow top and bottom',
          (tester) async {
            final store = _DraftStore()
              ..value = DraftReadResult(
                draft: catalog.contribution.defaultDraft.copyWith(
                  title: 'Example literal বাংলা',
                ),
              );
            await open(
              tester,
              route,
              language: code,
              size: const Size(320, 844),
              scale: scale,
              saved: catalog.savableIds,
              drafts: store,
            );
            expect(tester.takeException(), isNull);
            final scroll = tester.state<ScrollableState>(
              find.byType(Scrollable).first,
            );
            scroll.position.jumpTo(scroll.position.maxScrollExtent);
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
    for (final width in [390.0, 540.0, 820.0, 1280.0]) {
      testWidgets('$route Bangla width $width no clipping', (tester) async {
        await open(
          tester,
          route,
          language: 'bn',
          size: Size(width, 900),
          saved: catalog.savableIds,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }
  testWidgets(
    'corrupt stored draft is preserved by workspace and profile reads',
    (tester) async {
      await tester.runAsync(
        () => SharedPreferencesAsync().setString(
          PreferencesContributionDraftStore.storageKey,
          '{corrupt-preserved',
        ),
      );
      await open(tester, '/my-submissions');
      expect(find.text('Your saved draft needs attention'), findsWidgets);
      expect(
        await tester.runAsync(
          () => SharedPreferencesAsync().getString(
            PreferencesContributionDraftStore.storageKey,
          ),
        ),
        '{corrupt-preserved',
      );
      appRouter.go('/profile');
      await tester.pumpAndSettle();
      expect(
        await tester.runAsync(
          () => SharedPreferencesAsync().getString(
            PreferencesContributionDraftStore.storageKey,
          ),
        ),
        '{corrupt-preserved',
      );
    },
  );
  for (final route in ['/auth', '/request-admin']) {
    for (final code in ['en', 'bn']) {
      testWidgets('$route $code 200 percent keyboard-aware preview', (
        tester,
      ) async {
        await open(
          tester,
          route,
          language: code,
          size: const Size(320, 844),
          scale: 2,
        );
        tester.view.viewInsets = const FakeViewPadding(bottom: 300);
        addTearDown(tester.view.resetViewInsets);
        final field = find.byKey(
          Key(route == '/auth' ? 'auth-email' : 'request-name'),
        );
        await tester.ensureVisible(field);
        await tester.enterText(field, 'Literal example বাংলা');
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(
          tester.widget<TextField>(field).controller!.text,
          'Literal example বাংলা',
        );
      });
    }
  }
}
