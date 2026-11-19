import 'dart:convert';
import 'package:digital_heritage_app/app.dart';
import 'package:digital_heritage_app/data/administration.dart';
import 'package:digital_heritage_app/data/admin_records.dart';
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

const estate = 'prithimpasha-zamindar-bari';
const remainingRoutes = [
  '/admin/verification',
  '/admin/verification/$estate',
  '/admin/status',
  '/admin/status/$estate/publication',
  '/admin/tags',
  '/admin/tags/historic-estates',
  '/admin/activity-audit',
  '/admin/activity-audit/record-edit',
  '/super-admin',
  '/super-admin/requests',
  '/super-admin/requests/applicant-a',
  '/super-admin/administrators',
  '/super-admin/administrators/administrator-a',
];

class _Locale extends LocaleController {
  _Locale(this.language);
  final String language;
  @override
  Locale? build() => Locale(language);
}

class _GuardDraft implements ContributionDraftStore {
  int calls = 0;
  @override
  Future<DraftReadResult> load() async {
    calls++;
    return const DraftReadResult();
  }

  @override
  Future<bool> save(
    ContributionDraft draft, {
    bool replaceInvalid = false,
  }) async {
    calls++;
    return false;
  }

  @override
  Future<bool> clear() async {
    calls++;
    return false;
  }
}

class _GuardBookmarks implements BookmarkStore {
  int calls = 0;
  @override
  Future<BookmarkReadResult> load() async {
    calls++;
    return const BookmarkReadResult();
  }

  @override
  Future<bool> save(Set<String> ids) async {
    calls++;
    return false;
  }
}

class _Retry implements AdminExamplesRepository {
  _Retry(this.examples);
  final AdminExamples examples;
  int calls = 0;
  @override
  Future<AdminExamples> load() async {
    if (calls++ == 0) throw const FormatException('Synthetic error');
    return examples;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AdministrationCatalog catalog;
  late AdminExamples examples;
  late AdminReviewCatalog reviews;
  late Map<String, dynamic> raw;
  setUpAll(() async {
    examples = await FixtureAdminExamplesRepository().load();
    reviews = await FixtureAdminReviewRepository().load();
    catalog = AdministrationCatalog(
      examples,
      await FixtureAdminRecordsRepository().load(),
      await FixtureHeritageRepository().loadCatalog(),
    );
    raw =
        jsonDecode(
              await rootBundle.loadString(
                'assets/data/administration_examples.json',
              ),
            )
            as Map<String, dynamic>;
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
  Future<ProviderContainer> open(
    WidgetTester tester,
    String route, {
    String language = 'en',
    double width = 390,
    double scale = 1,
    double keyboard = 0,
    bool opening = false,
    _GuardDraft? drafts,
    _GuardBookmarks? bookmarks,
    AdminExamplesRepository? repository,
  }) async {
    tester.view.physicalSize = Size(width, 900);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.view.resetViewInsets);
    appRouter.go(route);
    final container = ProviderContainer(
      overrides: [
        catalogProvider.overrideWith((ref) => catalog.heritage),
        adminRecordsProvider.overrideWith((ref) => catalog.records),
        adminReviewCatalogProvider.overrideWith((ref) => reviews),
        if (repository == null)
          administrationProvider.overrideWith((ref) => catalog)
        else
          adminExamplesRepositoryProvider.overrideWithValue(repository),
        if (!opening) localeProvider.overrideWith(() => _Locale(language)),
        draftStoreProvider.overrideWithValue(drafts ?? _GuardDraft()),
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

  Future<void> enter(WidgetTester tester, String id, String text) async {
    final finder = find.byKey(Key(id));
    await tester.ensureVisible(finder);
    await tester.enterText(finder, text);
    await tester.pumpAndSettle();
  }

  Future<void> language(WidgetTester tester, String code) async {
    await tap(tester, find.byKey(const Key('change-language')));
    await tester.tap(find.byKey(Key('choose-$code')));
    await tester.pumpAndSettle();
  }

  Future<void> pick(WidgetTester tester, String id, String value) async {
    final finder = find.descendant(
      of: find.byKey(Key(id)),
      matching: find.byType(DropdownButtonFormField<String>),
    );
    await tap(tester, finder);
    await tester.tap(find.text(value).last);
    await tester.pumpAndSettle();
  }

  String field(WidgetTester tester, String id) =>
      tester.widget<TextField>(find.byKey(Key(id))).controller!.text;
  test(
    'all administrative fixtures keep their classification and immutable boundaries',
    () {
      expect(examples.orderedRecordIds, hasLength(7));
      expect(examples.checklist, hasLength(4));
      expect(examples.outcomes, hasLength(3));
      expect(examples.visibility, hasLength(4));
      expect(examples.tags, hasLength(3));
      expect(examples.activity, hasLength(3));
      expect(examples.requests, hasLength(3));
      expect(examples.administrators, hasLength(3));
      expect(examples.permissions, hasLength(6));
      expect(examples.pilotAreas['Moulvibazar'], ['Kulaura']);
      expect(() => examples.tags.clear(), throwsUnsupportedError);
      expect(() => examples.permissions.clear(), throwsUnsupportedError);
      expect(
        () => examples.pilotAreas['Sylhet']!.clear(),
        throwsUnsupportedError,
      );
      expect(
        catalog.records.records.every(
          (r) => r.dataStatus == 'NON_AUTHORITATIVE_PROTOTYPE',
        ),
        isTrue,
      );
    },
  );
  for (final kind in ['tags', 'activity', 'requests', 'administrators']) {
    test('rejects unclassified $kind fixtures', () {
      final json = jsonDecode(jsonEncode(raw)) as Map<String, dynamic>;
      (json[kind] as List).first['purpose'] = 'LIVE_DATA';
      expect(() => AdminExamples.fromJson(json), throwsFormatException);
    });
  }
  test('rejects duplicate IDs and remote audit destinations', () {
    final json = jsonDecode(jsonEncode(raw)) as Map<String, dynamic>;
    (json['tags'] as List).add(json['tags'][0]);
    expect(() => AdminExamples.fromJson(json), throwsFormatException);
    final remote = jsonDecode(jsonEncode(raw)) as Map<String, dynamic>;
    remote['activity'][0]['target']['recordHref'] = 'https://example.com';
    expect(() => AdminExamples.fromJson(remote), throwsFormatException);
  });
  test('all directory filters compose and search both languages', () {
    expect(
      catalog.filtered(const RecordFilters(search: 'পৃথিমপাশা')).single.id,
      estate,
    );
    expect(
      catalog
          .filtered(const RecordFilters(pillar: RecordPillar.food))
          .single
          .id,
      'gopal-mishty-ghor-sylhet',
    );
    expect(examples.filterTags('sweet', null).single.id, 'sweet-shops');
    expect(
      examples.filterTags('নৃত্য', RecordPillar.culture).single.id,
      'folk-dance',
    );
    expect(examples.filterTags('sweet', RecordPillar.places), isEmpty);
    expect(
      examples.filterActivity('পৃথিমপাশা', 'All').single.key,
      'record-edit',
    );
    expect(examples.filterActivity('', 'Contribution Reviews'), hasLength(2));
    expect(
      examples.filterAccess(false, '', 'Moulvibazar').single.id,
      'applicant-c',
    );
    expect(
      examples.filterAccess(true, 'Suspended', 'All').single.id,
      'administrator-c',
    );
  });
  test('raw tag diffs include whitespace and cleared optional fields', () {
    final baseline = examples.tags.first.fields;
    expect(
      baseline.changes(
        TagFields(name: baseline.name, description: baseline.description),
      ),
      isEmpty,
    );
    final changes = baseline.changes(
      TagFields(name: '${baseline.name} ', description: ''),
    );
    expect(changes, hasLength(2));
    expect(changes.first.proposed, endsWith(' '));
    expect(changes.last.proposed, '');
    expect(const TagFields(name: ' ').error, 'Enter a tag name.');
  });
  test(
    'request requires an explicit decision and independent compatible scope',
    () {
      final empty = AccessFields();
      expect(empty.errors(examples, administrator: false), {
        'decision': 'Choose a proposed decision.',
      });
      final approve = empty.copyWith(decision: 'approve');
      expect(approve.errors(examples, administrator: false).keys, ['district']);
      expect(
        approve
            .copyWith(district: 'Sylhet', upazila: 'Kulaura')
            .errors(examples, administrator: false)
            .keys,
        ['upazila'],
      );
      final valid = approve.copyWith(
        district: 'Moulvibazar',
        upazila: 'Kulaura',
      );
      expect(valid.errors(examples, administrator: false), isEmpty);
      expect(
        empty
            .copyWith(decision: 'reject')
            .errors(examples, administrator: false),
        isEmpty,
      );
      final preview = AccessPreview(
        examples.requests.first,
        empty.copyWith(decision: 'reject', notes: ' literal '),
        examples,
      );
      expect(preview.fields.notes, ' literal ');
      expect(preview.entry.permissions, isEmpty);
      expect(
        () => AccessPreview(examples.requests.first, empty, examples),
        throwsArgumentError,
      );
    },
  );
  test(
    'district change clears incompatible upazila but retains notes and permissions',
    () {
      final current = AccessFields(
        district: 'Sylhet',
        upazila: 'Jaintiapur',
        permissions: [examples.permissions.first],
        notes: 'বাংলা literal',
      );
      final changed = current.changeDistrict('Moulvibazar', examples);
      expect(changed.upazila, '');
      expect(changed.notes, current.notes);
      expect(changed.permissions, current.permissions);
      expect(current.changeDistrict('Sylhet', examples).upazila, 'Jaintiapur');
    },
  );
  test(
    'administrator permission comparison canonicalizes ordering and never changes baseline',
    () {
      final entry = examples.administrators.first;
      final baseline = AccessFields.baseline(entry);
      expect(
        baseline
            .copyWith(permissions: entry.permissions.reversed.toList())
            .changes(entry, examples),
        isEmpty,
      );
      expect(
        () => AccessPreview(entry, baseline, examples),
        throwsArgumentError,
      );
      final fields = baseline.copyWith(
        access: 'Suspended',
        permissions: [examples.permissions.last],
        notes: '   raw  ',
      );
      final p = AccessPreview(entry, fields, examples);
      expect(p.added, [examples.permissions.last]);
      expect(p.removed, entry.permissions);
      expect(p.changes.map((c) => c.field), ['Permissions', 'Access status']);
      expect(entry.access, 'Active');
      expect(p.fields.notes, '   raw  ');
      expect(() => p.added.clear(), throwsUnsupportedError);
    },
  );
  test(
    'workflow snapshots copy checks and trim only review/publication notes',
    () {
      final checks = [true, false, false, false];
      final p = WorkflowPreview(
        WorkflowKind.verification,
        estate,
        examples.outcomes.first,
        checks,
        '  note  ',
      );
      checks[0] = false;
      expect(p.checks.first, isTrue);
      expect(p.notes, 'note');
      expect(() => p.checks.clear(), throwsUnsupportedError);
    },
  );
  for (final kind in WorkflowKind.values) {
    testWidgets('${kind.title} filters clear and empty search', (tester) async {
      await open(tester, kind.route);
      await enter(tester, 'workflow-search', 'gopal');
      expect(
        find.byKey(const Key('workflow-card-gopal-mishty-ghor-sylhet')),
        findsOneWidget,
      );
      await tap(tester, find.byKey(const Key('workflow-pillar-culture')));
      expect(find.text('No matching pilot records'), findsOneWidget);
      await tap(tester, find.byKey(const Key('workflow-clear')));
      expect(field(tester, 'workflow-search'), '');
      await tap(tester, find.byKey(const Key('workflow-status-underReview')));
      expect(
        find.byKey(const Key('workflow-card-gopal-mishty-ghor-sylhet')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('workflow-card-$estate')), findsNothing);
    });
    for (var i = 0; i < (kind == WorkflowKind.verification ? 3 : 4); i++) {
      testWidgets(
        '${kind.title} outcome $i validates stages confirms edits without persistence',
        (tester) async {
          final drafts = _GuardDraft(), bookmarks = _GuardBookmarks();
          await open(
            tester,
            kind.detailRoute(estate),
            drafts: drafts,
            bookmarks: bookmarks,
          );
          await tap(tester, find.byKey(const Key('workflow-preview')));
          expect(find.textContaining('Choose a proposed'), findsOneWidget);
          await tap(tester, find.byKey(Key('workflow-choice-$i')));
          if (kind == WorkflowKind.verification) {
            await tap(tester, find.byKey(const Key('verification-check-0')));
          }
          await enter(tester, 'workflow-notes', '  Literal বাংলা Explore  ');
          await tap(tester, find.byKey(const Key('workflow-preview')));
          expect(find.text('Literal বাংলা Explore'), findsOneWidget);
          await tap(tester, find.byKey(const Key('workflow-confirm')));
          expect(find.text('Local preview completed.'), findsOneWidget);
          await tap(tester, find.byKey(const Key('workflow-edit')));
          expect(field(tester, 'workflow-notes'), '  Literal বাংলা Explore  ');
          expect(
            catalog.records.find(estate)!.status,
            RecordContentStatus.sourceReviewed,
          );
          expect(drafts.calls, 0);
          expect(bookmarks.calls, 0);
        },
      );
    }
    testWidgets(
      '${kind.title} switches language and preserves literal notes and query',
      (tester) async {
        await open(tester, '${kind.detailRoute(estate)}?demo=1');
        await enter(tester, 'workflow-notes', 'Explore বাংলা');
        await tap(tester, find.byKey(const Key('workflow-choice-1')));
        await language(tester, 'bn');
        expect(field(tester, 'workflow-notes'), 'Explore বাংলা');
        expect(appRouter.routeInformationProvider.value.uri.query, 'demo=1');
        await tap(tester, find.byKey(const Key('workflow-preview')));
        expect(find.text('Explore বাংলা'), findsOneWidget);
      },
    );
  }
  testWidgets(
    'verification unavailable dossier stays on detail with honest feedback',
    (tester) async {
      await open(tester, '/admin/verification/khasi-seng-kut-snem');
      await tap(tester, find.text('Open Heritage Record'));
      expect(find.textContaining('detail will be available'), findsOneWidget);
    },
  );
  testWidgets(
    'tags new sheet validates confirms and dismisses without creating a tag',
    (tester) async {
      await open(tester, '/admin/tags');
      await tap(tester, find.byKey(const Key('tag-new')));
      await tap(tester, find.byKey(const Key('tag-preview')));
      expect(find.text('Enter a tag name.'), findsOneWidget);
      expect(find.text('Choose a pillar for this preview.'), findsOneWidget);
      await enter(tester, 'tag-name', ' Explore ');
      await enter(tester, 'tag-bangla', 'বাংলা');
      await tap(tester, find.byKey(const Key('new-tag-pillar-food')));
      await tap(tester, find.byKey(const Key('tag-preview')));
      expect(find.text(' Explore '), findsOneWidget);
      await tap(tester, find.byKey(const Key('tag-confirm')));
      expect(
        find.text('No tag was created or assigned to a heritage record.'),
        findsOneWidget,
      );
      await tap(tester, find.text('Close Preview'));
      expect(examples.tags, hasLength(3));
      await tap(tester, find.byKey(const Key('tag-new')));
      expect(field(tester, 'tag-name'), '');
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('tag-name')), findsNothing);
    },
  );
  testWidgets(
    'tag edit no-op raw edits language confirmation cancel and reload',
    (tester) async {
      await open(tester, '/admin/tags/historic-estates');
      await tap(tester, find.byKey(const Key('tag-preview')));
      expect(find.text('No changes to preview.'), findsOneWidget);
      await enter(tester, 'tag-name', 'Historic Estates ');
      await enter(tester, 'tag-description', '');
      await language(tester, 'bn');
      expect(field(tester, 'tag-name'), 'Historic Estates ');
      await tap(tester, find.byKey(const Key('tag-preview')));
      expect(find.text('Historic Estates '), findsOneWidget);
      await tap(tester, find.byKey(const Key('tag-confirm')));
      await tap(tester, find.byKey(const Key('tag-edit')));
      expect(field(tester, 'tag-description'), '');
      await tap(tester, find.byKey(const Key('tag-cancel')));
      expect(field(tester, 'tag-name'), 'Historic Estates');
      expect(examples.tags.first.fields.description, isNotEmpty);
    },
  );
  for (final key in ['record-edit', 'contribution-review', 'request-changes']) {
    testWidgets('activity $key is read-only static illustrative history', (
      tester,
    ) async {
      await open(tester, '/admin/activity-audit/$key');
      expect(find.byType(TextField), findsNothing);
      expect(
        find.text(
          'This is an illustrative event, not a saved edit or a live audit entry.',
        ),
        findsOneWidget,
      );
      await tap(
        tester,
        find.text(
          key == 'record-edit'
              ? 'Open Record Edit Preview'
              : 'Open Sample Submission Review',
        ),
      );
      expect(
        appRouter.routeInformationProvider.value.uri.path,
        contains(
          key == 'record-edit'
              ? '/admin/heritage-records/'
              : '/admin/review-queue/',
        ),
      );
    });
  }
  testWidgets('activity directory filters and search examples only', (
    tester,
  ) async {
    await open(tester, '/admin/activity-audit');
    await tap(tester, find.byKey(const Key('activity-filter-Record Edits')));
    expect(find.byKey(const Key('activity-card-record-edit')), findsOneWidget);
    expect(
      find.byKey(const Key('activity-card-request-changes')),
      findsNothing,
    );
    await enter(tester, 'activity-search', 'missing-123');
    expect(find.text('No illustrative matches found'), findsOneWidget);
    await tap(tester, find.byKey(const Key('activity-clear')));
    expect(
      find.byKey(const Key('activity-card-request-changes')),
      findsOneWidget,
    );
  });
  testWidgets(
    'request requires decision approval requires independent scope and no automatic permissions',
    (tester) async {
      await open(tester, '/super-admin/requests/applicant-a');
      expect(find.byKey(const Key('access-district')), findsNothing);
      await tap(tester, find.byKey(const Key('access-preview')));
      expect(find.text('Choose a proposed decision.'), findsOneWidget);
      await tap(tester, find.byKey(const Key('access-decision-approve')));
      await tap(tester, find.byKey(const Key('access-preview')));
      expect(find.text('Choose a pilot district.'), findsOneWidget);
      await pick(tester, 'access-district', 'Moulvibazar');
      await pick(tester, 'access-upazila', 'Kulaura');
      await enter(tester, 'access-notes', '  Raw বাংলা Explore  ');
      await tap(tester, find.byKey(const Key('access-preview')));
      expect(find.text('Decision Preview Summary'), findsOneWidget);
      expect(find.text('None selected'), findsOneWidget);
      await tap(tester, find.byKey(const Key('access-confirm')));
      expect(
        find.text(
          'No request was processed and no administrator access was granted or removed.',
        ),
        findsOneWidget,
      );
      expect(examples.requests.first.district, 'Sylhet');
      await tap(tester, find.byKey(const Key('access-sheet-edit')));
      expect(field(tester, 'access-notes'), '  Raw বাংলা Explore  ');
    },
  );
  testWidgets(
    'rejection skips hidden scope fields and native back retains proposal',
    (tester) async {
      await open(tester, '/super-admin/requests/applicant-b');
      await tap(tester, find.byKey(const Key('access-decision-reject')));
      await tap(tester, find.byKey(const Key('access-preview')));
      expect(find.text('Proposed scope'), findsNothing);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('access-preview')), findsOneWidget);
      await tap(tester, find.byKey(const Key('access-preview')));
      expect(find.text('Decision Preview Summary'), findsOneWidget);
    },
  );
  testWidgets(
    'administrator no-op diffs permissions status immutable baseline and language',
    (tester) async {
      await open(tester, '/super-admin/administrators/administrator-a?demo=1');
      await tap(tester, find.byKey(const Key('access-preview')));
      expect(find.text('No changes to preview.'), findsOneWidget);
      await tap(tester, find.byKey(const Key('access-permission-5')));
      await tap(tester, find.byKey(const Key('access-status-Suspended')));
      await enter(tester, 'access-notes', 'Literal raw');
      await language(tester, 'bn');
      expect(field(tester, 'access-notes'), 'Literal raw');
      await tap(tester, find.byKey(const Key('access-preview')));
      expect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text('Literal raw'),
        ),
        findsOneWidget,
      );
      await tap(tester, find.byKey(const Key('access-confirm')));
      expect(examples.administrators.first.access, 'Active');
      expect(examples.administrators.first.permissions, hasLength(2));
      await tap(tester, find.byKey(const Key('access-sheet-edit')));
      expect(appRouter.routeInformationProvider.value.uri.query, 'demo=1');
      await tap(tester, find.byKey(const Key('access-cancel')));
      expect(field(tester, 'access-notes'), '');
    },
  );
  testWidgets('changing scope invalidates stale upazila in the UI', (
    tester,
  ) async {
    await open(tester, '/super-admin/administrators/administrator-a');
    await pick(tester, 'access-district', 'Moulvibazar');
    await tap(tester, find.byKey(const Key('access-preview')));
    expect(
      find.text('Choose an upazila within the selected district.'),
      findsOneWidget,
    );
  });
  testWidgets(
    'super directory search district filter menu Escape and native back',
    (tester) async {
      await open(tester, '/super-admin/requests');
      await tap(tester, find.byKey(const Key('access-filter-Moulvibazar')));
      expect(find.byKey(const Key('access-card-applicant-c')), findsOneWidget);
      expect(find.byKey(const Key('access-card-applicant-a')), findsNothing);
      await enter(tester, 'access-search', 'none123');
      expect(find.text('No matching example requests.'), findsOneWidget);
      await tap(tester, find.byKey(const Key('super-menu')));
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      await tap(tester, find.byKey(const Key('super-menu')));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(
        appRouter.routeInformationProvider.value.uri.path,
        '/super-admin/requests',
      );
    },
  );
  for (final route in [
    '/admin/verification/unknown',
    '/admin/status/unknown/publication',
    '/admin/tags/unknown',
    '/admin/activity-audit/unknown',
    '/super-admin/requests/unknown',
    '/super-admin/administrators/unknown',
  ]) {
    testWidgets('safe unknown fallback $route', (tester) async {
      await open(tester, route);
      expect(find.text('This path is not in the archive.'), findsNothing);
      expect(find.byType(TextField), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets('fixture error retries without reading citizen stores', (
    tester,
  ) async {
    final repo = _Retry(examples),
        drafts = _GuardDraft(),
        bookmarks = _GuardBookmarks();
    await open(
      tester,
      '/admin/tags',
      repository: repo,
      drafts: drafts,
      bookmarks: bookmarks,
    );
    expect(find.text('Local examples could not be loaded'), findsOneWidget);
    await tap(tester, find.text('Try again'));
    expect(find.byKey(const Key('tag-search')), findsOneWidget);
    expect(repo.calls, 2);
    expect(drafts.calls, 0);
    expect(bookmarks.calls, 0);
  });
  for (final route in remainingRoutes) {
    for (final locale in ['en', 'bn']) {
      testWidgets(
        'direct opening and no citizen storage access $route $locale',
        (tester) async {
          final drafts = _GuardDraft(), bookmarks = _GuardBookmarks();
          await open(
            tester,
            '$route?demo=remaining',
            opening: true,
            drafts: drafts,
            bookmarks: bookmarks,
          );
          await tester.tap(find.byKey(Key('choose-$locale')));
          await tester.pumpAndSettle();
          expect(
            appRouter.routeInformationProvider.value.uri.toString(),
            '$route?demo=remaining',
          );
          expect(drafts.calls, 0);
          expect(bookmarks.calls, 0);
          expect(tester.takeException(), isNull);
        },
      );
    }
    for (final (width, scale, keyboard) in [
      (320.0, 1.3, 0.0),
      (320.0, 2.0, 0.0),
      (390.0, 2.0, 320.0),
      (820.0, 1.0, 0.0),
      (1280.0, 1.0, 0.0),
    ]) {
      testWidgets('layout $route $width $scale keyboard$keyboard', (
        tester,
      ) async {
        await open(
          tester,
          route,
          language: 'bn',
          width: width,
          scale: scale,
          keyboard: keyboard,
        );
        expect(tester.takeException(), isNull);
        final scroll = find.byKey(
          Key(
            route.startsWith('/super-admin') ? 'super-scroll' : 'admin-scroll',
          ),
        );
        await tester.drag(scroll, const Offset(0, -25000));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tap(tester, find.byKey(const Key('change-language')));
        expect(find.byKey(const Key('choose-en')), findsOneWidget);
      });
    }
  }
  test('new workflow counters are localized with typed accessors', () {
    final bn = lookupAppLocalizations(const Locale('bn'));
    for (final value in [
      '7 of 7 local pilot records',
      '3 of 3 local tag examples',
      '3 illustrative requests',
      '3 illustrative administrators',
      '2 of 4 selected in this preview',
      'Local examples could not be loaded',
    ]) {
      expect(translated(value, bn), isNot(value), reason: value);
    }
  });
}
