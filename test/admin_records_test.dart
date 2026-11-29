import 'dart:convert';
import 'package:digital_heritage_app/app.dart';
import 'package:digital_heritage_app/features/admin/admin_routes.dart';
import 'package:digital_heritage_app/data/admin_records.dart';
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

class _Locale extends LocaleController {
  _Locale(this.code);
  final String code;
  @override
  Locale? build() => Locale(code);
}

class _DraftGuard implements ContributionDraftStore {
  int accesses = 0;
  @override
  Future<DraftReadResult> load() async {
    accesses++;
    return const DraftReadResult();
  }

  @override
  Future<bool> save(
    ContributionDraft draft, {
    bool replaceInvalid = false,
  }) async {
    accesses++;
    return false;
  }

  @override
  Future<bool> clear() async {
    accesses++;
    return false;
  }
}

class _BookmarkGuard implements BookmarkStore {
  int accesses = 0;
  @override
  Future<BookmarkReadResult> load() async {
    accesses++;
    return const BookmarkReadResult();
  }

  @override
  Future<bool> save(Set<String> ids) async {
    accesses++;
    return false;
  }
}

class _RetryRepository implements AdminRecordsRepository {
  _RetryRepository(this.catalog);
  final AdminRecordsCatalog catalog;
  int calls = 0;
  @override
  Future<AdminRecordsCatalog> load() async {
    if (calls++ == 0) throw const FormatException('Test-only failure');
    return catalog;
  }
}

const _directory = '/admin/heritage-records';
const _estate = 'prithimpasha-zamindar-bari';
String _edit(String id) => '$_directory/$id/edit';
Finder _field(RecordField field) =>
    find.byKey(Key('record-field-${field.name}'));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AdminRecordsCatalog records;
  late HeritageCatalog heritage;
  late Map<String, dynamic> raw;
  setUpAll(() async {
    records = await FixtureAdminRecordsRepository().load();
    heritage = await FixtureHeritageRepository().loadCatalog();
    raw =
        jsonDecode(
              await rootBundle.loadString(
                'assets/data/admin_heritage_records.json',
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
    String locale = 'en',
    Size size = const Size(390, 844),
    double scale = 1,
    bool opening = false,
    _DraftGuard? drafts,
    _BookmarkGuard? bookmarks,
    AdminRecordsRepository? repository,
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
        if (repository == null)
          adminRecordsProvider.overrideWith((ref) => records)
        else
          adminRecordsRepositoryProvider.overrideWithValue(repository),
        catalogProvider.overrideWith((ref) => heritage),
        if (!opening) localeProvider.overrideWith(() => _Locale(locale)),
        draftStoreProvider.overrideWithValue(drafts ?? _DraftGuard()),
        bookmarkStoreProvider.overrideWithValue(bookmarks ?? _BookmarkGuard()),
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

  Future<void> language(WidgetTester tester, String locale) async {
    await tap(tester, find.byKey(const Key('change-language')));
    await tester.tap(find.byKey(Key('choose-$locale')));
    await tester.pumpAndSettle();
  }

  Future<void> enter(WidgetTester tester, Finder finder, String text) async {
    await tester.ensureVisible(finder);
    await tester.enterText(finder, text);
    await tester.pumpAndSettle();
  }

  Future<void> preview(WidgetTester tester) =>
      tap(tester, find.byKey(const Key('record-preview')));
  String textOf(WidgetTester tester, Finder field) =>
      tester.widget<TextField>(field).controller!.text;

  test(
    'seven typed source records retain the exact local photo and classification',
    () {
      expect(records.records, hasLength(7));
      expect(
        records.records.where((r) => r.pillar == RecordPillar.places),
        hasLength(4),
      );
      expect(
        records.records.where((r) => r.pillar == RecordPillar.food),
        hasLength(1),
      );
      expect(
        records.records.where((r) => r.pillar == RecordPillar.culture),
        hasLength(2),
      );
      for (final record in records.records) {
        expect(record.dataStatus, 'NON_AUTHORITATIVE_PROTOTYPE');
        expect(heritage.images.containsKey(record.imageId), isTrue);
        expect(record.editRoute, _edit(record.id));
        expect(record.fields.values, hasLength(8));
      }
      expect(records.find('gopal-mishty-ghor-sylhet')!.imageFit, 'contain');
      expect(records.find(_estate)!.imageFit, 'cover');
      expect(records.find('khasi-seng-kut-snem')!.href, isNull);
      expect(records.find('unknown'), isNull);
      expect(() => records.records.clear(), throwsUnsupportedError);
      expect(() => records.areas.clear(), throwsUnsupportedError);
      expect(
        () => records.records.first.fields.values.clear(),
        throwsUnsupportedError,
      );
      expect(
        () =>
            AdminRecordsCatalog([records.records.first, records.records.first]),
        throwsFormatException,
      );
    },
  );
  for (final (key, value) in <(String, dynamic)>[
    ('status', 'Approved'),
    ('pillar', 'Unknown'),
    ('dataStatus', 'VERIFIED'),
    ('imageFit', 'fill'),
    ('id', ' '),
    ('href', 'https://example.com'),
    ('href', '//example.com'),
  ]) {
    test('rejects invalid $key: $value', () {
      final record = Map<String, dynamic>.from(
        (raw['records'] as List).first as Map,
      );
      record[key] = value;
      expect(() => AdminHeritageRecord.fromJson(record), throwsFormatException);
    });
  }
  test(
    'record changes are ordered, immutable and literal, including whitespace and deletions',
    () {
      final original = records.records.first.fields;
      final changed = original.withChanges({
        RecordField.alt: '',
        RecordField.title: ' Explore ',
        RecordField.description: '${original[RecordField.description]} ',
      });
      final changes = proposedRecordChanges(original, changed);
      expect(changes.map((c) => c.field), [
        RecordField.title,
        RecordField.description,
        RecordField.alt,
      ]);
      expect(changes.first.proposed, ' Explore ');
      expect(changes.last.proposed, '');
      expect(original[RecordField.title], 'Prithimpasha Zamindar Bari');
      expect(() => changes.clear(), throwsUnsupportedError);
      final mutable = changes.toList();
      final snapshot = RecordChangesPreview(
        changes: mutable,
        note: '  Explore বাংলা  ',
      );
      mutable.clear();
      expect(snapshot.changes, hasLength(3));
      expect(snapshot.note, '  Explore বাংলা  ');
      expect(() => snapshot.changes.clear(), throwsUnsupportedError);
      expect(proposedRecordChanges(original, original), isEmpty);
    },
  );
  test(
    'only title and description are required; unknown guidance is not invented',
    () {
      final blank = EditableRecordFields({
        for (final f in RecordField.values) f: '',
      });
      expect(recordPreviewErrors(blank).keys, [
        RecordField.title,
        RecordField.description,
      ]);
      expect(
        recordPreviewErrors(
          blank.withChanges({
            RecordField.title: ' A ',
            RecordField.description: ' B ',
          }),
        ),
        isEmpty,
      );
      expect(() => EditableRecordFields({}), throwsFormatException);
      final food = records.find('gopal-mishty-ghor-sylhet')!;
      expect(food.fields[RecordField.visitingHours], isEmpty);
      expect(food.fields[RecordField.conditions], isEmpty);
    },
  );
  test(
    'English and Bangla search, whitespace and combined filters share stable IDs',
    () {
      for (final record in records.records) {
        for (final query in [
          record.fields[RecordField.title],
          record.fields[RecordField.titleBangla],
          translated(
            record.fields[RecordField.title],
            lookupAppLocalizations(const Locale('bn')),
          ),
        ]) {
          if (query.isNotEmpty) {
            expect(
              records.filter(RecordFilters(search: query)).map((r) => r.id),
              contains(record.id),
            );
          }
        }
      }
      expect(
        records.filter(const RecordFilters(search: '  GOPAL  ')).single.id,
        'gopal-mishty-ghor-sylhet',
      );
      expect(
        records
            .filter(
              const RecordFilters(
                pillar: RecordPillar.places,
                area: 'Kulaura',
                status: RecordContentStatus.sourceReviewed,
              ),
            )
            .single
            .id,
        _estate,
      );
      expect(
        records.filter(
          const RecordFilters(pillar: RecordPillar.food, area: 'Kulaura'),
        ),
        isEmpty,
      );
      expect(
        () => records.filter(const RecordFilters()).clear(),
        throwsUnsupportedError,
      );
    },
  );
  testWidgets(
    'dashboard and menu open records; current action is active and deferred tools stay safe',
    (tester) async {
      await open(tester, '/admin');
      await tap(tester, find.byKey(const Key('admin-menu-toggle')));
      await tap(tester, find.byKey(const Key('admin-nav-heritage-records')));
      expect(appRouter.routeInformationProvider.value.uri.path, _directory);
      expect(find.byKey(Key('record-card-$_estate')), findsOneWidget);
      await tap(tester, find.byKey(const Key('admin-menu-toggle')));
      expect(
        find.ancestor(
          of: find.byKey(const Key('admin-nav-heritage-records')),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Semantics && widget.properties.selected == true,
          ),
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('admin-nav-verification-manager')),
        findsNothing,
      );
      expect(find.byKey(const Key('admin-nav-tags-manager')), findsNothing);
      await tap(
        tester,
        find.byKey(const Key('admin-nav-dashboard-review-queue')),
      );
      expect(appRouter.routeInformationProvider.value.uri.path, '/admin');
    },
  );
  testWidgets('directory search, empty, pillar, area, status and clear', (
    tester,
  ) async {
    await open(tester, _directory);
    expect(find.text('7 of 7 prototype records'), findsOneWidget);
    await enter(tester, find.byKey(const Key('record-search')), 'gopal');
    expect(find.text('1 of 7 prototype records'), findsOneWidget);
    expect(
      find.byKey(const Key('record-card-gopal-mishty-ghor-sylhet')),
      findsOneWidget,
    );
    await enter(
      tester,
      find.byKey(const Key('record-search')),
      'unmatched-123',
    );
    expect(find.text('No matching records'), findsOneWidget);
    await tap(tester, find.byKey(const Key('record-clear')));
    await tap(tester, find.byKey(const Key('record-pillar-places')));
    expect(find.text('4 of 7 prototype records'), findsOneWidget);
    await tap(tester, find.byKey(const Key('record-area-all')));
    await tester.tap(find.text('Kulaura').last);
    await tester.pumpAndSettle();
    expect(find.text('1 of 7 prototype records'), findsOneWidget);
    await tap(tester, find.byKey(const Key('record-status-all')));
    await tester.tap(find.text('Under Review').last);
    await tester.pumpAndSettle();
    expect(find.text('No matching records'), findsOneWidget);
    await tap(tester, find.byKey(const Key('record-clear')));
    expect(find.text('7 of 7 prototype records'), findsOneWidget);
  });
  testWidgets('language retains search and canonical filter values and query', (
    tester,
  ) async {
    await open(tester, '$_directory?review=4b');
    await enter(tester, find.byKey(const Key('record-search')), 'gopal');
    await tap(tester, find.byKey(const Key('record-pillar-food')));
    await language(tester, 'bn');
    expect(textOf(tester, find.byKey(const Key('record-search'))), 'gopal');
    expect(
      find.byKey(const Key('record-card-gopal-mishty-ghor-sylhet')),
      findsOneWidget,
    );
    expect(find.text('1 of 7 prototype records'), findsNothing);
    expect(appRouter.routeInformationProvider.value.uri.query, 'review=4b');
    await enter(tester, find.byKey(const Key('record-search')), 'গোপাল');
    expect(
      find.byKey(const Key('record-card-gopal-mishty-ghor-sylhet')),
      findsOneWidget,
    );
  });
  testWidgets(
    'view opens selected sample inside records; unavailable culture record provides feedback',
    (tester) async {
      await open(tester, _directory);
      await tap(tester, find.byKey(Key('record-view-$_estate')));
      expect(appRouter.routeInformationProvider.value.uri.path, _directory);
      expect(
        appRouter.routeInformationProvider.value.uri.queryParameters['record'],
        _estate,
      );
      expect(find.byKey(const Key('record-preview')), findsNothing);
      appRouter.go(_directory);
      await tester.pumpAndSettle();
      await tap(
        tester,
        find.byKey(const Key('record-view-khasi-seng-kut-snem')),
      );
      expect(appRouter.routeInformationProvider.value.uri.path, _directory);
      expect(find.textContaining('Seng Kut Snem detail'), findsOneWidget);
    },
  );
  testWidgets(
    'opening language selection preserves direct edit route and query',
    (tester) async {
      await open(tester, '${_edit(_estate)}?review=4b', opening: true);
      expect(find.byKey(const Key('choose-bn')), findsOneWidget);
      await tester.tap(find.byKey(const Key('choose-bn')));
      await tester.pumpAndSettle();
      expect(
        appRouter.routeInformationProvider.value.uri.toString(),
        legacyRecordDestination(
          Uri.parse('${_edit(_estate)}?review=4b'),
          _estate,
          editing: true,
        ),
      );
      expect(
        textOf(tester, _field(RecordField.title)),
        records.find(_estate)!.fields[RecordField.title],
      );
    },
  );
  for (final id in [
    'prithimpasha-zamindar-bari',
    'shah-jalal-dargah-complex',
    'ali-amjad-clock-keane-bridge',
    'irabati-panthashala',
    'gopal-mishty-ghor-sylhet',
    'sylheti-dhamail',
    'khasi-seng-kut-snem',
  ]) {
    testWidgets(
      '$id edit has exact raw fields, registered photograph and read-only status',
      (tester) async {
        await open(tester, _edit(id), locale: 'bn');
        final record = records.find(id)!;
        for (final field in RecordField.values) {
          expect(textOf(tester, _field(field)), record.fields[field]);
        }
        final photo = tester.widget<Image>(find.byKey(Key('record-photo-$id')));
        expect(
          (photo.image as AssetImage).assetName,
          heritage.images[record.imageId]!.assetPath,
        );
        expect(
          photo.fit,
          record.imageFit == 'contain' ? BoxFit.contain : BoxFit.cover,
        );
        expect(find.byType(DropdownButtonFormField<String>), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }
  testWidgets('unknown ID is recoverable without an editor or sticky actions', (
    tester,
  ) async {
    await open(tester, _edit('unknown'));
    expect(find.text('Heritage record not available'), findsOneWidget);
    expect(find.byKey(const Key('record-preview')), findsNothing);
    await tap(tester, find.text('Back to Heritage Records'));
    expect(appRouter.routeInformationProvider.value.uri.path, _directory);
  });
  testWidgets(
    'unchanged fields or note alone cannot create preview; required errors focus title',
    (tester) async {
      await open(tester, _edit(_estate));
      await preview(tester);
      expect(
        find.text('No field changes to preview. Edit a record field first.'),
        findsOneWidget,
      );
      await enter(
        tester,
        find.byKey(const Key('record-change-note')),
        'Note only',
      );
      await preview(tester);
      expect(find.byType(Dialog), findsNothing);
      await enter(tester, _field(RecordField.title), '  ');
      await enter(tester, _field(RecordField.description), '');
      await preview(tester);
      expect(find.text('Enter an English title.'), findsOneWidget);
      expect(find.text('Enter a short description.'), findsOneWidget);
      expect(
        tester.widget<TextField>(_field(RecordField.title)).focusNode!.hasFocus,
        isTrue,
      );
      await language(tester, 'bn');
      expect(textOf(tester, _field(RecordField.title)), '  ');
      expect(find.text('Enter an English title.'), findsNothing);
      expect(find.byType(Dialog), findsNothing);
    },
  );
  testWidgets(
    'confirmation supports Escape and cancellation, then literal immutable result; no citizen store access',
    (tester) async {
      final drafts = _DraftGuard(), bookmarks = _BookmarkGuard();
      final original = records.find(_estate)!;
      final originalAlt = heritage.images[original.imageId]!.alt;
      await open(tester, _edit(_estate), drafts: drafts, bookmarks: bookmarks);
      await enter(tester, _field(RecordField.title), 'Explore');
      await enter(tester, _field(RecordField.alt), ' Literal বাংলা alt ');
      await enter(
        tester,
        find.byKey(const Key('record-change-note')),
        '  Explore বাংলা note  ',
      );
      await language(tester, 'bn');
      expect(textOf(tester, _field(RecordField.title)), 'Explore');
      expect(textOf(tester, _field(RecordField.alt)), ' Literal বাংলা alt ');
      await language(tester, 'en');
      expect(textOf(tester, _field(RecordField.title)), 'Explore');
      expect(textOf(tester, _field(RecordField.alt)), ' Literal বাংলা alt ');
      await language(tester, 'bn');
      await preview(tester);
      expect(find.byType(Dialog), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(Dialog),
          matching: find.text('Explore'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(Dialog),
          matching: find.text('  Explore বাংলা note  '),
        ),
        findsOneWidget,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
      final previewButton = find.descendant(
        of: find.byKey(const Key('record-preview')),
        matching: find.byType(TextButton),
      );
      expect(
        tester.widget<TextButton>(previewButton).focusNode!.hasFocus,
        isTrue,
      );
      await preview(tester);
      await tap(tester, find.byKey(const Key('record-confirm-back')));
      expect(textOf(tester, _field(RecordField.title)), 'Explore');
      await preview(tester);
      await tap(tester, find.byKey(const Key('record-confirm')));
      expect(find.byType(Dialog), findsNothing);
      expect(find.byKey(const Key('record-preview')), findsNothing);
      expect(find.text('Explore'), findsOneWidget);
      expect(find.text('  Explore বাংলা note  '), findsOneWidget);
      expect(original.fields[RecordField.title], 'Prithimpasha Zamindar Bari');
      expect(heritage.images[original.imageId]!.alt, originalAlt);
      expect(drafts.accesses + bookmarks.accesses, 0);
      await tap(tester, find.byKey(const Key('record-edit-again')));
      expect(textOf(tester, _field(RecordField.title)), 'Explore');
      expect(
        textOf(tester, find.byKey(const Key('record-change-note'))),
        '  Explore বাংলা note  ',
      );
      await tap(tester, find.byKey(const Key('record-cancel')));
      await tap(tester, find.byKey(Key('record-edit-$_estate')));
      expect(
        textOf(tester, _field(RecordField.title)),
        'Prithimpasha Zamindar Bari',
      );
      expect(textOf(tester, find.byKey(const Key('record-change-note'))), '');
      expect(drafts.accesses + bookmarks.accesses, 0);
    },
  );
  testWidgets(
    'barrier and native back dismiss preview without discarding form',
    (tester) async {
      await open(tester, _edit(_estate));
      await enter(tester, _field(RecordField.title), 'Local proposal');
      await preview(tester);
      await tester.tapAt(const Offset(2, 2));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
      await preview(tester);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
      expect(textOf(tester, _field(RecordField.title)), 'Local proposal');
    },
  );
  testWidgets(
    'localized loading failure retries fixture without accessing citizen storage',
    (tester) async {
      final repo = _RetryRepository(records);
      await open(tester, _directory, locale: 'bn', repository: repo);
      expect(
        find.text('স্থানীয় ঐতিহ্যের রেকর্ডগুলো লোড করা যায়নি।'),
        findsOneWidget,
      );
      await tester.tap(
        find.text(
          translated('Try again', lookupAppLocalizations(const Locale('bn'))),
        ),
      );
      await tester.pumpAndSettle();
      expect(repo.calls, 2);
      expect(find.byKey(Key('record-card-$_estate')), findsOneWidget);
    },
  );
  for (final locale in ['en', 'bn']) {
    for (final scale in [1.0, 1.3, 2.0]) {
      for (final route in [_directory, _edit(_estate)]) {
        testWidgets(
          '$route 320px $locale ${scale}x all scroll positions have no overflow',
          (tester) async {
            await open(
              tester,
              route,
              locale: locale,
              scale: scale,
              size: const Size(320, 844),
            );
            expect(tester.takeException(), isNull);
            expect(find.byKey(const Key('record-footer')), findsOneWidget);
            expect(
              find.descendant(
                of: find.byKey(const Key('record-footer')),
                matching: find.byType(ColoredBox),
              ),
              findsNothing,
            );
            final scroll = find.byKey(const Key('admin-scroll'));
            for (var step = 0; step < 14; step++) {
              await tester.drag(scroll, const Offset(0, -650));
              await tester.pumpAndSettle();
              expect(tester.takeException(), isNull);
            }
            if (route != _directory) {
              expect(
                tester.getRect(find.byKey(const Key('record-preview'))).bottom,
                lessThanOrEqualTo(844),
              );
              await enter(
                tester,
                _field(RecordField.title),
                'Keyboard proposal',
              );
              tester.view.viewInsets = const FakeViewPadding(bottom: 300);
              addTearDown(tester.view.resetViewInsets);
              await tester.pumpAndSettle();
              expect(tester.takeException(), isNull);
              expect(
                tester.getRect(find.byKey(const Key('record-preview'))).bottom,
                lessThanOrEqualTo(544),
              );
            }
          },
        );
      }
    }
  }
  for (final width in [540.0, 820.0, 1280.0]) {
    for (final route in [_directory, _edit(_estate)]) {
      testWidgets('$route ${width}px Bangla 200% remains contained', (
        tester,
      ) async {
        await open(
          tester,
          route,
          locale: 'bn',
          scale: 2,
          size: Size(width, 900),
        );
        expect(tester.takeException(), isNull);
        await tester.drag(
          find.byKey(const Key('admin-scroll')),
          const Offset(0, -50000),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }
}
