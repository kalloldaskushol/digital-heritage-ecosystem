import 'dart:async';
import 'dart:convert';
import 'package:digital_heritage_app/data/account_repository.dart';
import 'package:digital_heritage_app/data/connected_record_repository.dart';
import 'package:digital_heritage_app/data/contribution_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'connected_record_test_support.dart';
import 'contribution_test_support.dart';

Matcher failure(String code) =>
    isA<ContributionFailure>().having((v) => v.code, 'safe code', code);
void main() {
  late RecordTestGateway gateway;
  late ConnectedRecordRepository repository;
  setUp(() {
    gateway = RecordTestGateway();
    repository = ConnectedRecordRepository(
      gateway,
      const AccountIdentity(
        id: editorId,
        role: 'ADMIN',
        email: 'editor@example.test',
      ),
    );
  });
  AccountRecordFields fields([Map<String, dynamic> extra = const {}]) =>
      AccountRecordFields.fromJson({
        ...AccountHeritageRecord.fromJson(gateway.record).fields.toJson(),
        ...extra,
      });
  RecordSaveCommand command([String title = 'Edited literal বাংলা title']) =>
      RecordSaveCommand(
        AccountRecordVersion(accountRecordId, gateway.version),
        fields({'title': title}),
        'Documented correction',
      );

  test(
    'record models retain immutable source content and prototype classifications',
    () async {
      final record = await repository.read(accountRecordId);
      expect(record.content.title, 'Citizen literal title');
      expect(record.sourceContent.title, record.content.title);
      expect(
        () => record.fields.values[AccountRecordField.title] = 'Changed',
        throwsUnsupportedError,
      );
      for (final change in [
        {'publication': 'FORGED_PUBLICATION'},
        {'verification': 'VERIFIED'},
        {'authority': 'OFFICIAL'},
        {'sourceReview': 'SOURCE_REVIEWED'},
        {'currentVersion': 0},
        {'createdAt': 'bad'},
        {
          'editorial': {...gateway.editorial, 'scope': 'other'},
        },
        {'originatingSubmissionId': 'bad'},
      ]) {
        expect(
          () => AccountHeritageRecord.fromJson({...gateway.record, ...change}),
          throwsFormatException,
        );
      }
    },
  );
  for (final f in AccountRecordField.values) {
    test('${f.name} enforces the exact editable field limit', () {
      expect(
        () => fields({f.name: 'a' * (f.limit + 1)}),
        throwsFormatException,
      );
      expect(fields({f.name: 'a' * f.limit})[f].length, f.limit);
      expect(
        () => AccountRecordFields({
          ...fields().values,
          f: 'a' * (f.limit + 1),
        }).validate(),
        throwsA(failure('INVALID_INPUT')),
      );
    });
  }
  test(
    'only seven allowlisted fields are accepted; required text and notes stay required',
    () {
      for (final extra in [
        {'scope': 'other'},
        {'publication': 'PUBLISHED'},
        {'alt': 'Not editable here'},
      ]) {
        expect(() => fields(extra), throwsFormatException);
      }
      for (final f in [
        AccountRecordField.title,
        AccountRecordField.description,
      ]) {
        expect(
          () => fields({f.name: ' \n'}),
          throwsA(failure('INVALID_INPUT')),
        );
      }
      for (final note in ['', ' \n', 'a' * 4001]) {
        expect(
          () => RecordSaveCommand(
            const AccountRecordVersion(accountRecordId, 1),
            fields(),
            note,
          ).validate(),
          throwsA(failure('INVALID_INPUT')),
        );
      }
    },
  );
  test(
    'citizen role is gated before RPC; an Admin role alone does not prove maintenance access',
    () async {
      final citizen = ConnectedRecordRepository(
        gateway,
        const AccountIdentity(
          id: editorId,
          role: 'USER',
          email: 'citizen@example.test',
        ),
      );
      await expectLater(
        citizen.page(),
        throwsA(failure('RECORD_ACCESS_REQUIRED')),
      );
      expect(gateway.calls, isEmpty);
      gateway.denyRead = true;
      expect((await repository.page()).items, isEmpty);
      await expectLater(
        repository.read(accountRecordId),
        throwsA(failure('NOT_FOUND')),
      );
    },
  );
  test(
    'directory pages are bounded, typed and use the server creation cursor',
    () async {
      gateway.recordRows = [
        for (var i = 0; i < 6; i++)
          {
            ...gateway.summary,
            'id': '40000000-0000-4000-8000-${i.toString().padLeft(12, '0')}',
          },
      ];
      final page = await repository.page();
      expect(page.items.length, 5);
      expect(page.cursor!.id, page.items.last.revision.id);
      expect(() => page.items.clear(), throwsUnsupportedError);
      await repository.page(page.cursor);
      expect(gateway.calls.last.$2, {
        'p_limit': 6,
        'p_before_time': page.cursor!.time,
        'p_before_id': page.cursor!.id,
        'p_include_catalog': true,
      });
      gateway.recordRows = gateway.recordRows!.take(5).toList();
      expect((await repository.page()).cursor, isNull);
    },
  );
  test(
    'malformed lists and duplicate records never become demo data',
    () async {
      for (final value in [
        null,
        {},
        List.filled(11, gateway.summary),
        [gateway.summary, gateway.summary],
        [
          {...gateway.summary, 'category': 'UNKNOWN'},
        ],
        [
          {...gateway.summary, 'upazilaId': 'bad'},
        ],
      ]) {
        gateway.intercept = (_, _) async => value;
        await expectLater(repository.page(), throwsA(failure('UNAVAILABLE')));
      }
    },
  );
  test(
    'earlier immutable revisions and descending history pages remain accessible',
    () async {
      await RecordSaveMutation(repository).send(command());
      final previous = await repository.read(accountRecordId, version: 1);
      final current = await repository.read(accountRecordId);
      expect(previous.revision.version, 1);
      expect(previous.currentVersion, 2);
      expect(previous.content.title, 'Citizen literal title');
      expect(current.sourceContent.title, 'Citizen literal title');
      expect(current.content.geography, geography);
      expect(current.content.mediaIds, isEmpty);
      final history = await repository.history(accountRecordId);
      expect(history.items.map((v) => v.version), [2, 1]);
      expect(history.items.first.action, 'RECORD_UPDATED');
      expect(() => history.items.clear(), throwsUnsupportedError);
      expect(
        (await repository.history(accountRecordId, before: 1)).items,
        isEmpty,
      );
    },
  );
  test(
    'history pagination rejects invalid actions, duplicates and wrong order',
    () async {
      for (final value in [
        List.filled(11, {
          'version': 1,
          'createdAt': '2026-11-27T01:00:00Z',
          'action': 'CANDIDATE_CREATED',
        }),
        [
          {'version': 1, 'createdAt': 'bad', 'action': 'CANDIDATE_CREATED'},
        ],
        [
          {
            'version': 1,
            'createdAt': '2026-11-27T01:00:00Z',
            'action': 'PUBLISHED',
          },
        ],
        [
          for (final v in [1, 2])
            {
              'version': v,
              'createdAt': '2026-11-27T01:00:00Z',
              'action': 'RECORD_UPDATED',
            },
        ],
      ]) {
        gateway.intercept = (_, _) async => value;
        await expectLater(
          repository.history(accountRecordId),
          throwsA(failure('UNAVAILABLE')),
        );
      }
    },
  );
  test('invalid IDs and versions do not call private RPCs', () async {
    await expectLater(repository.read('bad'), throwsA(failure('NOT_FOUND')));
    await expectLater(
      repository.read(accountRecordId, version: 0),
      throwsA(failure('NOT_FOUND')),
    );
    await expectLater(
      repository.history(accountRecordId, before: 0),
      throwsA(failure('NOT_FOUND')),
    );
    expect(gateway.calls, isEmpty);
  });
  test('wrong record/revision responses fail closed', () async {
    for (final value in [
      {...gateway.record, 'id': submissionId},
      gateway.record,
    ]) {
      gateway.intercept = (_, _) async => value;
      await expectLater(
        repository.read(accountRecordId, version: 2),
        throwsA(failure('UNAVAILABLE')),
      );
    }
  });
  test('late account responses are discarded', () async {
    final pending = Completer<Object?>();
    gateway.intercept = (_, _) => pending.future;
    final read = repository.read(accountRecordId);
    gateway.userId = citizenId;
    pending.complete(gateway.record);
    await expectLater(read, throwsA(failure('SESSION_REQUIRED')));
  });
  test(
    'save uses only the exact allowed fields/version, never status or scope',
    () async {
      final result = await RecordSaveMutation(repository).send(command());
      expect(result.version, 2);
      final params = gateway.calls.single.$2;
      expect(params.keys.toSet(), {
        'p_id',
        'p_version',
        'p_fields',
        'p_note',
        'p_key',
      });
      expect(
        (params['p_fields'] as Map).keys.toSet(),
        AccountRecordField.values.map((v) => v.name).toSet(),
      );
      expect(gateway.recordWrites, 1);
    },
  );
  test(
    'uncertain saves freeze content and retry the identical request without a second revision',
    () async {
      final mutation = RecordSaveMutation(repository);
      gateway.loseResponseOn = 'update_heritage_record';
      await expectLater(
        mutation.send(command()),
        throwsA(failure('UNCERTAIN')),
      );
      final payload = jsonEncode(gateway.calls.single.$2);
      await expectLater(
        mutation.send(command('Different')),
        throwsA(failure('UNCERTAIN')),
      );
      expect((await mutation.retry()).version, 2);
      expect(jsonEncode(gateway.calls.last.$2), payload);
      expect(gateway.recordWrites, 1);
      expect(mutation.uncertain, isFalse);
    },
  );
  test(
    'known conflicts permit a new reviewed save, never silently overwrite',
    () async {
      final mutation = RecordSaveMutation(repository);
      final stale = command();
      gateway.version = 2;
      await expectLater(
        mutation.send(stale),
        throwsA(failure('VERSION_CONFLICT')),
      );
      expect(mutation.uncertain, isFalse);
      expect(gateway.recordWrites, 0);
      expect((await mutation.send(command())).version, 3);
      expect(
        gateway.calls.first.$2['p_key'],
        isNot(gateway.calls.last.$2['p_key']),
      );
    },
  );
  test(
    'retry rechecks account and revoked permissions before any cached success',
    () async {
      final mutation = RecordSaveMutation(repository);
      gateway.loseResponseOn = 'update_heritage_record';
      await expectLater(
        mutation.send(command()),
        throwsA(failure('UNCERTAIN')),
      );
      gateway.userId = citizenId;
      await expectLater(mutation.retry(), throwsA(failure('SESSION_REQUIRED')));
      gateway.userId = editorId;
      gateway.denyDecision = true;
      await expectLater(mutation.retry(), throwsA(failure('NOT_FOUND')));
      expect(gateway.recordWrites, 1);
    },
  );
  test(
    'malformed save response stays uncertain, and server details never reach the UI',
    () async {
      gateway.intercept = (_, _) async => {
        'id': accountRecordId,
        'version': 999,
      };
      final mutation = RecordSaveMutation(repository);
      await expectLater(
        mutation.send(command()),
        throwsA(failure('UNCERTAIN')),
      );
      expect(mutation.uncertain, isTrue);
      gateway.intercept = (_, _) async => throw const PostgrestException(
        message: 'private diagnostic token',
        code: 'XX000',
      );
      await expectLater(
        repository.read(accountRecordId),
        throwsA(failure('UNAVAILABLE')),
      );
    },
  );
}
