import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:digital_heritage_app/data/account_repository.dart';
import 'package:digital_heritage_app/data/connected_review_repository.dart';
import 'package:digital_heritage_app/data/contribution_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'contribution_test_support.dart';
import 'connected_review_test_support.dart';

Matcher denied(String code) =>
    isA<ContributionFailure>().having((v) => v.code, 'safe code', code);
void main() {
  late ReviewTestGateway gateway;
  late ConnectedReviewRepository repository;
  late AccountIdentity actor;
  setUp(() {
    gateway = ReviewTestGateway();
    actor = const AccountIdentity(
      id: reviewerId,
      role: 'ADMIN',
      email: 'reviewer@example.test',
    );
    repository = ConnectedReviewRepository(gateway, actor);
  });
  for (final state in ContributionState.values) {
    for (final action in ReviewAction.values) {
      test(
        '${state.value} permits only the intended ${action.value} transition',
        () {
          final allowed = state == ContributionState.submitted
              ? action == ReviewAction.begin
              : state == ContributionState.underReview &&
                    action != ReviewAction.begin;
          expect(action.allowed(state), allowed);
        },
      );
    }
  }
  test(
    'snapshot uses strict shared content and immutable typed review history',
    () {
      gateway.reviews.add({
        'fromState': 'SUBMITTED',
        'toState': 'UNDER_REVIEW',
        'citizenMessage': 'Citizen literal',
        'internalNote': 'Private literal',
      });
      final item = ReviewSubmission.fromJson(gateway.snapshot);
      expect(item.content.title, 'Citizen literal title');
      expect(item.history.single.internalNote, 'Private literal');
      expect(() => item.history.clear(), throwsUnsupportedError);
      for (final data in [
        null,
        {},
        {...gateway.snapshot, 'state': 'DRAFT'},
        {
          ...gateway.snapshot,
          'content': {...contributionContent(), 'geography': null},
        },
        {
          ...gateway.snapshot,
          'reviews': [
            {
              'fromState': 'DRAFT',
              'toState': 'APPROVED',
              'citizenMessage': '',
              'internalNote': '',
            },
          ],
        },
        {
          ...gateway.snapshot,
          'reviews': [
            {
              'fromState': 'SUBMITTED',
              'toState': 'UNDER_REVIEW',
              'citizenMessage': 3,
              'internalNote': '',
            },
          ],
        },
      ]) {
        expect(() => ReviewSubmission.fromJson(data), throwsFormatException);
      }
    },
  );
  test(
    'citizen role is blocked before private RPC calls; server grants still required for Admins',
    () async {
      final user = ConnectedReviewRepository(
        gateway,
        const AccountIdentity(id: reviewerId, role: 'USER', email: ''),
      );
      await expectLater(user.page(), throwsA(denied('REVIEW_ACCESS_REQUIRED')));
      expect(gateway.calls, isEmpty);
      gateway.denyRead = true;
      await expectLater(
        repository.read(submissionId),
        throwsA(denied('NOT_FOUND')),
      );
    },
  );
  test('queue requests five rows and a look-ahead row', () async {
    final cursor = const ContributionCursor(
      '2026-11-26T00:00:00Z',
      submissionId,
    );
    final page = await repository.page(cursor);
    expect(page.items.single.submission.content.title, 'Citizen literal title');
    expect(gateway.calls.first.$1, 'list_review_queue');
    expect(gateway.calls.first.$2, {
      'p_limit': 6,
      'p_before_time': cursor.time,
      'p_before_id': cursor.id,
    });
    expect(gateway.calls.last.$1, 'read_review_submission');
    expect(gateway.calls.any((v) => v.$1 == 'read_own_submission'), isFalse);
    expect(page.cursor, isNull);
  });
  test(
    'five rows have no next page and a sixth yields a cursor at the fifth',
    () async {
      gateway.queueRows = [
        for (var index = 1; index <= 6; index++)
          {
            'id':
                '20000000-0000-4000-8000-${index.toString().padLeft(12, '0')}',
            'state': 'SUBMITTED',
            'version': 1,
            'createdAt': '2026-11-27T01:00:00Z',
          },
      ];
      final fullQueue = gateway.queueRows!;
      gateway.queueRows = fullQueue.take(5).toList();
      final finalPage = await repository.page();
      expect(finalPage.items.length, 5);
      expect(finalPage.cursor, isNull);
      gateway.queueRows = fullQueue;
      final page = await repository.page();
      expect(page.items.length, 5);
      expect(page.cursor!.id, fullQueue[4]['id']);
      expect(page.cursor!.time, '2026-11-27T01:00:00Z');
    },
  );
  test('malformed bounded queue responses are rejected safely', () async {
    for (final raw in [
      List.filled(11, {}),
      [{}, {}],
      [
        {...revision(state: 'SUBMITTED'), 'createdAt': 'not-a-date'},
      ],
      [
        {...revision(state: 'APPROVED'), 'createdAt': '2026-11-27T01:00:00Z'},
      ],
    ]) {
      gateway.intercept = (_, _) async => raw;
      await expectLater(repository.page(), throwsA(denied('UNAVAILABLE')));
    }
  });
  test('late queue response from another account is discarded', () async {
    final pending = Completer<Object?>();
    gateway.intercept = (_, _) => pending.future;
    final read = repository.page();
    gateway.userId = otherCitizenId;
    pending.complete([]);
    await expectLater(read, throwsA(denied('SESSION_REQUIRED')));
  });
  test(
    'wrong snapshot ID never displays another record; invalid IDs never query',
    () async {
      gateway.intercept = (_, _) async => {
        ...gateway.snapshot,
        'id': otherCitizenId,
      };
      await expectLater(
        repository.read(submissionId),
        throwsA(denied('UNAVAILABLE')),
      );
      final before = gateway.calls.length;
      await expectLater(
        repository.read('example-unknown'),
        throwsA(denied('NOT_FOUND')),
      );
      expect(gateway.calls.length, before);
    },
  );
  test(
    'corrections/rejection need nonblank citizen feedback and enforce length limits',
    () {
      final revision = SubmissionVersion(
        submissionId,
        ContributionState.underReview,
        4,
      );
      for (final action in [ReviewAction.changes, ReviewAction.reject]) {
        expect(
          () => ReviewCommand(
            revision: revision,
            action: action,
            message: '  \n',
            note: 'Private reason only',
          ).validate(),
          throwsA(denied('INVALID_INPUT')),
        );
      }
      expect(
        () => ReviewCommand(
          revision: revision,
          action: ReviewAction.approve,
          message: 'x' * 4001,
          note: '',
        ).validate(),
        throwsA(denied('INVALID_INPUT')),
      );
      expect(
        () => ReviewCommand(
          revision: revision,
          action: ReviewAction.approve,
          message: '',
          note: 'x' * 8001,
        ).validate(),
        throwsA(denied('INVALID_INPUT')),
      );
    },
  );
  test('begin review sends only expected fields and current version', () async {
    final mutation = ReviewMutation(repository);
    final result = await mutation.send(
      ReviewCommand(
        revision: SubmissionVersion(
          submissionId,
          ContributionState.submitted,
          1,
        ),
        action: ReviewAction.begin,
        message: '',
        note: 'Literal বাংলা',
      ),
    );
    expect(result.state, ContributionState.underReview);
    expect(result.version, 2);
    expect(gateway.calls.last.$2.keys.toSet(), {
      'p_id',
      'p_version',
      'p_next',
      'p_key',
      'p_citizen_message',
      'p_internal_note',
    });
    expect(gateway.calls.last.$2['p_internal_note'], 'Literal বাংলা');
  });
  test(
    'lost decision response retries identical payload/key and cannot change action',
    () async {
      gateway.state = 'UNDER_REVIEW';
      gateway.loseResponseOn = 'transition_submission';
      final mutation = ReviewMutation(repository);
      final command = ReviewCommand(
        revision: SubmissionVersion(
          submissionId,
          ContributionState.underReview,
          1,
        ),
        action: ReviewAction.changes,
        message: 'Citizen বাংলা',
        note: 'Private note',
      );
      await expectLater(mutation.send(command), throwsA(denied('UNCERTAIN')));
      final payload = jsonEncode(gateway.calls.last.$2);
      expect(gateway.version, 2);
      expect(mutation.pending, command);
      await expectLater(
        mutation.send(
          ReviewCommand(
            revision: command.revision,
            action: ReviewAction.approve,
            message: '',
            note: '',
          ),
        ),
        throwsA(denied('UNCERTAIN')),
      );
      final result = await mutation.retry();
      expect(result.state, ContributionState.changesRequested);
      expect(jsonEncode(gateway.calls.last.$2), payload);
      expect(gateway.reviews.length, 1);
      expect(gateway.version, 2);
      expect(mutation.pending, isNull);
      expect(mutation.uncertain, isFalse);
    },
  );
  test(
    'known version conflict clears pending request but never overwrites server content',
    () async {
      gateway.version = 7;
      final mutation = ReviewMutation(repository);
      await expectLater(
        mutation.send(
          ReviewCommand(
            revision: SubmissionVersion(
              submissionId,
              ContributionState.submitted,
              1,
            ),
            action: ReviewAction.begin,
            message: '',
            note: 'keep me',
          ),
        ),
        throwsA(denied('VERSION_CONFLICT')),
      );
      expect(mutation.uncertain, isFalse);
      expect(mutation.pending, isNull);
      expect(gateway.version, 7);
    },
  );
  test('malformed response or wrong result state remains uncertain', () async {
    gateway.intercept = (_, _) async => revision(state: 'APPROVED', version: 2);
    final mutation = ReviewMutation(repository);
    await expectLater(
      mutation.send(
        ReviewCommand(
          revision: SubmissionVersion(
            submissionId,
            ContributionState.submitted,
            1,
          ),
          action: ReviewAction.begin,
          message: '',
          note: '',
        ),
      ),
      throwsA(denied('UNCERTAIN')),
    );
    expect(mutation.uncertain, isTrue);
  });
  test('account changes cannot replay a pending decision', () async {
    gateway.loseResponseOn = 'transition_submission';
    final mutation = ReviewMutation(repository);
    await expectLater(
      mutation.send(
        ReviewCommand(
          revision: SubmissionVersion(
            submissionId,
            ContributionState.submitted,
            1,
          ),
          action: ReviewAction.begin,
          message: '',
          note: '',
        ),
      ),
      throwsA(denied('UNCERTAIN')),
    );
    gateway.userId = otherCitizenId;
    await expectLater(mutation.retry(), throwsA(denied('SESSION_REQUIRED')));
    expect(gateway.calls.length, 1);
  });
  test(
    'reviewer downloads a citizen-owned object only through submitted IDs and fresh authorization',
    () async {
      gateway.content = {
        ...gateway.content,
        'mediaIds': [mediaId],
      };
      gateway.evidence.add(evidenceJson(state: 'UPLOADED'));
      gateway.stored['$citizenId/$mediaId/evidence.bin'] = jpegBytes();
      final bytes = await repository.download(submissionId, mediaId);
      expect(bytes, jpegBytes());
      expect(gateway.downloadCount, 1);
      expect(gateway.calls.map((v) => v.$1).toList(), [
        'read_review_submission',
        'read_evidence_upload',
      ]);
      expect(gateway.uploadCount, 0);
    },
  );
  test(
    'unsubmitted media, scope denial and corrupt bytes never open a private file',
    () async {
      await expectLater(
        repository.download(submissionId, mediaId),
        throwsA(denied('NOT_FOUND')),
      );
      expect(gateway.downloadCount, 0);
      gateway.content = {
        ...gateway.content,
        'mediaIds': [mediaId],
      };
      gateway.evidence.add(evidenceJson(state: 'UPLOADED'));
      gateway.denyRead = true;
      await expectLater(
        repository.download(submissionId, mediaId),
        throwsA(denied('NOT_FOUND')),
      );
      expect(gateway.downloadCount, 0);
      gateway.denyRead = false;
      gateway.stored['$citizenId/$mediaId/evidence.bin'] = Uint8List.fromList([
        1,
        2,
        3,
      ]);
      await expectLater(
        repository.download(submissionId, mediaId),
        throwsA(denied('FILE_MISMATCH')),
      );
    },
  );
  test('unsafe object paths and wrong media ownership fail closed', () async {
    gateway.content = {
      ...gateway.content,
      'mediaIds': [mediaId],
    };
    for (final extra in [
      {'path': '../private/file.bin'},
      {'submissionId': otherCitizenId},
      {'state': 'RESERVED'},
    ]) {
      gateway.evidence
        ..clear()
        ..add({...evidenceJson(state: 'UPLOADED'), ...extra});
      await expectLater(
        repository.evidence(submissionId, mediaId),
        throwsA(denied('NOT_FOUND')),
      );
    }
    expect(gateway.downloadCount, 0);
  });
  test('backend denial never leaks raw database diagnostics', () async {
    gateway.intercept = (_, _) async => throw const PostgrestException(
      message: 'sensitive schema debug text',
      code: 'PT403',
    );
    await expectLater(
      repository.page(),
      throwsA(denied('ACCOUNT_UNAVAILABLE')),
    );
  });
}
