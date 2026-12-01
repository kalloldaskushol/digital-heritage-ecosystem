import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:digital_heritage_app/data/account_repository.dart';
import 'package:digital_heritage_app/data/contribution_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const citizenId = '10000000-0000-4000-8000-000000000001';
const otherCitizenId = '10000000-0000-4000-8000-000000000002';
const submissionId = '20000000-0000-4000-8000-000000000001';
const mediaId = '30000000-0000-4000-8000-000000000001';
const divisionId = '73000000-0000-4000-8000-000000000001';
const districtId = '73000000-0000-4000-8000-000000000002';
const upazilaId = '73000000-0000-4000-8000-000000000004';
const geography = {
  'divisionId': divisionId,
  'districtId': districtId,
  'upazilaId': upazilaId,
};
Map<String, dynamic> contributionContent() => {
  'category': 'PLACE',
  'placeType': 'HERITAGE',
  'title': 'Citizen literal title',
  'description': 'Citizen literal description',
  'geography': geography,
  'localArea': 'A local village',
  'history': 'Historical text to preserve',
  'hasTraditionBearer': false,
  'traditionBearer': '',
  'mediaIds': <String>[],
};
Map<String, dynamic> revision({String state = 'DRAFT', int version = 1}) => {
  'id': submissionId,
  'state': state,
  'version': version,
};
Uint8List jpegBytes() => Uint8List.fromList([255, 216, 255, 1, 255, 217]);
// Container-screening fixtures only, not decodable video or safety receipts.
Uint8List mp4Bytes() => Uint8List.fromList([
  0,
  0,
  0,
  24,
  ...ascii.encode('ftypisom'),
  0,
  0,
  0,
  0,
  ...ascii.encode('isommp42'),
]);
Uint8List webmBytes() => Uint8List.fromList([
  0x1a,
  0x45,
  0xdf,
  0xa3,
  0x87,
  0x42,
  0x82,
  0x84,
  ...ascii.encode('webm'),
]);
Map<String, dynamic> evidenceJson({
  String state = 'RESERVED',
  int submissionVersion = 1,
  int version = 1,
}) => {
  'id': mediaId,
  'submissionId': submissionId,
  'submissionVersion': submissionVersion,
  'bucket': 'heritage-evidence',
  'path': '$citizenId/$mediaId/evidence.bin',
  'originalName': 'citizen.jpg',
  'declaredMimeType': 'image/jpeg',
  'declaredBytes': jpegBytes().length,
  'uploaderSha256': sha256.convert(jpegBytes()).toString(),
  'description': 'A private photograph',
  'creator': 'Citizen',
  'rightsStatus': 'prototype-only',
  'validationState': 'UNVALIDATED',
  'state': state,
  'version': version,
  'expiresAt': '2026-12-01T00:00:00Z',
};

class TestCitizenAccounts implements AccountRepository {
  TestCitizenAccounts(this.gateway);
  final TestContributionGateway gateway;
  final events = StreamController<void>.broadcast();
  @override
  Stream<void> get changes => events.stream;
  @override
  Future<AccountIdentity?> readIdentity() async => gateway.userId == null
      ? null
      : AccountIdentity(
          id: gateway.userId!,
          role: 'USER',
          email: 'citizen@example.test',
        );
  @override
  Future<void> signIn(String email, String password) async {
    gateway.userId = citizenId;
    events.add(null);
  }

  @override
  Future<void> register(
    String name,
    String email,
    String password, {
    String? homeUpazilaId,
  }) async {}
  @override
  Future<void> signOut() async {
    gateway.userId = null;
    events.add(null);
  }
}

/// In-memory API contract fixture, never a mock of production authorization.
class TestContributionGateway implements ContributionGateway {
  @override
  String? userId = citizenId;
  final calls = <(String, Map<String, dynamic>)>[];
  final results = <String, Object?>{};
  final evidence = <Map<String, dynamic>>[];
  final stored = <String, Uint8List>{};
  Map<String, dynamic> content = contributionContent();
  String state = 'DRAFT';
  int version = 1;
  bool empty = false, failAfterCommit = false;
  String? loseResponseOn;
  bool loseUploadResponse = false;
  int uploadCount = 0;
  Future<Object?> Function(String, Map<String, dynamic>)? intercept;
  Map<String, dynamic> get currentVersion =>
      revision(state: state, version: version);
  @override
  Future<Object?> rpc(String name, Map<String, dynamic> params) async {
    calls.add((name, jsonDecode(jsonEncode(params)) as Map<String, dynamic>));
    if (intercept != null) return intercept!(name, params);
    if (name == 'list_locations') {
      final parent = params['p_parent_id'];
      return switch (parent) {
        null => [
          {
            'id': divisionId,
            'parentId': null,
            'kind': 'DIVISION',
            'code': 'sylhet-division',
            'nameEn': 'Sylhet Division',
            'nameBn': 'সিলেট বিভাগ',
          },
        ],
        divisionId => [
          {
            'id': districtId,
            'parentId': divisionId,
            'kind': 'DISTRICT',
            'code': 'sylhet',
            'nameEn': 'Sylhet',
            'nameBn': 'সিলেট',
          },
        ],
        districtId => [
          {
            'id': upazilaId,
            'parentId': districtId,
            'kind': 'UPAZILA',
            'code': 'jaintiapur',
            'nameEn': 'Jaintiapur',
            'nameBn': 'জৈন্তাপুর',
          },
        ],
        _ => [],
      };
    }
    if (name == 'read_own_submission') {
      return {
        ...currentVersion,
        'content': content,
        'citizenMessages': state == 'CHANGES_REQUESTED'
            ? ['Please add local context.']
            : [],
      };
    }
    if (name == 'list_own_submissions') {
      return empty
          ? []
          : [
              {...currentVersion, 'createdAt': '2026-11-26T01:00:00Z'},
            ];
    }
    if (name == 'list_evidence_uploads') return evidence;
    if (name == 'read_evidence_upload') {
      return evidence.firstWhere((v) => v['id'] == params['p_id']);
    }
    final key = params['p_key'] as String;
    if (results.containsKey(key)) return results[key];
    if (params['p_version'] != null &&
        params['p_version'] != version &&
        name != 'abandon_evidence_upload') {
      throw const PostgrestException(
        message: 'VERSION_CONFLICT',
        code: 'PT412',
      );
    }
    Object result;
    switch (name) {
      case 'create_submission_draft':
        content = Map.from(params['p_content'] as Map);
        empty = false;
        result = currentVersion;
      case 'update_submission_draft':
        content = Map.from(params['p_content'] as Map);
        version++;
        result = currentVersion;
      case 'transition_submission':
        state = 'SUBMITTED';
        version++;
        result = currentVersion;
      case 'reserve_evidence_upload':
        final metadata = params['p_metadata'] as Map;
        final row = {
          ...evidenceJson(submissionVersion: version),
          'originalName': metadata['name'],
          'declaredMimeType': metadata['mimeType'],
          'declaredBytes': metadata['bytes'],
          'uploaderSha256': metadata['sha256'],
          'description': metadata['description'],
          'creator': metadata['creator'],
        };
        evidence.add(row);
        result = row;
      case 'complete_evidence_upload':
        final row = evidence.first;
        row['state'] = 'UPLOADED';
        row['version'] = 2;
        content = {
          ...content,
          'mediaIds': [mediaId],
        };
        version++;
        result = {'media': row, 'submission': currentVersion};
      case 'abandon_evidence_upload':
        final row = evidence.first;
        row['state'] = 'ABANDONED';
        row['version'] = (row['version'] as int) + 1;
        content = {...content, 'mediaIds': <String>[]};
        version++;
        result = {'media': row, 'submission': currentVersion};
      default:
        throw StateError('Unexpected RPC $name');
    }
    results[key] = jsonDecode(jsonEncode(result));
    if (failAfterCommit || loseResponseOn == name) {
      failAfterCommit = false;
      loseResponseOn = null;
      throw TimeoutException('lost response');
    }
    return result;
  }

  @override
  Future<void> upload(String path, Uint8List bytes, String mime) async {
    uploadCount++;
    if (stored.containsKey(path)) {
      throw const StorageException('duplicate', statusCode: '409');
    }
    stored[path] = Uint8List.fromList(bytes);
    if (loseUploadResponse) {
      loseUploadResponse = false;
      throw TimeoutException('lost bytes response');
    }
  }

  @override
  Future<Uint8List> download(String path) async =>
      stored[path] ??
      (throw const StorageException('missing', statusCode: '404'));
}
