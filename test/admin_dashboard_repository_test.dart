import 'dart:async';

import 'package:digital_heritage_app/data/account_repository.dart';
import 'package:digital_heritage_app/data/admin_dashboard_repository.dart';
import 'package:digital_heritage_app/data/contribution_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'admin_dashboard_test_support.dart';
import 'connected_review_test_support.dart';

const actor = AccountIdentity(id: reviewerId, role: 'ADMIN', email: '');
Matcher failure(String code) =>
    isA<ContributionFailure>().having((e) => e.code, 'code', code);

void main() {
  test(
    'strict totals decode valid zero, counts and independent missing permissions',
    () {
      for (final pair in [
        (0, 0),
        (7, 12),
        (null, null),
        (5, null),
        (null, 6),
      ]) {
        final counts = AdminDashboardCounts.fromJson({
          'registeredHeritageRecords': pair.$1,
          'pendingSubmissions': pair.$2,
        });
        expect(counts.registeredHeritageRecords, pair.$1);
        expect(counts.pendingSubmissions, pair.$2);
      }
    },
  );
  test(
    'malformed, negative, fractional, string, missing, extra and unsafe counts are not zero',
    () {
      for (final value in [
        null,
        [],
        {},
        {'registeredHeritageRecords': 0},
        {'registeredHeritageRecords': 0, 'pendingSubmissions': 0, 'extra': 1},
        for (final bad in [-1, 1.5, '12', true, 9007199254740992])
          {'registeredHeritageRecords': bad, 'pendingSubmissions': 0},
        {'registeredHeritageRecords': 0, 'pendingSubmissions': -1},
      ]) {
        expect(
          () => AdminDashboardCounts.fromJson(value),
          throwsFormatException,
        );
      }
    },
  );
  test(
    'uses only no-argument aggregate RPC, never a page length or area from caller',
    () async {
      final gateway = DashboardTestGateway();
      final result = await AdminDashboardRepository(gateway, actor).read();
      expect(result.registeredHeritageRecords, 7);
      expect(result.pendingSubmissions, 12);
      expect(gateway.calls, hasLength(1));
      expect(gateway.calls.single.$1, 'read_admin_dashboard_counts');
      expect(gateway.calls.single.$2, isEmpty);
    },
  );
  test(
    'citizen, unknown role and signed-out caller never issue aggregate requests',
    () async {
      final gateway = DashboardTestGateway();
      for (final role in ['USER', 'UNKNOWN']) {
        await expectLater(
          AdminDashboardRepository(
            gateway,
            AccountIdentity(id: reviewerId, role: role, email: ''),
          ).read(),
          throwsA(failure('REVIEW_ACCESS_REQUIRED')),
        );
      }
      gateway.userId = null;
      await expectLater(
        AdminDashboardRepository(gateway, actor).read(),
        throwsA(failure('SESSION_REQUIRED')),
      );
      expect(gateway.calls, isEmpty);
    },
  );
  test(
    'late response after account switch is rejected, not shown for the new account',
    () async {
      final gateway = DashboardTestGateway()..response = Completer<Object?>();
      final request = AdminDashboardRepository(gateway, actor).read();
      final assertion = expectLater(
        request,
        throwsA(failure('SESSION_REQUIRED')),
      );
      gateway.userId = '10000000-0000-4000-8000-000000000004';
      gateway.response!.complete({
        'registeredHeritageRecords': 99,
        'pendingSubmissions': 99,
      });
      await assertion;
    },
  );
  for (final (code, safe) in [
    ('PT401', 'SESSION_REQUIRED'),
    ('PT403', 'ACCOUNT_UNAVAILABLE'),
    ('42501', 'UNAVAILABLE'),
    ('PGRST202', 'UNAVAILABLE'),
  ]) {
    test('maps $code to safe $safe without leaking database details', () async {
      final gateway = DashboardTestGateway()
        ..countError = PostgrestException(
          message: 'Private server detail',
          code: code,
        );
      await expectLater(
        AdminDashboardRepository(gateway, actor).read(),
        throwsA(failure(safe)),
      );
    });
  }
  test('transport failures are errors, never assumed zeros', () async {
    final gateway = DashboardTestGateway()
      ..countError = TimeoutException('transport');
    await expectLater(
      AdminDashboardRepository(gateway, actor).read(),
      throwsA(failure('UNAVAILABLE')),
    );
  });
  test(
    'Super Admin uses same aggregate without any client scope override',
    () async {
      final gateway = DashboardTestGateway()..role = 'SUPER_ADMIN';
      final result = await AdminDashboardRepository(
        gateway,
        const AccountIdentity(id: reviewerId, role: 'SUPER_ADMIN', email: ''),
      ).read();
      expect(result.pendingSubmissions, 12);
      expect(gateway.calls.single.$2, isEmpty);
    },
  );
}
