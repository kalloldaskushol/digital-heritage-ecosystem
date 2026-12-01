import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:digital_heritage_app/data/contribution_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'contribution_test_support.dart';

Matcher failure(String code) =>
    isA<ContributionFailure>().having((e) => e.code, 'safe code', code);
void main() {
  late TestContributionGateway gateway;
  late ContributionRepository repository;
  setUp(() {
    gateway = TestContributionGateway();
    repository = ContributionRepository(gateway, citizenId);
  });
  test(
    'content strictly decodes language independent schema and immutable collections',
    () {
      final content = ContributionContent.fromJson(contributionContent());
      expect(content.toJson(), contributionContent());
      expect(() => content.mediaIds.add(mediaId), throwsUnsupportedError);
      expect(
        () => content.geography!['upazilaId'] = 'wrong',
        throwsUnsupportedError,
      );
      for (final invalid in [
        null,
        {},
        {...contributionContent(), 'unexpected': 'field'},
        {...contributionContent(), 'category': 'ADMIN'},
        {...contributionContent(), 'placeType': null},
        {
          ...contributionContent(),
          'mediaIds': [mediaId, mediaId],
        },
        {...contributionContent(), 'title': 'x' * 301},
        {
          ...contributionContent(),
          'geography': {'upazilaId': upazilaId},
        },
      ]) {
        expect(
          () => ContributionContent.fromJson(invalid),
          throwsFormatException,
        );
      }
    },
  );
  test(
    'complete submission requires title description and enabled geography',
    () {
      for (final entry in [
        {'title': ''},
        {'description': '   '},
        {'geography': null},
      ]) {
        final content = ContributionContent.fromJson({
          ...contributionContent(),
          ...entry,
        });
        expect(content.validate, returnsNormally);
        expect(
          () => content.validate(complete: true),
          throwsA(failure('REQUIRED_FIELDS')),
        );
      }
    },
  );
  test('all workflow states preserve correct editable semantics', () {
    for (final state in ContributionState.values) {
      expect(
        SubmissionVersion.fromJson(revision(state: state.value)).state,
        state,
      );
      expect(
        state.editable,
        ['DRAFT', 'CHANGES_REQUESTED'].contains(state.value),
      );
    }
    expect(
      () => SubmissionVersion.fromJson(revision(state: 'PUBLISHED')),
      throwsFormatException,
    );
    expect(
      () => SubmissionVersion.fromJson(revision(version: 0)),
      throwsFormatException,
    );
  });
  test('only hierarchical live pilot locations supply geography', () async {
    final locations = await repository.locations();
    expect(locations.single.code, 'jaintiapur');
    expect(locations.single.nameBn, 'জৈন্তাপুর');
    expect(locations.single.geography, geography);
    expect(gateway.calls.map((v) => v.$2['p_parent_id']).toList(), [
      null,
      divisionId,
      districtId,
    ]);
  });
  test('list uses bounded owner RPCs, never private table reads', () async {
    final page = await repository.list();
    expect(page.items.single.submission.content.title, 'Citizen literal title');
    expect(page.cursor, isNull);
    expect(gateway.calls.first.$1, 'list_own_submissions');
    expect(gateway.calls.first.$2, {
      'p_limit': 10,
      'p_before_time': null,
      'p_before_id': null,
    });
    expect(gateway.calls.last.$1, 'read_own_submission');
  });
  test(
    'pagination retains timestamp and id without loading an unbounded list',
    () async {
      await repository.list(
        const ContributionCursor('2026-11-25T00:00:00Z', submissionId),
      );
      expect(gateway.calls.first.$2['p_before_id'], submissionId);
      expect(gateway.calls.first.$2['p_before_time'], '2026-11-25T00:00:00Z');
    },
  );
  test('malformed read and feedback return safe service errors', () async {
    gateway.intercept = (_, _) async => {
      'id': submissionId,
      'state': 'DRAFT',
      'version': 1,
      'content': contributionContent(),
      'citizenMessages': [
        {'private': 'secret'},
      ],
    };
    await expectLater(
      repository.read(submissionId),
      throwsA(failure('UNAVAILABLE')),
    );
    await expectLater(
      repository.read('invalid'),
      throwsA(failure('NOT_FOUND')),
    );
  });
  test(
    'account changes block new reads and discard late private results',
    () async {
      final pending = Completer<Object?>();
      gateway.intercept = (_, _) => pending.future;
      final read = repository.read(submissionId);
      gateway.userId = otherCitizenId;
      pending.complete({
        ...revision(),
        'content': contributionContent(),
        'citizenMessages': [],
      });
      await expectLater(read, throwsA(failure('SESSION_REQUIRED')));
      await expectLater(
        repository.list(),
        throwsA(failure('SESSION_REQUIRED')),
      );
      expect(gateway.calls.length, 1);
    },
  );
  test(
    'uncertain create retry reuses exact payload/key despite later edits',
    () async {
      final mutation = ContributionMutation(repository);
      gateway.failAfterCommit = true;
      final params = {'p_content': contributionContent(), 'p_locale': 'en'};
      await expectLater(
        mutation.send(
          'create_submission_draft',
          params,
          SubmissionVersion.fromJson,
        ),
        throwsA(failure('UNCERTAIN')),
      );
      final original = jsonEncode(gateway.calls.last.$2);
      expect(mutation.uncertain, isTrue);
      (params['p_content'] as Map)['title'] = 'late edit';
      final result = await mutation.send(
        'create_submission_draft',
        params,
        SubmissionVersion.fromJson,
      );
      expect(jsonEncode(gateway.calls.last.$2), original);
      expect(result.id, submissionId);
      expect(gateway.content['title'], 'Citizen literal title');
      expect(mutation.uncertain, isFalse);
      expect(gateway.results.length, 1);
    },
  );
  test(
    'uncertain commands prohibit a different write or another account',
    () async {
      final mutation = ContributionMutation(repository);
      gateway.failAfterCommit = true;
      await expectLater(
        mutation.send('create_submission_draft', {
          'p_content': contributionContent(),
          'p_locale': 'en',
        }, SubmissionVersion.fromJson),
        throwsA(failure('UNCERTAIN')),
      );
      await expectLater(
        mutation.send('transition_submission', {}, SubmissionVersion.fromJson),
        throwsA(failure('UNCERTAIN')),
      );
      gateway.userId = otherCitizenId;
      await expectLater(
        mutation.send(
          'create_submission_draft',
          {},
          SubmissionVersion.fromJson,
        ),
        throwsA(failure('SESSION_REQUIRED')),
      );
      expect(gateway.calls.length, 1);
    },
  );
  test(
    'malformed write response stays uncertain; known conflict releases request',
    () async {
      final mutation = ContributionMutation(repository);
      gateway.intercept = (_, _) async => {'invalid': true};
      await expectLater(
        mutation.send(
          'update_submission_draft',
          {},
          SubmissionVersion.fromJson,
        ),
        throwsA(failure('UNCERTAIN')),
      );
      expect(mutation.uncertain, isTrue);
      gateway.intercept = (_, _) async => throw const PostgrestException(
        message: 'private details',
        code: 'PT412',
      );
      await expectLater(
        mutation.send(
          'update_submission_draft',
          {},
          SubmissionVersion.fromJson,
        ),
        throwsA(failure('VERSION_CONFLICT')),
      );
      expect(mutation.uncertain, isFalse);
    },
  );
  test('concurrent duplicate writes are blocked', () async {
    final pending = Completer<Object?>(),
        mutation = ContributionMutation(repository);
    gateway.intercept = (_, _) => pending.future;
    final first = mutation.send(
      'create_submission_draft',
      {},
      SubmissionVersion.fromJson,
    );
    await expectLater(
      mutation.send('create_submission_draft', {}, SubmissionVersion.fromJson),
      throwsA(failure('BUSY')),
    );
    pending.complete(revision());
    await first;
    expect(gateway.calls.length, 1);
  });
  test(
    'duplicate storage upload verifies identical bytes instead of overwriting',
    () async {
      final media = PrivateEvidence.fromJson(evidenceJson());
      await repository.upload(media, jpegBytes());
      await repository.upload(media, jpegBytes());
      expect(gateway.uploadCount, 2);
      expect(gateway.stored.length, 1);
    },
  );
  test(
    'lost storage response checks stored bytes and finishes safely',
    () async {
      final media = PrivateEvidence.fromJson(evidenceJson());
      gateway.loseUploadResponse = true;
      await repository.upload(media, jpegBytes());
      expect(gateway.stored[media.path], jpegBytes());
      expect(gateway.uploadCount, 1);
    },
  );
  test('wrong object checksum and foreign paths fail closed', () async {
    final media = PrivateEvidence.fromJson(evidenceJson());
    gateway.stored[media.path] = Uint8List.fromList([1, 2, 3]);
    await expectLater(
      repository.upload(media, jpegBytes()),
      throwsA(failure('FILE_MISMATCH')),
    );
    final foreign = PrivateEvidence.fromJson({
      ...evidenceJson(),
      'path': '$otherCitizenId/$mediaId/evidence.bin',
    });
    await expectLater(
      repository.upload(foreign, jpegBytes()),
      throwsA(failure('UNAVAILABLE')),
    );
  });
  test(
    'download reauthorizes and checks bytes; no public URLs are generated',
    () async {
      final media = PrivateEvidence.fromJson(evidenceJson(state: 'UPLOADED'));
      gateway.evidence.add(evidenceJson(state: 'UPLOADED'));
      gateway.stored[media.path] = jpegBytes();
      expect(await repository.download(media), jpegBytes());
      expect(gateway.calls.last.$1, 'read_evidence_upload');
      gateway.evidence.first['state'] = 'ABANDONED';
      await expectLater(
        repository.download(media),
        throwsA(failure('NOT_FOUND')),
      );
    },
  );
  test(
    'strict media register rejects invalid rights types and oversized metadata',
    () {
      for (final extra in [
        {'rightsStatus': 'cleared'},
        {'bucket': 'public'},
        {'validationState': 'VERIFIED'},
        {'declaredBytes': evidenceByteLimit + 1},
        {'uploaderSha256': 'bad'},
        {'declaredMimeType': 'image/svg+xml'},
      ]) {
        expect(
          () => PrivateEvidence.fromJson({...evidenceJson(), ...extra}),
          throwsFormatException,
        );
      }
      for (final name in ['script.svg', 'document.html', 'file.exe']) {
        expect(
          () => evidenceMimeForName(name),
          throwsA(failure('INVALID_FILE')),
        );
      }
    },
  );
  test(
    'MP4 and WebM evidence is supported without widening to MOV or arbitrary media',
    () {
      expect(evidenceMimeForName('recording.MP4'), 'video/mp4');
      expect(evidenceMimeForName('recording.webm'), 'video/webm');
      for (final name in ['recording.MOV', 'recording.avi', 'recording.mkv']) {
        expect(
          () => evidenceMimeForName(name),
          throwsA(failure('INVALID_FILE')),
        );
      }
      for (final mime in ['video/mp4', 'video/webm']) {
        expect(evidenceMimeTypes, contains(mime));
        expect(
          PrivateEvidence.fromJson({
            ...evidenceJson(),
            'declaredMimeType': mime,
          }).mime,
          mime,
        );
      }
      for (final mime in [
        'video/quicktime',
        'video/x-msvideo',
        'video/x-matroska',
      ]) {
        expect(evidenceMimeTypes, isNot(contains(mime)));
        expect(
          () => PrivateEvidence.fromJson({
            ...evidenceJson(),
            'declaredMimeType': mime,
          }),
          throwsFormatException,
        );
      }
      expect(evidenceMimeForName('photograph.jpg'), 'image/jpeg');
      expect(evidenceMimeForName('recording.mp3'), 'audio/mpeg');
      // M4A audio uses an MP4 container; it is not a video upload option.
      expect(evidenceMimeForName('recording.m4a'), 'audio/mp4');
    },
  );
  test(
    'video container screening rejects truncated, mismatched and oversized files',
    () {
      expect(matchesEvidenceHeader(mp4Bytes(), 'video/mp4'), isTrue);
      expect(matchesEvidenceHeader(webmBytes(), 'video/webm'), isTrue);
      expect(matchesEvidenceHeader(mp4Bytes(), 'video/webm'), isFalse);
      expect(matchesEvidenceHeader(webmBytes(), 'video/mp4'), isFalse);
      final badSize = mp4Bytes()..[3] = 255;
      expect(matchesEvidenceHeader(badSize, 'video/mp4'), isFalse);
      final audioBrand = mp4Bytes()..setAll(8, ascii.encode('M4A '));
      expect(matchesEvidenceHeader(audioBrand, 'video/mp4'), isFalse);
      final notWebm = webmBytes()..[8] = 0;
      expect(matchesEvidenceHeader(notWebm, 'video/webm'), isFalse);
      for (final bytes in [mp4Bytes(), webmBytes()]) {
        final mime = bytes[0] == 0 ? 'video/mp4' : 'video/webm';
        checkEvidenceBytes(
          bytes,
          mime,
          bytes.length,
          sha256.convert(bytes).toString(),
        );
        expect(
          () => checkEvidenceBytes(bytes, mime, bytes.length, 'a' * 64),
          throwsA(failure('FILE_MISMATCH')),
        );
      }
      final huge = Uint8List(evidenceByteLimit + 1)..setAll(0, mp4Bytes());
      expect(
        () => checkEvidenceBytes(
          huge,
          'video/mp4',
          huge.length,
          sha256.convert(huge).toString(),
        ),
        throwsA(failure('FILE_MISMATCH')),
      );
    },
  );
  test(
    'client container checks cover every supported format without claiming validation',
    () {
      expect(matchesEvidenceHeader(jpegBytes(), 'image/jpeg'), isTrue);
      expect(
        matchesEvidenceHeader(
          Uint8List.fromList([...ascii.encode('ID3'), ...List.filled(7, 0)]),
          'audio/mpeg',
        ),
        isTrue,
      );
      expect(
        matchesEvidenceHeader(
          Uint8List.fromList([...ascii.encode('OggS'), ...List.filled(23, 0)]),
          'audio/ogg',
        ),
        isTrue,
      );
      expect(
        matchesEvidenceHeader(
          Uint8List.fromList([
            0,
            0,
            0,
            16,
            ...ascii.encode('ftypM4A '),
            0,
            0,
            0,
            0,
          ]),
          'audio/mp4',
        ),
        isTrue,
      );
      for (final mime in ['image/webp', 'audio/wav']) {
        final bytes = Uint8List.fromList([
          ...ascii.encode('RIFF'),
          4,
          0,
          0,
          0,
          ...ascii.encode(mime == 'audio/wav' ? 'WAVE' : 'WEBP'),
        ]);
        expect(matchesEvidenceHeader(bytes, mime), isTrue);
      }
      final png = Uint8List(45);
      png.setAll(0, [137, 80, 78, 71, 13, 10, 26, 10]);
      png.setAll(12, ascii.encode('IHDR'));
      png.setAll(37, ascii.encode('IEND'));
      expect(matchesEvidenceHeader(png, 'image/png'), isTrue);
      for (final mime in evidenceMimeTypes) {
        expect(
          matchesEvidenceHeader(Uint8List.fromList([1, 2]), mime),
          isFalse,
        );
      }
      expect(
        () => checkEvidenceBytes(
          jpegBytes(),
          'image/jpeg',
          6,
          sha256.convert([1]).toString(),
        ),
        throwsA(failure('FILE_MISMATCH')),
      );
    },
  );
}
