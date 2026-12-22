import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:digital_heritage_app/features/workspace/private_video_controls.dart';
import 'package:digital_heritage_app/app.dart';
import 'package:digital_heritage_app/data/account_repository.dart';
import 'package:digital_heritage_app/data/contribution_repository.dart';
import 'package:digital_heritage_app/data/heritage_repository.dart';
import 'package:digital_heritage_app/data/models.dart';
import 'package:digital_heritage_app/data/providers.dart';
import 'package:digital_heritage_app/l10n/heritage_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'connected_review_test_support.dart';
import 'contribution_test_support.dart';
import 'localized_test_support.dart';

void main() {
  late HeritageCatalog catalog;
  late ReviewTestGateway gateway;
  late ReviewTestAccounts accounts;
  setUpAll(() async {
    catalog = await FixtureHeritageRepository().loadCatalog();
  });
  setUp(() {
    gateway = ReviewTestGateway();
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

  Future<void> click(WidgetTester tester, String label) async {
    final finder = find.text(label).last;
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

  testWidgets(
    'signed-out deep review link preserves the route/query and issues no private RPC',
    (tester) async {
      gateway.userId = null;
      await open(tester, '/admin/review-queue/$submissionId?review=live');
      expect(find.text('Sign in to review'), findsOneWidget);
      expect(gateway.calls, isEmpty);
      await click(tester, 'Sign In');
      expect(
        appRouter.routeInformationProvider.value.uri.queryParameters['next'],
        '/admin/review-queue/$submissionId?review=live',
      );
    },
  );
  testWidgets(
    'citizens cannot query or decide, even by directly opening a review URL',
    (tester) async {
      gateway.role = 'USER';
      await open(tester, '/admin/review-queue/$submissionId');
      expect(find.text('Admin access required'), findsOneWidget);
      expect(gateway.calls, isEmpty);
      expect(find.byKey(const Key('live-decision-begin')), findsNothing);
    },
  );
  testWidgets(
    'account home points to live review without invented totals or scope',
    (tester) async {
      await open(tester, '/admin');
      expect(find.text('Account review is connected'), findsNothing);
      expect(
        find.text(
          'Review actions are sent only after your explicit confirmation. Verification and publication remain separate.',
        ),
        findsNothing,
      );
      expect(find.text('No scope assigned'), findsNothing);
      expect(find.byKey(const Key('live-queue-search')), findsOneWidget);
      expect(find.text('Citizen literal title'), findsOneWidget);
      expect(find.byTooltip('Refresh queue'), findsOneWidget);
    },
  );
  testWidgets(
    'review queue only offers another page when a sixth record exists',
    (tester) async {
      final rows = [
        for (var index = 1; index <= 6; index++)
          {
            'id':
                '20000000-0000-4000-8000-${index.toString().padLeft(12, '0')}',
            'state': 'SUBMITTED',
            'version': 1,
            'createdAt': '2026-11-27T01:00:00Z',
          },
      ];
      gateway.queueRows = rows.take(5).toList();
      await open(tester, '/admin');
      expect(find.text('Next'), findsNothing);
      expect(find.text('Previous'), findsNothing);
      gateway.queueRows = rows;
      final refresh = find.byKey(const Key('refresh-review-queue'));
      await tester.ensureVisible(refresh);
      await tester.tap(refresh);
      await tester.pumpAndSettle();
      expect(find.text('Next'), findsOneWidget);
      expect(find.text('Previous'), findsNothing);
      expect(find.byKey(Key('live-review-${rows.last['id']}')), findsNothing);
    },
  );
  testWidgets(
    'live queue searches/filtering stay page-local and survive language changes',
    (tester) async {
      gateway.content = {
        ...gateway.content,
        'title': 'ধামাইল Citizen contribution',
      };
      final container = await open(tester, '/admin/review-queue?keep=yes');
      expect(find.text('ধামাইল Citizen contribution'), findsOneWidget);
      await type(tester, 'live-queue-search', 'ধামাইল');
      expect(find.text('ধামাইল Citizen contribution'), findsOneWidget);
      container.read(localeProvider.notifier).choose('bn');
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('live-queue-search')))
            .controller!
            .text,
        'ধামাইল',
      );
      expect(appRouter.routeInformationProvider.value.uri.query, 'keep=yes');
      container.read(localeProvider.notifier).choose('en');
      await tester.pumpAndSettle();
      await click(tester, 'Food');
      expect(find.text('No submissions on this queue page'), findsOneWidget);
      await click(tester, 'Clear Filters');
      expect(find.text('ধামাইল Citizen contribution'), findsOneWidget);
    },
  );
  testWidgets('browser/native back retains the current queue filters', (
    tester,
  ) async {
    await open(tester, '/admin/review-queue');
    await type(tester, 'live-queue-search', 'Citizen');
    await click(tester, 'Review Contribution');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('live-queue-search')))
          .controller!
          .text,
      'Citizen',
    );
  });
  testWidgets('empty and denied live data never fall back to dummy records', (
    tester,
  ) async {
    gateway.empty = true;
    await open(tester, '/admin/review-queue');
    expect(find.text('No submissions on this queue page'), findsOneWidget);
    expect(find.text('Sample contribution — preview only.'), findsNothing);
    gateway.denyRead = true;
    appRouter.go('/admin/review-queue/$submissionId');
    await tester.pumpAndSettle();
    expect(
      find.text(
        'This submission is unavailable, outside your review area, or belongs to your own account.',
      ),
      findsOneWidget,
    );
    expect(find.text('Citizen literal title'), findsNothing);
  });
  testWidgets('a retired sample opens the live queue without reviewing it', (
    tester,
  ) async {
    await open(tester, '/admin/review-queue/example-review?preview=samples');
    expect(appRouter.routeInformationProvider.value.uri.toString(), '/admin');
    expect(find.text('Citizen literal title'), findsOneWidget);
    expect(find.text('Sample contribution — preview only.'), findsNothing);
    expect(
      gateway.calls.where((v) => v.$1 == 'transition_submission'),
      isEmpty,
    );
  });
  testWidgets(
    'begin review requires confirmation; cancellation keeps notes and sends nothing',
    (tester) async {
      final container = await open(tester, '/admin/review-queue/$submissionId');
      await type(tester, 'live-internal-note', 'Private বাংলা');
      await click(tester, 'Begin Review');
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Private বাংলা'),
        ),
        findsOneWidget,
      );
      await click(tester, 'Keep reviewing');
      expect(gateway.state, 'SUBMITTED');
      expect(
        gateway.calls.where((v) => v.$1 == 'transition_submission'),
        isEmpty,
      );
      container.read(localeProvider.notifier).choose('bn');
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('live-internal-note')))
            .controller!
            .text,
        'Private বাংলা',
      );
      container.read(localeProvider.notifier).choose('en');
      await tester.pumpAndSettle();
      await click(tester, 'Begin Review');
      await click(tester, 'Confirm Review Decision');
      expect(gateway.state, 'UNDER_REVIEW');
      expect(find.text('Private বাংলা'), findsOneWidget);
    },
  );
  testWidgets(
    'changes/rejection need citizen feedback, not just an internal note',
    (tester) async {
      gateway.state = 'UNDER_REVIEW';
      await open(tester, '/admin/review-queue/$submissionId');
      await type(tester, 'live-internal-note', 'Private reason only');
      await click(tester, 'Request Changes');
      expect(find.byType(AlertDialog), findsNothing);
      expect(
        gateway.calls.where((v) => v.$1 == 'transition_submission'),
        isEmpty,
      );
      await type(tester, 'live-citizen-feedback', 'Please add the local name.');
      await click(tester, 'Request Changes');
      await click(tester, 'Confirm Review Decision');
      expect(gateway.state, 'CHANGES_REQUESTED');
      expect(
        gateway.reviews.single['citizenMessage'],
        'Please add the local name.',
      );
      expect(gateway.reviews.single['internalNote'], 'Private reason only');
      expect(find.byKey(const Key('live-decision-approve')), findsNothing);
    },
  );
  for (final action in [
    ('Approve Contribution', 'APPROVED'),
    ('Reject Contribution', 'REJECTED'),
  ]) {
    testWidgets(
      '${action.$1} writes only after confirmation and exposes no publication control',
      (tester) async {
        gateway.state = 'UNDER_REVIEW';
        await open(tester, '/admin/review-queue/$submissionId');
        await type(tester, 'live-citizen-feedback', 'Citizen-visible reason');
        await click(tester, action.$1);
        expect(gateway.state, 'UNDER_REVIEW');
        await click(tester, 'Confirm Review Decision');
        expect(gateway.state, action.$2);
        expect(find.byKey(const Key('live-decision-approve')), findsNothing);
        expect(find.text('Publish'), findsNothing);
        expect(find.text('Verified'), findsNothing);
      },
    );
  }
  testWidgets(
    'stale versions keep notes and block new actions until the latest snapshot is reloaded',
    (tester) async {
      gateway.state = 'UNDER_REVIEW';
      await open(tester, '/admin/review-queue/$submissionId');
      await type(tester, 'live-citizen-feedback', 'Keep this explanation');
      gateway.version = 2;
      await click(tester, 'Approve Contribution');
      await click(tester, 'Confirm Review Decision');
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('live-citizen-feedback')))
            .controller!
            .text,
        'Keep this explanation',
      );
      expect(
        tester
            .widget<TextButton>(find.byKey(const Key('live-decision-approve')))
            .onPressed,
        isNull,
      );
      await click(tester, 'Reload submission');
      expect(
        tester
            .widget<TextButton>(find.byKey(const Key('live-decision-approve')))
            .onPressed,
        isNotNull,
      );
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('live-citizen-feedback')))
            .controller!
            .text,
        'Keep this explanation',
      );
    },
  );
  testWidgets(
    'uncertain decisions freeze fields and replay the same key/version exactly once',
    (tester) async {
      gateway.state = 'UNDER_REVIEW';
      gateway.loseResponseOn = 'transition_submission';
      final container = await open(tester, '/admin/review-queue/$submissionId');
      await type(tester, 'live-citizen-feedback', 'Citizen literal feedback');
      await type(tester, 'live-internal-note', 'Internal literal note');
      await click(tester, 'Request Changes');
      await click(tester, 'Confirm Review Decision');
      final payload = jsonEncode(
        gateway.calls.lastWhere((v) => v.$1 == 'transition_submission').$2,
      );
      expect(find.text('Retry pending decision'), findsOneWidget);
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('live-citizen-feedback')))
            .enabled,
        isFalse,
      );
      container.read(localeProvider.notifier).choose('bn');
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('live-internal-note')))
            .controller!
            .text,
        'Internal literal note',
      );
      container.read(localeProvider.notifier).choose('en');
      await tester.pumpAndSettle();
      await click(tester, 'Retry pending decision');
      expect(gateway.reviews.length, 1);
      expect(gateway.version, 2);
      expect(
        jsonEncode(
          gateway.calls.lastWhere((v) => v.$1 == 'transition_submission').$2,
        ),
        payload,
      );
      expect(find.text('Retry pending decision'), findsNothing);
    },
  );
  testWidgets(
    'revoked access hides cached private content after a denied decision',
    (tester) async {
      await open(tester, '/admin/review-queue/$submissionId');
      gateway.denyDecision = true;
      gateway.denyRead = true;
      await click(tester, 'Begin Review');
      await click(tester, 'Confirm Review Decision');
      expect(find.text('Citizen literal title'), findsNothing);
      expect(find.byKey(const Key('live-internal-note')), findsNothing);
      expect(
        find.text(
          'This submission is unavailable, outside your review area, or belongs to your own account.',
        ),
        findsWidgets,
      );
    },
  );
  testWidgets(
    'logout closes the confirmation dialog, hides notes and sends no review',
    (tester) async {
      await open(tester, '/admin/review-queue/$submissionId');
      await type(tester, 'live-internal-note', 'Secret in pending dialog');
      await click(tester, 'Begin Review');
      await accounts.signOut();
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('Secret in pending dialog'), findsNothing);
      expect(find.text('Citizen literal title'), findsNothing);
      expect(
        gateway.calls.where((v) => v.$1 == 'transition_submission'),
        isEmpty,
      );
    },
  );
  testWidgets(
    'review evidence is read-only and requires fresh metadata authorization',
    (tester) async {
      gateway.content = {
        ...gateway.content,
        'mediaIds': [mediaId],
      };
      gateway.evidence.add(evidenceJson(state: 'UPLOADED'));
      // Invalid bytes produce safe feedback instead of opening a private image.
      gateway.stored['$citizenId/$mediaId/evidence.bin'] = base64Decode('AQID');
      await open(tester, '/admin/review-queue/$submissionId');
      expect(find.text('A private photograph'), findsOneWidget);
      expect(find.text('Remove from account draft'), findsNothing);
      await click(tester, 'Open private evidence');
      expect(
        find.text(
          'The private evidence did not pass file checks. No file was opened.',
        ),
        findsOneWidget,
      );
      expect(gateway.uploadCount, 0);
    },
  );
  for (final extension in ['mp4', 'webm']) {
    testWidgets(
      'Admin opens submitted $extension with fresh authorization and no write',
      (tester) async {
        final bytes = extension == 'mp4' ? mp4Bytes() : webmBytes();
        gateway.content = {
          ...gateway.content,
          'mediaIds': [mediaId],
        };
        gateway.evidence.add({
          ...evidenceJson(state: 'UPLOADED'),
          'originalName': 'field.$extension',
          'declaredMimeType': 'video/$extension',
          'declaredBytes': bytes.length,
          'uploaderSha256': sha256.convert(bytes).toString(),
        });
        gateway.stored['$citizenId/$mediaId/evidence.bin'] = bytes;
        await open(tester, '/admin/review-queue/$submissionId');
        await click(tester, 'Open private evidence');
        expect(find.byType(PrivateVideoControls), findsOneWidget);
        expect(gateway.downloadCount, 1);
        expect(gateway.uploadCount, 0);
        expect(
          gateway.calls.where((v) => v.$1 == 'transition_submission'),
          isEmpty,
        );
      },
    );
  }
  for (final scale in [1.3, 2.0]) {
    for (final language in ['en', 'bn']) {
      testWidgets(
        'review notes/dialog with keyboard $language ${scale * 100}%',
        (tester) async {
          gateway.state = 'UNDER_REVIEW';
          final container = await open(
            tester,
            '/admin/review-queue/$submissionId',
            width: 320,
            scale: scale,
          );
          container.read(localeProvider.notifier).choose(language);
          await tester.pumpAndSettle();
          tester.view.viewInsets = const FakeViewPadding(bottom: 290);
          addTearDown(tester.view.resetViewInsets);
          await type(tester, 'live-citizen-feedback', 'Literal বাংলা feedback');
          final changes = find.byKey(const Key('live-decision-changes'));
          await tester.ensureVisible(changes);
          await tester.tap(changes);
          await tester.pumpAndSettle();
          expect(find.byType(AlertDialog), findsOneWidget);
          expect(tester.takeException(), isNull);
          Navigator.of(tester.element(find.byType(AlertDialog))).pop();
          await tester.pumpAndSettle();
          expect(
            tester
                .widget<TextField>(
                  find.byKey(const Key('live-citizen-feedback')),
                )
                .controller!
                .text,
            'Literal বাংলা feedback',
          );
          expect(gateway.reviews, isEmpty);
        },
      );
    }
  }
  for (final width in [320.0, 540.0, 820.0, 1280.0]) {
    for (final route in [
      '/admin/review-queue',
      '/admin/review-queue/$submissionId',
    ]) {
      testWidgets(
        'connected review $route bn ${width}px at 200% stays contained',
        (tester) async {
          final container = await open(tester, route, width: width, scale: 2);
          container.read(localeProvider.notifier).choose('bn');
          await tester.pumpAndSettle();
          await tester.drag(
            find.byKey(const Key('admin-scroll')),
            const Offset(0, -650),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
