import 'dart:convert';
import 'package:digital_heritage_app/app.dart';
import 'package:digital_heritage_app/data/admin_review.dart';
import 'package:digital_heritage_app/data/bookmark_store.dart';
import 'package:digital_heritage_app/data/draft_store.dart';
import 'package:digital_heritage_app/data/heritage_repository.dart';
import 'package:digital_heritage_app/data/models.dart';
import 'package:digital_heritage_app/data/providers.dart';
import 'package:digital_heritage_app/l10n/heritage_localizations.dart';
import 'package:digital_heritage_app/l10n/generated/app_localizations.dart';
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

class _GuardDrafts implements ContributionDraftStore {
  int reads = 0, writes = 0;
  @override
  Future<DraftReadResult> load() async {
    reads++;
    return const DraftReadResult();
  }

  @override
  Future<bool> save(
    ContributionDraft draft, {
    bool replaceInvalid = false,
  }) async {
    writes++;
    return false;
  }

  @override
  Future<bool> clear() async {
    writes++;
    return false;
  }
}

class _GuardBookmarks implements BookmarkStore {
  int reads = 0, writes = 0;
  @override
  Future<BookmarkReadResult> load() async {
    reads++;
    return const BookmarkReadResult();
  }

  @override
  Future<bool> save(Set<String> ids) async {
    writes++;
    return false;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AdminReviewCatalog catalog;
  late HeritageCatalog heritage;
  setUpAll(() async {
    catalog = await FixtureAdminReviewRepository().load();
    heritage = await FixtureHeritageRepository().loadCatalog();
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
    String locale = 'en',
    Size size = const Size(390, 844),
    double scale = 1,
    bool opening = false,
    _GuardDrafts? drafts,
    _GuardBookmarks? bookmarks,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    appRouter.go(route);
    final container = ProviderContainer(
      overrides: [
        adminReviewCatalogProvider.overrideWith((ref) => catalog),
        catalogProvider.overrideWith((ref) => heritage),
        if (!opening) localeProvider.overrideWith(() => _Locale(locale)),
        draftStoreProvider.overrideWithValue(drafts ?? _GuardDrafts()),
        bookmarkStoreProvider.overrideWithValue(bookmarks ?? _GuardBookmarks()),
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
    FocusManager.instance.primaryFocus?.unfocus();
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> switchLanguage(WidgetTester tester, String code) async {
    await tap(tester, find.byKey(const Key('change-language')));
    await tester.tap(find.byKey(Key('choose-$code')));
    await tester.pumpAndSettle();
  }

  test(
    'review fixtures are immutable, fictional, independent from heritage records',
    () {
      expect(catalog.samples.map((s) => s.key), [
        'example-place',
        'example-food',
        'example-culture',
      ]);
      expect(catalog.checklist, hasLength(4));
      for (final sample in catalog.samples) {
        expect(sample.purpose, illustrativePurpose);
        expect(sample.dataStatus, 'NON_AUTHORITATIVE_PROTOTYPE');
        expect(sample.location, 'Sylhet Pilot');
        expect(heritage.savableIds, isNot(contains(sample.key)));
      }
      expect(() => catalog.samples.clear(), throwsUnsupportedError);
      expect(() => catalog.checklist.clear(), throwsUnsupportedError);
      expect(catalog.find('unknown'), isNull);
    },
  );
  test(
    'invalid status, purpose, place assignment and duplicate keys are rejected',
    () {
      final raw =
          jsonDecode(
                jsonEncode({
                  'samples': [
                    {
                      'key': 'example',
                      'title': 'Example',
                      'pillar': 'Places',
                      'location': 'Sylhet Pilot',
                      'status': 'Submitted',
                      'description': 'Example',
                      'note': 'Example',
                      'purpose': illustrativePurpose,
                      'dataStatus': 'NON_AUTHORITATIVE_PROTOTYPE',
                    },
                  ],
                  'checklist': ['Example'],
                }),
              )
              as Map<String, dynamic>;
      for (final field in [
        'purpose',
        'dataStatus',
        'location',
        'status',
        'pillar',
      ]) {
        final sample = Map<String, dynamic>.from(
          (raw['samples'] as List).first as Map,
        );
        sample[field] = 'invalid';
        expect(() => ReviewQueueSample.fromJson(sample), throwsFormatException);
      }
      expect(
        () => AdminReviewCatalog.fromJson({
          ...raw,
          'samples': [...raw['samples'], ...raw['samples']],
        }),
        throwsFormatException,
      );
    },
  );
  test('bilingual queue filters never assign examples to an upazila', () {
    expect(
      filterReviewQueue(catalog.samples, const ReviewQueueFilters()),
      hasLength(3),
    );
    expect(
      filterReviewQueue(
        catalog.samples,
        const ReviewQueueFilters(pillar: ReviewPillar.food),
      ).single.key,
      'example-food',
    );
    expect(
      filterReviewQueue(
        catalog.samples,
        const ReviewQueueFilters(status: ReviewStatus.approved),
      ),
      isEmpty,
    );
    for (final area in ['jaintiapur', 'kulaura', 'sylhet-sadar', 'unknown']) {
      expect(
        filterReviewQueue(catalog.samples, ReviewQueueFilters(area: area)),
        isEmpty,
      );
    }
    expect(
      filterReviewQueue(
        catalog.samples,
        const ReviewQueueFilters(area: 'sylhet-pilot'),
      ),
      hasLength(3),
    );
    final bn = lookupAppLocalizations(const Locale('bn'));
    for (final sample in catalog.samples) {
      for (final query in [sample.title, translated(sample.title, bn)]) {
        expect(
          filterReviewQueue(
            catalog.samples,
            ReviewQueueFilters(search: query),
          ).single.key,
          sample.key,
        );
      }
    }
  });
  test(
    'changes and rejection require reasons; approval does not require optional checks',
    () {
      expect(decisionFeedbackError(ReviewDecision.approve, ''), isEmpty);
      expect(
        decisionFeedbackError(ReviewDecision.changes, '  '),
        'Enter a reason for requesting changes.',
      );
      expect(
        decisionFeedbackError(ReviewDecision.reject, ''),
        'Enter a reason for rejecting the contribution.',
      );
      for (final decision in ReviewDecision.values) {
        expect(decisionFeedbackError(decision, ' Literal feedback '), isEmpty);
      }
      final checks = [true, false, true, false];
      final result = ReviewDecisionPreview(
        decision: ReviewDecision.approve,
        feedback: ' Literal বাংলা ',
        checks: checks,
      );
      checks[0] = false;
      expect(result.checks.first, isTrue);
      expect(result.feedback, 'Literal বাংলা');
      expect(() => result.checks.clear(), throwsUnsupportedError);
      expect(result.purpose, illustrativePurpose);
      expect(catalog.samples.first.status, ReviewStatus.submitted);
    },
  );
  testWidgets(
    'profile opens dashboard; unavailable statistics are not invented',
    (tester) async {
      final drafts = _GuardDrafts(), bookmarks = _GuardBookmarks();
      await open(tester, '/profile', drafts: drafts, bookmarks: bookmarks);
      await tap(tester, find.text('Admin Workspace Preview'));
      expect(appRouter.routeInformationProvider.value.uri.path, '/admin');
      expect(find.text('Administration not connected'), findsOneWidget);
      expect(find.text('—'), findsNWidgets(4));
      expect(find.text('No scope assigned'), findsOneWidget);
      expect(
        drafts.reads + drafts.writes + bookmarks.reads + bookmarks.writes,
        0,
      );
      await tap(tester, find.text('Open Review Queue'));
      expect(appRouter.routeInformationProvider.value.uri.path, '/admin');
      expect(
        find.text('Queue disconnected · Count unavailable'),
        findsOneWidget,
      );
    },
  );
  testWidgets(
    'mobile menu supports Escape, focus return, native back and deferred tools',
    (tester) async {
      await open(tester, '/admin');
      await tap(tester, find.byKey(const Key('admin-menu-toggle')));
      expect(
        find.byKey(const Key('admin-nav-heritage-records')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('admin-nav-media-library')), findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('admin-nav-heritage-records')), findsNothing);
      await tap(tester, find.byKey(const Key('admin-menu-toggle')));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('admin-nav-heritage-records')), findsNothing);
      expect(appRouter.routeInformationProvider.value.uri.path, '/admin');
      await tap(tester, find.byKey(const Key('admin-menu-toggle')));
      expect(
        find.byKey(const Key('admin-nav-verification-manager')),
        findsNothing,
      );
      expect(find.byKey(const Key('admin-nav-activity-audit')), findsNothing);
      await tap(tester, find.byKey(const Key('admin-nav-heritage-records')));
      expect(
        appRouter.routeInformationProvider.value.uri.path,
        '/admin/heritage-records',
      );
    },
  );
  testWidgets('queue is disconnected until samples are explicitly selected', (
    tester,
  ) async {
    await open(tester, '/admin/review-queue');
    expect(find.text('Example place contribution'), findsNothing);
    await tap(tester, find.byKey(const Key('queue-show-samples')));
    expect(
      appRouter.routeInformationProvider.value.uri.query,
      'preview=samples',
    );
    expect(find.text('Example place contribution'), findsOneWidget);
    await tap(tester, find.byKey(const Key('queue-pillar-food')));
    expect(find.text('Example place contribution'), findsNothing);
    expect(find.text('Example food contribution'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('queue-search')), 'no-match');
    await tester.pumpAndSettle();
    expect(find.text('No matching sample contributions'), findsOneWidget);
    await tap(tester, find.byKey(const Key('queue-clear')));
    expect(find.text('Showing 3 of 3 sample contributions'), findsOneWidget);
    await tap(tester, find.byKey(const ValueKey('queue-area-all')));
    await tester.tap(find.text('Kulaura').last);
    await tester.pumpAndSettle();
    expect(find.text('No matching sample contributions'), findsOneWidget);
  });
  testWidgets(
    'queue language switch preserves search, filters and query parameters',
    (tester) async {
      await open(tester, '/admin/review-queue?preview=samples&review=4a');
      await tester.enterText(
        find.byKey(const Key('queue-search')),
        'Example food',
      );
      await tester.pumpAndSettle();
      await tap(tester, find.byKey(const Key('queue-pillar-food')));
      await switchLanguage(tester, 'bn');
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('queue-search')))
            .controller!
            .text,
        'Example food',
      );
      expect(
        tester
            .widget<ChoiceChip>(find.byKey(const Key('queue-pillar-food')))
            .selected,
        isTrue,
      );
      expect(
        find.text('Sample contribution · সিলেট পরীক্ষামূলক প্রকল্প'),
        findsNothing,
      );
      expect(
        find.text(
          '${translated('Sample contribution ·', lookupAppLocalizations(const Locale('bn')))} ${translated('Sylhet Pilot', lookupAppLocalizations(const Locale('bn')))}',
        ),
        findsOneWidget,
      );
      expect(
        appRouter.routeInformationProvider.value.uri.query,
        'preview=samples&review=4a',
      );
    },
  );
  for (final sample in ['example-place', 'example-food', 'example-culture']) {
    testWidgets(
      '$sample has its own initial status, typed route and safe native back',
      (tester) async {
        await open(tester, '/admin/review-queue?preview=samples');
        await tap(tester, find.byKey(Key('review-$sample')));
        expect(
          appRouter.routeInformationProvider.value.uri.path,
          '/admin/review-queue/$sample',
        );
        expect(
          find.text('${catalog.find(sample)!.status.label} — Preview'),
          findsOneWidget,
        );
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(
          appRouter.routeInformationProvider.value.uri.query,
          'preview=samples',
        );
      },
    );
  }
  testWidgets(
    'unknown sample uses branded unavailable state, not a citizen draft',
    (tester) async {
      await open(tester, '/admin/review-queue/not-a-sample');
      expect(find.text('Sample contribution not available'), findsOneWidget);
      expect(find.byKey(const Key('review-feedback')), findsNothing);
      await tap(tester, find.text('Back to Review Queue'));
      expect(
        appRouter.routeInformationProvider.value.uri.query,
        'preview=samples',
      );
    },
  );
  for (final media in ['photo', 'audio']) {
    testWidgets(
      '$media evidence modal discloses missing documentary data and closes',
      (tester) async {
        await open(tester, '/admin/review-queue/example-place');
        await tap(tester, find.byKey(Key('evidence-$media')));
        expect(
          find.text(
            'No real attachment exists. This dialog demonstrates evidence inspection only.',
          ),
          findsOneWidget,
        );
        expect(
          find.text(
            'Not supplied. No filename, duration, size, coordinates or documentary image is available.',
          ),
          findsOneWidget,
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.byType(Dialog), findsNothing);
      },
    );
  }
  for (final decision in ReviewDecision.values) {
    testWidgets(
      '${decision.name} confirmation, cancellation, result snapshot and edit stay local',
      (tester) async {
        final drafts = _GuardDrafts(), bookmarks = _GuardBookmarks();
        await open(
          tester,
          '/admin/review-queue/example-place',
          drafts: drafts,
          bookmarks: bookmarks,
        );
        final action = find.byKey(Key('review-decision-${decision.name}'));
        if (decision != ReviewDecision.approve) {
          await tap(tester, action);
          expect(
            find.text(decisionFeedbackError(decision, '')),
            findsOneWidget,
          );
        }
        await tester.enterText(
          find.byKey(const Key('review-feedback')),
          'Literal reviewer বাংলা notes',
        );
        await tester.pumpAndSettle();
        await tap(tester, find.byKey(const Key('review-check-0')));
        await tap(tester, action);
        expect(find.byType(Dialog), findsOneWidget);
        await tap(tester, find.text('Cancel'));
        expect(find.text('Submission Review: Decision Result'), findsNothing);
        await tap(tester, action);
        await tap(tester, find.byKey(const Key('review-confirm')));
        expect(find.text('Submission Review: Decision Result'), findsOneWidget);
        expect(find.text('Literal reviewer বাংলা notes'), findsOneWidget);
        expect(
          find.text(
            'Decision preview only. Nothing was sent to a server or published.',
          ),
          findsOneWidget,
        );
        expect(catalog.find('example-place')!.status, ReviewStatus.submitted);
        await switchLanguage(tester, 'bn');
        expect(find.text('Literal reviewer বাংলা notes'), findsOneWidget);
        await switchLanguage(tester, 'en');
        await tap(tester, find.byKey(const Key('review-edit-preview')));
        expect(
          tester
              .widget<TextField>(find.byKey(const Key('review-feedback')))
              .controller!
              .text,
          'Literal reviewer বাংলা notes',
        );
        expect(
          tester
              .widget<CheckboxListTile>(find.byKey(const Key('review-check-0')))
              .value,
          isTrue,
        );
        expect(
          drafts.reads + drafts.writes + bookmarks.reads + bookmarks.writes,
          0,
        );
      },
    );
  }
  testWidgets(
    'review selections/feedback survive language changes but disappear after leaving',
    (tester) async {
      await open(tester, '/admin/review-queue/example-place');
      await tester.enterText(
        find.byKey(const Key('review-feedback')),
        'Places',
      );
      await tap(tester, find.byKey(const Key('review-check-2')));
      await switchLanguage(tester, 'bn');
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('review-feedback')))
            .controller!
            .text,
        'Places',
      );
      expect(
        tester
            .widget<CheckboxListTile>(find.byKey(const Key('review-check-2')))
            .value,
        isTrue,
      );
      appRouter.go('/admin');
      await tester.pumpAndSettle();
      appRouter.go('/admin/review-queue/example-place');
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('review-feedback')))
            .controller!
            .text,
        isEmpty,
      );
      expect(
        tester
            .widget<CheckboxListTile>(find.byKey(const Key('review-check-2')))
            .value,
        isFalse,
      );
    },
  );
  testWidgets(
    'corrupt citizen storage remains byte-for-byte unchanged by a preview',
    (tester) async {
      await tester.runAsync(() async {
        await SharedPreferencesAsync().setString(
          PreferencesContributionDraftStore.storageKey,
          '{corrupt-draft',
        );
        await SharedPreferencesAsync().setString(
          PreferencesBookmarkStore.storageKey,
          '{corrupt-bookmarks',
        );
      });
      await open(tester, '/admin/review-queue/example-food');
      await tap(tester, find.byKey(const Key('review-decision-approve')));
      await tap(tester, find.byKey(const Key('review-confirm')));
      expect(
        await tester.runAsync(
          () => SharedPreferencesAsync().getString(
            PreferencesContributionDraftStore.storageKey,
          ),
        ),
        '{corrupt-draft',
      );
      expect(
        await tester.runAsync(
          () => SharedPreferencesAsync().getString(
            PreferencesBookmarkStore.storageKey,
          ),
        ),
        '{corrupt-bookmarks',
      );
    },
  );
  testWidgets(
    'wide admin navigation changes shell width without changing citizen width',
    (tester) async {
      await open(tester, '/profile', size: const Size(1600, 900));
      expect(tester.getSize(find.byType(Scaffold)).width, 1180);
      await tap(tester, find.text('Admin Workspace Preview'));
      expect(tester.getSize(find.byType(Scaffold).last).width, 1440);
      await tap(tester, find.text('Back to Citizen App'));
      expect(tester.getSize(find.byType(Scaffold)).width, 1180);
    },
  );
  const routes = [
    '/admin',
    '/admin/review-queue',
    '/admin/review-queue?preview=samples',
    '/admin/review-queue/example-place',
    '/admin/review-queue/example-food',
    '/admin/review-queue/example-culture',
  ];
  for (final locale in ['en', 'bn']) {
    testWidgets('320px $locale 200 percent dialog and keyboard safety', (
      tester,
    ) async {
      await open(
        tester,
        '/admin/review-queue/example-place',
        locale: locale,
        size: const Size(320, 844),
        scale: 2,
      );
      await tap(tester, find.byKey(const Key('evidence-photo')));
      expect(tester.takeException(), isNull);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('review-feedback')),
        'Literal decision reason বাংলা',
      );
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      addTearDown(tester.view.resetViewInsets);
      await tap(tester, find.byKey(const Key('review-decision-changes')));
      expect(tester.takeException(), isNull);
      await tap(tester, find.byKey(const Key('review-confirm')));
      expect(tester.takeException(), isNull);
    });
    for (final route in [
      '/admin',
      '/admin/review-queue?preview=samples',
      '/admin/review-queue/example-place',
    ]) {
      testWidgets('desktop $route $locale at 200 percent has no overflow', (
        tester,
      ) async {
        await open(
          tester,
          route,
          locale: locale,
          size: const Size(1280, 900),
          scale: 2,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }
  for (final route in routes) {
    testWidgets('$route cold launch keeps URL through language choice', (
      tester,
    ) async {
      await open(tester, route, opening: true);
      expect(find.byKey(const Key('choose-bn')), findsOneWidget);
      await tester.tap(find.byKey(const Key('choose-bn')));
      await tester.pumpAndSettle();
      expect(
        appRouter.routeInformationProvider.value.uri.toString(),
        Uri.parse(route).path == '/admin/review-queue'
            ? Uri.parse(route).replace(path: '/admin').toString()
            : route,
      );
    });
    for (final locale in ['en', 'bn']) {
      for (final scale in [1.0, 1.3, 2.0]) {
        testWidgets('$route $locale 320px $scale text no overflow', (
          tester,
        ) async {
          await open(
            tester,
            route,
            locale: locale,
            size: const Size(320, 844),
            scale: scale,
          );
          expect(tester.takeException(), isNull);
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
          expect(tester.takeException(), isNull);
        });
      }
    }
    for (final width in [390.0, 540.0, 820.0, 1280.0]) {
      testWidgets('$route Bangla width $width no clipping', (tester) async {
        await open(tester, route, locale: 'bn', size: Size(width, 900));
        expect(tester.takeException(), isNull);
      });
    }
  }
}
