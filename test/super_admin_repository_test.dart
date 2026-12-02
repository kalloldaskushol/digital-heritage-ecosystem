import 'dart:async';
import 'package:digital_heritage_app/data/account_repository.dart';
import 'package:digital_heritage_app/data/contribution_repository.dart';
import 'package:digital_heritage_app/data/super_admin_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'super_admin_test_support.dart';
import 'contribution_test_support.dart';

void main() {
  late SuperTestGateway gateway;
  late SuperAdminRepository repository;
  setUp(() {
    gateway = SuperTestGateway();
    repository = SuperAdminRepository(
      gateway,
      const AccountIdentity(
        id: superActorId,
        role: 'SUPER_ADMIN',
        email: 'super@example.test',
      ),
    );
  });
  test('chart preserves exact counts, distinct rows and matching sums', () {
    final totals = SuperOverview.fromJson(gateway.overview(districtId));
    expect(totals.registered, 4);
    expect(totals.pending, 14);
    expect(totals.rows, hasLength(2));
    expect(() => totals.rows.clear(), throwsUnsupportedError);
    final empty = SuperOverview.fromJson({
      'locationId': districtId,
      'registeredHeritageRecords': 0,
      'pendingSubmissions': 0,
      'rows': [],
    });
    expect(empty.pending, 0);
  });
  for (final bad in [
    'negative',
    'fractional',
    'null',
    'mismatched',
    'duplicate',
    'invalid-id',
  ]) {
    test('rejects $bad chart response instead of inventing zero', () {
      final data = gateway.overview(districtId);
      if (bad == 'negative') data['pendingSubmissions'] = -1;
      if (bad == 'fractional') data['pendingSubmissions'] = 1.2;
      if (bad == 'null') data['pendingSubmissions'] = null;
      if (bad == 'mismatched') data['registeredHeritageRecords'] = 5;
      if (bad == 'duplicate') {
        (data['rows'] as List).add((data['rows'] as List).first);
      }
      if (bad == 'invalid-id') data['locationId'] = 'district';
      expect(() => SuperOverview.fromJson(data), throwsFormatException);
    });
  }
  test('home Upazila stays independent of assigned areas and eligibility', () {
    final person = SuperPerson.fromJson(emptyPerson(1));
    expect(person.home!.location.id, upazilaId);
    expect(person.grants, isEmpty);
    expect(() => person.grants.clear(), throwsUnsupportedError);
  });
  test('missing home data is not mistaken for an unset home', () {
    final response = emptyPerson(1)..remove('homeUpazila');
    expect(() => SuperPerson.fromJson(response), throwsFormatException);
  });
  test('empty legacy grants are supported but unknown permissions are not', () {
    expect(AdminAreaGrant('id', 'area', 'ACTIVE', []).supported, isTrue);
    expect(
      AdminAreaGrant('id', 'area', 'ACTIVE', ['unknown']).supported,
      isFalse,
    );
  });
  test(
    'People pagination, search and unset filter are sent to the database',
    () async {
      final first = await repository.people();
      expect(first.people, hasLength(10));
      expect(first.nextCursor, isNotNull);
      final second = await repository.people(after: first.nextCursor);
      expect(second.people, hasLength(3));
      expect(second.nextCursor, isNull);
      await repository.people(search: 'বাংলা', areaNotSet: true);
      expect(gateway.calls.last.$2, {
        'p_search': 'বাংলা',
        'p_home_upazila_id': null,
        'p_area_not_set': true,
        'p_after_id': null,
        'p_limit': 10,
      });
    },
  );
  test('server denial cannot become an empty success', () async {
    gateway.denySuper = true;
    await expectLater(
      repository.overview(districtId),
      throwsA(
        isA<ContributionFailure>().having(
          (e) => e.code,
          'code',
          'SUPER_ADMIN_REQUIRED',
        ),
      ),
    );
  });
  test(
    'citizen and Admin role labels cannot invoke Super Admin operations',
    () async {
      for (final role in ['USER', 'ADMIN']) {
        final denied = SuperAdminRepository(
          gateway,
          AccountIdentity(
            id: superActorId,
            role: role,
            email: 'example@example.test',
          ),
        );
        await expectLater(denied.people(), throwsA(isA<ContributionFailure>()));
      }
      expect(gateway.calls, isEmpty);
    },
  );
  test('changed session discards a late chart response', () async {
    gateway.overviewResponse = Completer<Object?>();
    final pending = repository.overview(districtId);
    gateway.userId = null;
    gateway.overviewResponse!.complete(gateway.overview(districtId));
    await expectLater(
      pending,
      throwsA(
        isA<ContributionFailure>().having(
          (e) => e.code,
          'code',
          'SESSION_REQUIRED',
        ),
      ),
    );
  });
  test(
    'assignment uses 007 RPC and exact version, reason, permission list and idempotent retry',
    () async {
      final mutation = AdminAssignmentMutation(repository);
      final permissions = ['contributions.review', 'records.maintain'];
      final command = AdminAssignment(
        target: selectedPersonId,
        location: upazilaId,
        permissions: permissions,
        status: 'ACTIVE',
        version: 1,
        reason: 'Explicit appointment',
      );
      permissions.clear();
      gateway.loseResponseOn = 'assign_admin_area';
      await expectLater(
        mutation.send(command),
        throwsA(
          isA<ContributionFailure>().having((e) => e.code, 'code', 'UNCERTAIN'),
        ),
      );
      final first = gateway.calls.last.$2;
      expect(mutation.uncertain, isTrue);
      expect(gateway.assignmentWrites, 1);
      await mutation.retry();
      expect(gateway.assignmentWrites, 1);
      expect(gateway.calls.last.$2, first);
      expect(first['p_permissions'], [
        'contributions.review',
        'records.maintain',
      ]);
      expect(first['p_version'], 1);
      expect(first['p_reason'], 'Explicit appointment');
      expect(
        (await repository.person(selectedPersonId)).home!.location.id,
        upazilaId,
      );
    },
  );
  test('invalid assignments and self-assignment fail before a write', () async {
    final mutation = AdminAssignmentMutation(repository);
    for (final command in [
      AdminAssignment(
        target: selectedPersonId,
        location: upazilaId,
        permissions: [],
        status: 'ACTIVE',
        version: 1,
        reason: 'Reason',
      ),
      AdminAssignment(
        target: selectedPersonId,
        location: upazilaId,
        status: 'ACTIVE',
        version: 1,
        reason: '  ',
      ),
      AdminAssignment(
        target: selectedPersonId,
        location: upazilaId,
        permissions: ['publication.decide'],
        status: 'ACTIVE',
        version: 1,
        reason: 'Reason',
      ),
      AdminAssignment(
        target: selectedPersonId,
        location: upazilaId,
        permissions: ['records.maintain'],
        status: 'ACTIVE',
        version: 1,
        reason: 'A single power is rejected',
      ),
      AdminAssignment(
        target: superActorId,
        location: upazilaId,
        status: 'ACTIVE',
        version: 1,
        reason: 'Reason',
      ),
    ]) {
      await expectLater(
        mutation.send(command),
        throwsA(isA<ContributionFailure>()),
      );
    }
    expect(gateway.assignmentWrites, 0);
  });
  test(
    'a malformed successful assignment response stays uncertain until a safe replay',
    () async {
      gateway.incompleteAssignmentResponse = true;
      final mutation = AdminAssignmentMutation(repository);
      await expectLater(
        mutation.send(
          AdminAssignment(
            target: selectedPersonId,
            location: upazilaId,
            status: 'ACTIVE',
            version: 1,
            reason: 'Explicit appointment',
          ),
        ),
        throwsA(
          isA<ContributionFailure>().having((e) => e.code, 'code', 'UNCERTAIN'),
        ),
      );
      expect(mutation.uncertain, isTrue);
      expect(gateway.assignmentWrites, 1);
      await mutation.retry();
      expect(gateway.assignmentWrites, 1);
      expect(mutation.uncertain, isFalse);
    },
  );
}
