import 'dart:convert';
import 'package:file_selector/file_selector.dart';
import 'package:digital_heritage_app/app.dart';
import 'package:digital_heritage_app/data/account_repository.dart';
import 'package:digital_heritage_app/data/contribution_repository.dart';
import 'package:digital_heritage_app/data/draft_store.dart';
import 'package:digital_heritage_app/data/evidence_picker.dart';
import 'package:digital_heritage_app/data/heritage_repository.dart';
import 'package:digital_heritage_app/data/models.dart';
import 'package:digital_heritage_app/data/providers.dart';
import 'package:digital_heritage_app/features/workspace/account_contributions.dart';
import 'package:digital_heritage_app/features/workspace/private_video_controls.dart';
import 'package:digital_heritage_app/l10n/heritage_localizations.dart';
import 'package:digital_heritage_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'contribution_test_support.dart';
import 'localized_test_support.dart';

class _Drafts implements ContributionDraftStore {
  int saves = 0;
  ContributionDraft? draft;
  @override
  Future<DraftReadResult> load() async => DraftReadResult(draft: draft);
  @override
  Future<bool> save(
    ContributionDraft draft, {
    bool replaceInvalid = false,
  }) async {
    this.draft = draft;
    saves++;
    return true;
  }

  @override
  Future<bool> clear() async {
    draft = null;
    return true;
  }
}

void main() {
  late HeritageCatalog catalog;
  late TestContributionGateway gateway;
  late TestCitizenAccounts accounts;
  late _Drafts drafts;
  setUpAll(() async {
    catalog = await FixtureHeritageRepository().loadCatalog();
  });
  setUp(() {
    gateway = TestContributionGateway();
    accounts = TestCitizenAccounts(gateway);
    drafts = _Drafts();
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
    List<XFile> files = const [],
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
          draftStoreProvider.overrideWithValue(drafts),
          accountRepositoryProvider.overrideWithValue(accounts),
          contributionGatewayProvider.overrideWithValue(gateway),
          evidencePickerProvider.overrideWithValue((kind) async => files),
        ],
        child: const DigitalHeritageApp(),
      ),
    );
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(
      tester.element(find.byType(DigitalHeritageApp)),
    );
  }

  Future<void> click(WidgetTester tester, String label) async {
    final finder = find.text(label).last;
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> chooseLocation(WidgetTester tester) async {
    final dropdown = find.byType(DropdownButtonFormField<String>).last;
    await tester.ensureVisible(dropdown);
    await tester.tap(dropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Jaintiapur').last);
    await tester.pumpAndSettle();
  }

  testWidgets(
    'signed-out direct link retains target query and reads no private data',
    (tester) async {
      gateway.userId = null;
      await open(tester, '/submission-status?id=$submissionId');
      expect(
        find.text('Sign in to view account contributions'),
        findsOneWidget,
      );
      expect(gateway.calls, isEmpty);
      await click(tester, 'Sign In / Register');
      expect(
        appRouter.routeInformationProvider.value.uri.queryParameters['next'],
        '/submission-status?id=$submissionId',
      );
    },
  );
  testWidgets(
    'real account list and status display literal text and citizen feedback',
    (tester) async {
      gateway.state = 'CHANGES_REQUESTED';
      await open(tester, '/my-submissions');
      expect(find.text('Citizen literal title'), findsOneWidget);
      await click(tester, 'View Submission Status');
      expect(
        appRouter.routeInformationProvider.value.uri.queryParameters['id'],
        submissionId,
      );
      expect(find.text('Please add local context.'), findsOneWidget);
      expect(find.text('Historical text to preserve'), findsOneWidget);
      expect(find.text('Changes Requested'), findsOneWidget);
    },
  );
  for (final code in ['en', 'bn']) {
    testWidgets('Empty submission status guides users to Add in $code', (
      tester,
    ) async {
      gateway.empty = true;
      final container = await open(tester, '/submission-status');
      container.read(localeProvider.notifier).choose(code);
      await tester.pumpAndSettle();
      final m = lookupAppLocalizations(Locale(code));
      expect(find.text(m.polishFirstSubmissionTitle), findsOneWidget);
      expect(find.text(m.polishFirstSubmissionBody), findsOneWidget);
      final action = find.text(translated('Add Heritage', m));
      await tester.ensureVisible(action);
      await tester.pumpAndSettle();
      await tester.tap(action);
      await tester.pumpAndSettle();
      expect(appRouter.routeInformationProvider.value.uri.path, '/add');
    });
  }

  testWidgets(
    'new account draft is blank, stays local until explicit account save',
    (tester) async {
      await open(tester, '/add');
      final fields = find.byType(TextFormField);
      expect(
        tester.widget<TextFormField>(fields.first).controller!.text,
        isEmpty,
      );
      await tester.enterText(fields.first, 'My own heritage');
      expect(find.text('Account Contributions'), findsNothing);
      final toggle = find.byType(Switch);
      await tester.ensureVisible(toggle);
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('heritage-bearer-name')),
        'Community narrator',
      );
      await tester.enterText(
        find.byKey(const Key('heritage-bearer-words')),
        'আমাদের গ্রামের কথা\nSecond line.',
      );
      await tester.pump(const Duration(milliseconds: 800));
      await tester.pumpAndSettle();
      expect(drafts.saves, greaterThan(0));
      expect(
        drafts.draft?.traditionBearer,
        'Community narrator\n\nআমাদের গ্রামের কথা\nSecond line.',
      );
      expect(
        gateway.calls.where((v) => v.$1.contains('submission_draft')),
        isEmpty,
      );
      await chooseLocation(tester);
      await click(tester, 'Save account draft');
      expect(gateway.content['title'], 'My own heritage');
      expect(gateway.content['hasTraditionBearer'], isTrue);
      expect(gateway.content['traditionBearer'], drafts.draft?.traditionBearer);
      expect(gateway.content['mediaIds'], isEmpty);
      expect(gateway.evidence, isEmpty);
    },
  );
  testWidgets('remote correction never overwrites the shared offline draft', (
    tester,
  ) async {
    gateway.state = 'CHANGES_REQUESTED';
    gateway.content['hasTraditionBearer'] = true;
    gateway.content['traditionBearer'] =
        'Community narrator\n\nRemember the old bridge.';
    await open(tester, '/add?submission=$submissionId');
    final words = find.byKey(const Key('heritage-bearer-words'));
    expect(
      tester.widget<TextFormField>(words).controller!.text,
      'Remember the old bridge.',
    );
    await tester.enterText(words, 'Remember the old bridge and market.');
    expect(
      tester
          .widget<TextFormField>(find.byType(TextFormField).first)
          .controller!
          .text,
      'Citizen literal title',
    );
    await tester.enterText(find.byType(TextFormField).first, 'Corrected title');
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pumpAndSettle();
    expect(drafts.saves, 0);
    await click(tester, 'Save account draft');
    expect(gateway.content['title'], 'Corrected title');
    expect(gateway.content['history'], 'Historical text to preserve');
    expect(
      gateway.content['traditionBearer'],
      'Community narrator\n\nRemember the old bridge and market.',
    );
    expect(gateway.content['geography'], geography);
    expect(gateway.state, 'CHANGES_REQUESTED');
    expect(drafts.saves, 0);
  });
  testWidgets(
    'submit requires explicit confirmation; corrections explicitly resubmit',
    (tester) async {
      gateway.state = 'CHANGES_REQUESTED';
      await open(tester, '/add?submission=$submissionId');
      await click(tester, 'Resubmit for Review');
      expect(find.byType(AlertDialog), findsOneWidget);
      await click(tester, 'Cancel');
      expect(gateway.state, 'CHANGES_REQUESTED');
      await click(tester, 'Resubmit for Review');
      await click(tester, 'Submit for Review');
      expect(gateway.state, 'SUBMITTED');
      final transition = gateway.calls.lastWhere(
        (v) => v.$1 == 'transition_submission',
      );
      expect(transition.$2['p_version'], 2);
      expect(transition.$2['p_next'], 'SUBMITTED');
      expect(find.text('Submitted'), findsOneWidget);
      expect(drafts.saves, 0);
    },
  );
  testWidgets('blank submission is blocked before any server mutation', (
    tester,
  ) async {
    await open(tester, '/add');
    await click(tester, 'Submit for Review');
    expect(
      find.text(
        'Add a title, description, place type and enabled pilot location before submitting.',
      ),
      findsOneWidget,
    );
    expect(
      gateway.calls.where((v) => v.$1 == 'create_submission_draft'),
      isEmpty,
    );
  });
  testWidgets(
    'uncertain save freezes editor and retries identical key exactly once',
    (tester) async {
      await open(tester, '/add?submission=$submissionId');
      gateway.failAfterCommit = true;
      await click(tester, 'Save account draft');
      expect(find.text('Retry pending request'), findsOneWidget);
      final original = gateway.calls.last.$2['p_key'];
      expect(gateway.version, 2);
      await click(tester, 'Retry pending request');
      expect(
        gateway.calls
            .lastWhere((v) => v.$1 == 'update_submission_draft')
            .$2['p_key'],
        original,
      );
      expect(gateway.version, 2);
      expect(find.text('Retry pending request'), findsNothing);
    },
  );
  testWidgets(
    'switching language keeps raw account inputs and selected geography',
    (tester) async {
      final container = await open(tester, '/add?submission=$submissionId');
      await tester.enterText(
        find.byType(TextFormField).first,
        'Literal Bangla বাংলা',
      );
      container.read(localeProvider.notifier).choose('bn');
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextFormField>(find.byType(TextFormField).first)
            .controller!
            .text,
        'Literal Bangla বাংলা',
      );
      await click(tester, 'অ্যাকাউন্টে খসড়া সংরক্ষণ করুন');
      expect(gateway.content['title'], 'Literal Bangla বাংলা');
      expect(gateway.content['geography'], geography);
    },
  );
  testWidgets(
    'logout hides remote form and suppresses all prior private content',
    (tester) async {
      await open(tester, '/add?submission=$submissionId');
      await accounts.signOut();
      await tester.pumpAndSettle();
      expect(find.byType(TextFormField), findsNothing);
      expect(find.text('Account changed'), findsOneWidget);
      expect(find.text('Citizen literal title'), findsNothing);
    },
  );
  testWidgets('invalid status id returns safe error without sample fallback', (
    tester,
  ) async {
    await open(tester, '/submission-status?id=not-a-valid-id');
    expect(
      find.text(
        'This contribution is unavailable or does not belong to your account.',
      ),
      findsOneWidget,
    );
    expect(gateway.calls, isEmpty);
  });
  testWidgets(
    'private upload requires consent, retries lost completion and detaches',
    (tester) async {
      final bytes = base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+a5z8AAAAASUVORK5CYII=',
      );
      await open(
        tester,
        '/add?submission=$submissionId',
        files: [
          XFile.fromData(
            bytes,
            path: 'own.png',
            name: 'own.png',
            mimeType: 'image/png',
          ),
        ],
      );
      await click(tester, 'Photo');
      expect(gateway.uploadCount, 0);
      await click(tester, 'Upload privately: own.png');
      final dialog = find.byType(AlertDialog);
      expect(dialog, findsOneWidget);
      final uploadButton = find.descendant(
        of: dialog,
        matching: find.byType(FilledButton),
      );
      expect(tester.widget<FilledButton>(uploadButton).onPressed, isNull);
      final field = find
          .descendant(of: dialog, matching: find.byType(TextField))
          .first;
      await tester.enterText(field, 'My private photo');
      await tester.tap(find.byType(CheckboxListTile));
      await tester.pumpAndSettle();
      gateway.loseResponseOn = 'complete_evidence_upload';
      await click(tester, 'Upload privately');
      expect(find.text('Retry pending request'), findsOneWidget);
      await click(tester, 'Retry pending request');
      expect(gateway.content['mediaIds'], [mediaId]);
      expect(gateway.uploadCount, 1);
      expect(gateway.evidence.single['rightsStatus'], 'prototype-only');
      expect(gateway.evidence.single['validationState'], 'UNVALIDATED');
      await click(tester, 'Remove from account draft');
      expect(gateway.content['mediaIds'], isEmpty);
      expect(gateway.version, 3);
    },
  );
  for (final language in ['en', 'bn']) {
    for (final extension in ['mp4', 'webm']) {
      testWidgets(
        'private $extension upload, reopen and removal in $language',
        (tester) async {
          final bytes = extension == 'mp4' ? mp4Bytes() : webmBytes();
          final container = await open(
            tester,
            '/add?submission=$submissionId',
            files: [
              XFile.fromData(
                bytes,
                name: 'own.$extension',
                path: 'own.$extension',
                mimeType: 'video/$extension',
              ),
            ],
          );
          container.read(localeProvider.notifier).choose(language);
          await tester.pumpAndSettle();
          String label(String en) =>
              translated(en, lookupAppLocalizations(Locale(language)));
          await click(tester, label('Video'));
          expect(gateway.uploadCount, 0);
          final upload = find.widgetWithText(
            OutlinedButton,
            '${label('Upload privately')}: own.$extension',
          );
          await tester.ensureVisible(upload);
          await tester.pumpAndSettle();
          await tester.tap(upload);
          await tester.pumpAndSettle();
          final dialog = find.byType(AlertDialog);
          await tester.enterText(
            find.descendant(of: dialog, matching: find.byType(TextField)).first,
            'My private clip',
          );
          await tester.tap(find.byType(CheckboxListTile));
          await tester.pumpAndSettle();
          await tester.tap(
            find.descendant(of: dialog, matching: find.byType(FilledButton)),
          );
          await tester.pumpAndSettle();
          expect(gateway.uploadCount, 1);
          expect(gateway.content['mediaIds'], [mediaId]);
          expect(
            gateway.evidence.single['declaredMimeType'],
            'video/$extension',
          );
          await click(tester, label('View Submission Status'));
          container.read(localeProvider.notifier).choose('en');
          await tester.pumpAndSettle();
          await click(tester, 'Open private evidence');
          expect(find.byType(PrivateVideoControls), findsOneWidget);
          expect(gateway.uploadCount, 1);
          await click(tester, 'Edit account draft');
          await click(tester, 'Remove from account draft');
          expect(gateway.content['mediaIds'], isEmpty);
        },
      );
    }
  }
  testWidgets(
    'cancelled video selection leaves the draft and server unchanged',
    (tester) async {
      await open(tester, '/add?submission=$submissionId');
      await click(tester, 'Video');
      expect(gateway.uploadCount, 0);
      expect(gateway.evidence, isEmpty);
      expect(
        gateway.calls.where((v) => v.$1 == 'reserve_evidence_upload'),
        isEmpty,
      );
    },
  );
  for (final language in ['en', 'bn']) {
    testWidgets(
      'video attachment controls fit 320px at 200% text in $language',
      (tester) async {
        final container = await open(
          tester,
          '/add?submission=$submissionId',
          width: 320,
          scale: 2,
        );
        container.read(localeProvider.notifier).choose(language);
        await tester.pumpAndSettle();
        final video = find.text(language == 'en' ? 'Video' : 'ভিডিও');
        await tester.ensureVisible(video);
        await tester.pumpAndSettle();
        expect(video, findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
  testWidgets(
    'lost submit response retries only the frozen transition, not a second save',
    (tester) async {
      await open(tester, '/add?submission=$submissionId');
      gateway.loseResponseOn = 'transition_submission';
      await click(tester, 'Submit for Review');
      await click(tester, 'Submit for Review');
      expect(gateway.state, 'SUBMITTED');
      expect(gateway.version, 3);
      final writes = gateway.calls
          .where((v) => v.$1 == 'update_submission_draft')
          .length;
      final key = gateway.calls
          .lastWhere((v) => v.$1 == 'transition_submission')
          .$2['p_key'];
      await click(tester, 'Retry pending request');
      expect(
        gateway.calls.where((v) => v.$1 == 'update_submission_draft').length,
        writes,
      );
      expect(
        gateway.calls
            .lastWhere((v) => v.$1 == 'transition_submission')
            .$2['p_key'],
        key,
      );
      expect(gateway.version, 3);
      expect(find.text('Submitted'), findsOneWidget);
    },
  );
  for (final width in [320.0, 540.0, 820.0, 1280.0]) {
    testWidgets(
      'connected status at ${width}px and 200% text has no overflow',
      (tester) async {
        final container = await open(
          tester,
          '/submission-status?id=$submissionId',
          width: width,
          scale: 2,
        );
        container.read(localeProvider.notifier).choose('bn');
        await tester.pumpAndSettle();
        await tester.drag(
          find.byKey(const Key('workspace-scroll')),
          const Offset(0, -700),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byType(LiteralContributionText), findsWidgets);
      },
    );
  }
}
