import 'dart:async';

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

import 'admin_dashboard_test_support.dart';
import 'connected_review_test_support.dart';
import 'contribution_test_support.dart';
import 'localized_test_support.dart';

void main() {
  late HeritageCatalog catalog;
  late DashboardTestGateway gateway;
  late ReviewTestAccounts accounts;
  setUpAll(() async {
    catalog = await FixtureHeritageRepository().loadCatalog();
  });
  setUp(() {
    gateway = DashboardTestGateway();
    accounts = ReviewTestAccounts(gateway);
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });
  tearDown(() async {
    appRouter.go('/');
    await accounts.events.close();
  });
  Future<ProviderContainer> open(
    WidgetTester tester, {
    String route = '/admin',
    double width = 390,
    double scale = 1,
    bool settle = true,
  }) async {
    tester.view.physicalSize = Size(width, 900);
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
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
    }
    return ProviderScope.containerOf(
      tester.element(find.byType(DigitalHeritageApp)),
    );
  }

  String? value(WidgetTester tester, String key) {
    final finder = find.byKey(Key(key));
    return finder.evaluate().isEmpty ? null : tester.widget<Text>(finder).data;
  }

  void totals(WidgetTester tester, String? registered, String? pending) {
    expect(value(tester, 'registered-heritage-total'), registered);
    expect(value(tester, 'pending-submissions-total'), pending);
  }

  Future<void> click(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('connected home shows server 12 across five-item queue pages', (
    tester,
  ) async {
    gateway.queueRows = List.generate(
      6,
      (i) => {
        ...gateway.currentVersion,
        'id': '40000000-0000-4000-8000-${i.toString().padLeft(12, '0')}',
        'createdAt': '2026-11-27T01:00:00Z',
      },
    );
    await open(tester);
    expect(find.text('Registered heritage records'), findsOneWidget);
    expect(find.text('Pending submissions'), findsOneWidget);
    totals(tester, '7', '12');
    expect(gateway.countRequests, 1);
    expect(
      gateway.calls.where((c) => c.$1 == 'list_review_queue'),
      hasLength(1),
    );
    expect(
      gateway.calls.lastWhere((c) => c.$1 == 'list_review_queue').$2['p_limit'],
      6,
    );
    expect(find.text('Citizen literal title'), findsNWidgets(5));
  });
  testWidgets(
    'loading does not flash zero, successful authorized zero renders zero',
    (tester) async {
      gateway.response = Completer<Object?>();
      await open(tester, settle: false);
      expect(find.text('Loading dashboard totals…'), findsOneWidget);
      totals(tester, null, null);
      gateway.response!.complete({
        'registeredHeritageRecords': 0,
        'pendingSubmissions': 0,
      });
      await tester.pumpAndSettle();
      totals(tester, '0', '0');
    },
  );
  testWidgets(
    'failed or missing RPC never supplies zero or sample fallback; explicit retry succeeds',
    (tester) async {
      gateway.countError = StateError('Unavailable function');
      await open(tester);
      totals(tester, null, null);
      expect(find.textContaining('No zero has been assumed.'), findsOneWidget);
      expect(gateway.countRequests, 1);
      gateway.countError = null;
      final refresh = find.byTooltip('Refresh totals');
      final heading = find.text('Live dashboard totals');
      expect(find.text('Refresh totals'), findsNothing);
      expect(
        tester.getTopLeft(refresh).dx,
        greaterThanOrEqualTo(tester.getTopRight(heading).dx),
      );
      expect(
        tester.getCenter(refresh).dy,
        closeTo(tester.getCenter(heading).dy, 1),
      );
      await click(tester, refresh);
      totals(tester, '7', '12');
      expect(gateway.countRequests, 2);
    },
  );
  testWidgets('missing permission remains distinct from an authorized zero', (
    tester,
  ) async {
    gateway.registered = 0;
    gateway.pending = null;
    await open(tester);
    totals(tester, '0', null);
    expect(find.text('No permission assigned for this total.'), findsOneWidget);
    gateway.registered = null;
    await click(tester, find.byTooltip('Refresh totals'));
    totals(tester, null, null);
    expect(
      find.text('No permission assigned for this total.'),
      findsNWidgets(2),
    );
  });
  testWidgets(
    'refresh hides previous totals while new authorization is pending',
    (tester) async {
      await open(tester);
      gateway.response = Completer<Object?>();
      final button = find.byKey(const Key('refresh-admin-totals'));
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pump();
      totals(tester, null, null);
      gateway.response!.complete({
        'registeredHeritageRecords': null,
        'pendingSubmissions': null,
      });
      await tester.pumpAndSettle();
      totals(tester, null, null);
      expect(
        find.text('No permission assigned for this total.'),
        findsNWidgets(2),
      );
    },
  );
  for (final role in ['SIGNED_OUT', 'USER']) {
    testWidgets('$role cannot request or see totals', (tester) async {
      if (role == 'SIGNED_OUT') {
        gateway.userId = null;
      } else {
        gateway.role = role;
      }
      await open(tester);
      totals(tester, null, null);
      expect(gateway.countRequests, 0);
    });
  }
  testWidgets('retired sample dashboard opens the authorized live totals', (
    tester,
  ) async {
    await open(tester, route: '/admin?preview=samples');
    expect(gateway.countRequests, 1);
    expect(appRouter.routeInformationProvider.value.uri.toString(), '/admin');
    totals(tester, '7', '12');
  });
  testWidgets(
    'begin, approval and native/browser back refetch after real review controls',
    (tester) async {
      await open(tester);
      totals(tester, '7', '12');
      appRouter.push('/admin/review-queue/$submissionId');
      await tester.pumpAndSettle();
      await click(tester, find.text('Begin Review').last);
      await click(tester, find.text('Confirm Review Decision').last);
      expect(gateway.state, 'UNDER_REVIEW');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      totals(tester, '7', '12');
      expect(gateway.countRequests, 2);
      expect(find.text('Citizen literal title'), findsOneWidget);
      expect(find.text('Under Review'), findsOneWidget);
      appRouter.push('/admin/review-queue/$submissionId');
      await tester.pumpAndSettle();
      await click(tester, find.text('Approve Contribution').last);
      await click(tester, find.text('Confirm Review Decision').last);
      expect(gateway.state, 'APPROVED');
      appRouter.pop();
      await tester.pumpAndSettle();
      totals(tester, '8', '11');
      expect(gateway.countRequests, 3);
      expect(find.text('Citizen literal title'), findsNothing);
      expect(
        gateway.calls.where((c) => c.$1 == 'list_review_queue'),
        hasLength(3),
      );
    },
  );
  testWidgets('replacing routes refetches on dashboard return', (tester) async {
    await open(tester);
    appRouter.go('/profile');
    await tester.pumpAndSettle();
    gateway.pending = 11;
    appRouter.go('/admin');
    await tester.pumpAndSettle();
    totals(tester, '7', '11');
    expect(gateway.countRequests, 2);
  });
  testWidgets(
    'locale switch translates labels/digits without refetching or resetting totals',
    (tester) async {
      final container = await open(tester);
      container.read(localeProvider.notifier).choose('bn');
      await tester.pumpAndSettle();
      expect(find.text('নিবন্ধিত ঐতিহ্য রেকর্ড'), findsOneWidget);
      expect(find.text('সিদ্ধান্তের অপেক্ষায় থাকা জমা'), findsOneWidget);
      totals(tester, '৭', '১২');
      expect(gateway.countRequests, 1);
      container.read(localeProvider.notifier).choose('en');
      await tester.pumpAndSettle();
      totals(tester, '7', '12');
    },
  );
  testWidgets('logout hides totals immediately and discards a late response', (
    tester,
  ) async {
    gateway.response = Completer<Object?>();
    await open(tester, settle: false);
    await accounts.signOut();
    await tester.pumpAndSettle();
    totals(tester, null, null);
    gateway.response!.complete({
      'registeredHeritageRecords': 99,
      'pendingSubmissions': 99,
    });
    await tester.pumpAndSettle();
    expect(find.text('Sign in to review'), findsOneWidget);
    totals(tester, null, null);
  });
  for (final width in [320.0, 390.0, 540.0, 820.0, 1280.0]) {
    for (final scale in [1.0, 1.3, 2.0]) {
      testWidgets(
        'counters share one row at $width px and $scale text in both languages',
        (tester) async {
          final container = await open(tester, width: width, scale: scale);
          for (final lang in ['en', 'bn']) {
            container.read(localeProvider.notifier).choose(lang);
            await tester.pumpAndSettle();
            final finder = find.byKey(const Key('pending-submissions-total'));
            await tester.ensureVisible(finder);
            await tester.pumpAndSettle();
            final registered = tester.getRect(
              find.byKey(const Key('registered-heritage-total-card')),
            );
            final pending = tester.getRect(
              find.byKey(const Key('pending-submissions-total-card')),
            );
            expect(registered.top, pending.top);
            expect(registered.height, closeTo(pending.height, .01));
            expect(registered.width, closeTo(pending.width, .01));
            expect(pending.left - registered.right, closeTo(12, .01));
            expect(registered.left, greaterThanOrEqualTo(0));
            expect(pending.right, lessThanOrEqualTo(width));
            expect(tester.takeException(), isNull);
          }
        },
      );
    }
  }
}
