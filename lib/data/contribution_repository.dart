import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

bool validContributionId(Object? value) =>
    value is String &&
    RegExp(
      r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
      caseSensitive: false,
    ).hasMatch(value);

class ContributionFailure implements Exception {
  const ContributionFailure(this.code);
  final String code;
  @override
  String toString() => code; // Never show server details or private object paths.
}

Map<String, dynamic> _map(Object? value) {
  if (value is! Map<String, dynamic>) {
    throw const FormatException('Invalid response');
  }
  return value;
}

String _text(Map<String, dynamic> map, String key, [int limit = 20000]) {
  final value = map[key];
  if (value is! String || value.runes.length > limit) {
    throw const FormatException('Invalid text');
  }
  return value;
}

String _id(Object? value) {
  if (!validContributionId(value)) throw const FormatException('Invalid ID');
  return value as String;
}

int _version(Object? value) {
  if (value is! int || value < 1) {
    throw const FormatException('Invalid version');
  }
  return value;
}

enum ContributionState {
  draft('DRAFT', 'Draft'),
  submitted('SUBMITTED', 'Submitted'),
  underReview('UNDER_REVIEW', 'Under Review'),
  changesRequested('CHANGES_REQUESTED', 'Changes Requested'),
  approved('APPROVED', 'Approved'),
  rejected('REJECTED', 'Rejected');

  const ContributionState(this.value, this.label);
  final String value, label;
  bool get editable => this == draft || this == changesRequested;
  static ContributionState decode(Object? value) => values.firstWhere(
    (s) => s.value == value,
    orElse: () => throw const FormatException('Invalid state'),
  );
}

class SubmissionVersion {
  const SubmissionVersion(this.id, this.state, this.version);
  final String id;
  final ContributionState state;
  final int version;
  factory SubmissionVersion.fromJson(Object? value) {
    final v = _map(value);
    return SubmissionVersion(
      _id(v['id']),
      ContributionState.decode(v['state']),
      _version(v['version']),
    );
  }
}

class PilotLocation {
  const PilotLocation({
    required this.id,
    required this.code,
    required this.nameEn,
    required this.nameBn,
    required this.geography,
  });
  final String id, code, nameEn, nameBn;
  final Map<String, String> geography;
}

class ContributionContent {
  ContributionContent({
    required this.category,
    required this.placeType,
    required this.title,
    required this.description,
    required Map<String, String>? geography,
    required this.localArea,
    required this.history,
    required this.hasTraditionBearer,
    required this.traditionBearer,
    required List<String> mediaIds,
  }) : geography = geography == null ? null : Map.unmodifiable(geography),
       mediaIds = List.unmodifiable(mediaIds);
  final String category,
      title,
      description,
      localArea,
      history,
      traditionBearer;
  final String? placeType;
  final Map<String, String>? geography;
  final bool hasTraditionBearer;
  final List<String> mediaIds;
  factory ContributionContent.fromJson(Object? value) {
    final v = _map(value);
    const fields = [
      'category',
      'placeType',
      'title',
      'description',
      'geography',
      'localArea',
      'history',
      'hasTraditionBearer',
      'traditionBearer',
      'mediaIds',
    ];
    if (v.length != fields.length ||
        !fields.every(v.containsKey) ||
        !['PLACE', 'FOOD', 'CULTURE'].contains(v['category']) ||
        !['HERITAGE', 'TOURISM', null].contains(v['placeType']) ||
        ((v['category'] == 'PLACE') != (v['placeType'] != null)) ||
        v['hasTraditionBearer'] is! bool) {
      throw const FormatException('Invalid content');
    }
    Map<String, String>? geography;
    if (v['geography'] != null) {
      final geo = _map(v['geography']);
      const fields = ['divisionId', 'districtId', 'upazilaId'];
      if (geo.length != 3 || !fields.every(geo.containsKey)) {
        throw const FormatException('Invalid geography');
      }
      geography = {for (final k in fields) k: _id(geo[k])};
    }
    final ids = v['mediaIds'];
    if (ids is! List || ids.length > 3 || ids.toSet().length != ids.length) {
      throw const FormatException('Invalid media');
    }
    return ContributionContent(
      category: v['category'] as String,
      placeType: v['placeType'] as String?,
      title: _text(v, 'title', 300),
      description: _text(v, 'description'),
      geography: geography,
      localArea: _text(v, 'localArea', 1000),
      history: _text(v, 'history'),
      hasTraditionBearer: v['hasTraditionBearer'] as bool,
      traditionBearer: _text(v, 'traditionBearer', 2000),
      mediaIds: ids.map(_id).toList(),
    );
  }
  Map<String, dynamic> toJson() => {
    'category': category,
    'placeType': placeType,
    'title': title,
    'description': description,
    'geography': geography,
    'localArea': localArea,
    'history': history,
    'hasTraditionBearer': hasTraditionBearer,
    'traditionBearer': traditionBearer,
    'mediaIds': mediaIds,
  };
  void validate({bool complete = false}) {
    try {
      ContributionContent.fromJson(toJson());
    } on FormatException {
      throw const ContributionFailure('INVALID_INPUT');
    }
    if (complete &&
        (title.trim().isEmpty ||
            description.trim().isEmpty ||
            geography == null)) {
      throw const ContributionFailure('REQUIRED_FIELDS');
    }
  }
}

class OwnSubmission {
  const OwnSubmission(this.revision, this.content, this.citizenMessages);
  final SubmissionVersion revision;
  final ContributionContent content;
  final List<String> citizenMessages;
  factory OwnSubmission.fromJson(Object? value) {
    final v = _map(value), messages = v['citizenMessages'];
    if (messages is! List ||
        !messages.every((m) => m is String && m.length <= 8000)) {
      throw const FormatException('Invalid feedback');
    }
    return OwnSubmission(
      SubmissionVersion.fromJson(v),
      ContributionContent.fromJson(v['content']),
      List.unmodifiable(messages.cast<String>()),
    );
  }
}

class ContributionSummary {
  const ContributionSummary(this.submission, this.createdAt);
  final OwnSubmission submission;
  final String createdAt;
}

class ContributionCursor {
  const ContributionCursor(this.time, this.id);
  final String time, id;
}

class ContributionPage {
  const ContributionPage(this.items, this.cursor);
  final List<ContributionSummary> items;
  final ContributionCursor? cursor;
}

const evidenceByteLimit = 5 * 1024 * 1024;
const evidenceMimeTypes = [
  'image/jpeg',
  'image/png',
  'image/webp',
  'audio/mpeg',
  'audio/wav',
  'audio/ogg',
  'audio/mp4',
];

class PrivateEvidence {
  const PrivateEvidence({
    required this.id,
    required this.submissionId,
    required this.submissionVersion,
    required this.path,
    required this.name,
    required this.mime,
    required this.byteCount,
    required this.checksum,
    required this.description,
    required this.creator,
    required this.state,
    required this.version,
  });
  final String id,
      submissionId,
      path,
      name,
      mime,
      checksum,
      description,
      creator,
      state;
  final int submissionVersion, byteCount, version;
  factory PrivateEvidence.fromJson(Object? value) {
    final v = _map(value);
    if (v['bucket'] != 'heritage-evidence' ||
        v['rightsStatus'] != 'prototype-only' ||
        v['validationState'] != 'UNVALIDATED' ||
        !['RESERVED', 'UPLOADED', 'ABANDONED'].contains(v['state']) ||
        !evidenceMimeTypes.contains(v['declaredMimeType']) ||
        v['declaredBytes'] is! int ||
        (v['declaredBytes'] as int) < 1 ||
        (v['declaredBytes'] as int) > evidenceByteLimit ||
        !RegExp(r'^[a-f0-9]{64}$').hasMatch(_text(v, 'uploaderSha256', 64))) {
      throw const FormatException('Invalid evidence');
    }
    return PrivateEvidence(
      id: _id(v['id']),
      submissionId: _id(v['submissionId']),
      submissionVersion: _version(v['submissionVersion']),
      path: _text(v, 'path', 200),
      name: _text(v, 'originalName', 200),
      mime: v['declaredMimeType'] as String,
      byteCount: v['declaredBytes'] as int,
      checksum: v['uploaderSha256'] as String,
      description: _text(v, 'description', 1000),
      creator: _text(v, 'creator', 200),
      state: v['state'] as String,
      version: _version(v['version']),
    );
  }
}

class EvidenceResult {
  const EvidenceResult(this.media, this.submission);
  final PrivateEvidence media;
  final SubmissionVersion submission;
  factory EvidenceResult.fromJson(Object? value) {
    final v = _map(value);
    final result = EvidenceResult(
      PrivateEvidence.fromJson(v['media']),
      SubmissionVersion.fromJson(v['submission']),
    );
    if (result.media.submissionId != result.submission.id) {
      throw const FormatException('Invalid evidence result');
    }
    return result;
  }
}

/// No table access, public URLs, service keys, or local-storage copies of account data.
abstract interface class ContributionGateway {
  String? get userId;
  Future<Object?> rpc(String name, Map<String, dynamic> params);
  Future<void> upload(String path, Uint8List bytes, String mime);
  Future<Uint8List> download(String path);
}

class SupabaseContributionGateway implements ContributionGateway {
  SupabaseContributionGateway(this.client);
  final SupabaseClient client;
  @override
  String? get userId => client.auth.currentUser?.id;
  @override
  Future<Object?> rpc(String name, Map<String, dynamic> params) =>
      client.schema('api').rpc(name, params: params);
  @override
  Future<void> upload(String path, Uint8List bytes, String mime) async {
    await client.storage
        .from('heritage-evidence')
        .uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(
            contentType: mime,
            cacheControl: '0',
            upsert: false,
          ),
        );
  }

  @override
  Future<Uint8List> download(String path) =>
      client.storage.from('heritage-evidence').download(path);
}

final contributionGatewayProvider = Provider<ContributionGateway?>(
  (ref) => null,
);
final contributionRepositoryProvider =
    Provider.family<ContributionRepository, String>(
      (ref, owner) => ContributionRepository(
        ref.watch(contributionGatewayProvider)!,
        owner,
      ),
    );

class ContributionRepository {
  ContributionRepository(this.gateway, this.owner);
  final ContributionGateway gateway;
  final String owner;
  void checkOwner() {
    if (gateway.userId != owner) {
      throw const ContributionFailure('SESSION_REQUIRED');
    }
  }

  Future<T> _read<T>(Future<T> Function() run) async {
    checkOwner();
    try {
      final value = await run().timeout(const Duration(seconds: 25));
      checkOwner();
      return value;
    } on ContributionFailure {
      rethrow;
    } on PostgrestException catch (e) {
      throw _rpcFailure(e);
    } on Object {
      throw const ContributionFailure('UNAVAILABLE');
    }
  }

  Future<OwnSubmission> read(String id) => _read(() async {
    if (!validContributionId(id)) throw const ContributionFailure('NOT_FOUND');
    final item = OwnSubmission.fromJson(
      await gateway.rpc('read_own_submission', {'p_id': id}),
    );
    if (item.revision.id != id) {
      throw const FormatException('Invalid response ID');
    }
    return item;
  });
  Future<List<PilotLocation>> locations() => _read(() async {
    Future<List<Map<String, dynamic>>> rows(String? parent) async {
      final data = await gateway.rpc('list_locations', {'p_parent_id': parent});
      if (data is! List || data.length > 100) {
        throw const FormatException('Invalid locations');
      }
      return data.map((v) {
        final row = _map(v);
        _id(row['id']);
        for (final key in ['code', 'nameEn', 'nameBn']) {
          _text(row, key, 300);
        }
        return row;
      }).toList();
    }

    final result = <PilotLocation>[];
    for (final division in (await rows(
      null,
    )).where((v) => v['kind'] == 'DIVISION' && v['parentId'] == null)) {
      for (final district in (await rows(division['id'] as String)).where(
        (v) => v['kind'] == 'DISTRICT' && v['parentId'] == division['id'],
      )) {
        for (final u in (await rows(district['id'] as String)).where(
          (v) => v['kind'] == 'UPAZILA' && v['parentId'] == district['id'],
        )) {
          result.add(
            PilotLocation(
              id: u['id'] as String,
              code: u['code'] as String,
              nameEn: u['nameEn'] as String,
              nameBn: u['nameBn'] as String,
              geography: Map.unmodifiable({
                'divisionId': division['id'] as String,
                'districtId': district['id'] as String,
                'upazilaId': u['id'] as String,
              }),
            ),
          );
        }
      }
    }
    if (result.map((v) => v.id).toSet().length != result.length) {
      throw const FormatException('Duplicate locations');
    }
    return List.unmodifiable(result);
  });
  Future<ContributionPage> list([ContributionCursor? cursor]) =>
      _read(() async {
        final raw = await gateway.rpc('list_own_submissions', {
          'p_limit': 10,
          'p_before_time': cursor?.time,
          'p_before_id': cursor?.id,
        });
        if (raw is! List || raw.length > 10) {
          throw const FormatException('Invalid page');
        }
        final items = <ContributionSummary>[];
        for (final r in raw) {
          final v = _map(r),
              revision = SubmissionVersion.fromJson(r),
              time = _text(v, 'createdAt', 40);
          if (DateTime.tryParse(time) == null) {
            throw const FormatException('Invalid timestamp');
          }
          items.add(ContributionSummary(await read(revision.id), time));
        }
        return ContributionPage(
          List.unmodifiable(items),
          items.length == 10
              ? ContributionCursor(
                  items.last.createdAt,
                  items.last.submission.revision.id,
                )
              : null,
        );
      });
  Future<List<PrivateEvidence>> evidence(String id) => _read(() async {
    final raw = await gateway.rpc('list_evidence_uploads', {
      'p_submission_id': _id(id),
    });
    if (raw is! List || raw.length > 3) {
      throw const FormatException('Invalid evidence list');
    }
    final result = raw.map(PrivateEvidence.fromJson).toList();
    if (result.any((v) => v.submissionId != id)) {
      throw const FormatException('Invalid evidence owner');
    }
    for (final item in result) {
      _checkPath(item);
    }
    return List.unmodifiable(result);
  });
  void _checkPath(PrivateEvidence media) {
    if (media.path != '$owner/${media.id}/evidence.bin') {
      throw const ContributionFailure('UNAVAILABLE');
    }
  }

  Future<Uint8List> download(PrivateEvidence media) => _read(() async {
    _checkPath(media);
    // Recheck current authorization/metadata before every private file read.
    final current = PrivateEvidence.fromJson(
      await gateway.rpc('read_evidence_upload', {'p_id': media.id}),
    );
    _checkPath(current);
    if (current.id != media.id || current.submissionId != media.submissionId) {
      throw const ContributionFailure('UNAVAILABLE');
    }
    if (current.state != 'UPLOADED') {
      throw const ContributionFailure('NOT_FOUND');
    }
    final bytes = await gateway.download(current.path);
    checkEvidenceBytes(
      bytes,
      current.mime,
      current.byteCount,
      current.checksum,
    );
    return bytes;
  });
  Future<void> upload(PrivateEvidence media, Uint8List bytes) => _read(
    () async {
      _checkPath(media);
      checkEvidenceBytes(bytes, media.mime, media.byteCount, media.checksum);
      try {
        await gateway.upload(media.path, bytes, media.mime);
      } on Object {
        checkOwner();
        // Lost upload responses and duplicate paths never cause an overwrite.
        final stored = await gateway.download(media.path);
        checkEvidenceBytes(stored, media.mime, media.byteCount, media.checksum);
      }
    },
  );
}

ContributionFailure _rpcFailure(PostgrestException e) {
  const safe = [
    'INVALID_GEOGRAPHY',
    'REQUIRED_FIELDS',
    'MEDIA_LIMIT',
    'MEDIA_ACCOUNT_BUDGET',
    'UPLOAD_EXPIRED',
  ];
  if (safe.contains(e.message)) return ContributionFailure(e.message);
  return ContributionFailure(
    const {
          'PT401': 'SESSION_REQUIRED',
          'PT403': 'ACCOUNT_UNAVAILABLE',
          'PT404': 'NOT_FOUND',
          'PT412': 'VERSION_CONFLICT',
          'PT428': 'INVALID_INPUT',
          'PT409': 'INVALID_TRANSITION',
          'PT422': 'INVALID_INPUT',
        }[e.code] ??
        'UNAVAILABLE',
  );
}

/// One frozen command per editor. A lost/malformed response must be retried with
/// the same key AND payload before any other remote write is allowed.
class ContributionMutation {
  ContributionMutation(this.repository);
  final ContributionRepository repository;
  String? _name;
  Map<String, dynamic>? _params;
  bool busy = false;
  bool get uncertain => _name != null;
  String? get operation => _name;
  Future<T> send<T>(
    String name,
    Map<String, dynamic> params,
    T Function(Object?) decode,
  ) async {
    repository.checkOwner();
    if (busy) throw const ContributionFailure('BUSY');
    if (_name != null && _name != name) {
      throw const ContributionFailure('UNCERTAIN');
    }
    _name ??= name;
    _params ??=
        jsonDecode(jsonEncode({...params, 'p_key': const Uuid().v4()}))
            as Map<String, dynamic>;
    busy = true;
    try {
      final raw = await repository.gateway
          .rpc(_name!, _params!)
          .timeout(const Duration(seconds: 25));
      repository.checkOwner();
      final result = decode(raw);
      _name = null;
      _params = null;
      return result;
    } on PostgrestException catch (e) {
      final failure = _rpcFailure(e);
      if (failure.code != 'UNAVAILABLE') {
        _name = null;
        _params = null;
      }
      throw failure.code == 'UNAVAILABLE'
          ? const ContributionFailure('UNCERTAIN')
          : failure;
    } on ContributionFailure {
      rethrow;
    } on Object {
      throw const ContributionFailure('UNCERTAIN');
    } finally {
      busy = false;
    }
  }
}

String evidenceMimeForName(String name) =>
    switch (name.split('.').last.toLowerCase()) {
      'jpg' || 'jpeg' => 'image/jpeg',
      'png' => 'image/png',
      'webp' => 'image/webp',
      'mp3' => 'audio/mpeg',
      'wav' => 'audio/wav',
      'ogg' => 'audio/ogg',
      'm4a' => 'audio/mp4',
      _ => throw const ContributionFailure('INVALID_FILE'),
    };
void checkEvidenceBytes(
  Uint8List bytes,
  String mime,
  int size,
  String checksum,
) {
  if (bytes.isEmpty ||
      bytes.length > evidenceByteLimit ||
      bytes.length != size ||
      sha256.convert(bytes).toString() != checksum ||
      !matchesEvidenceHeader(bytes, mime)) {
    throw const ContributionFailure('FILE_MISMATCH');
  }
}

/// Container screening only. Never a claim of malware scanning or verification.
bool matchesEvidenceHeader(Uint8List b, String mime) {
  String ascii(int start, int end) =>
      String.fromCharCodes(b.sublist(start, end));
  bool riff() =>
      b.length >= 12 &&
      ByteData.sublistView(b).getUint32(4, Endian.little) + 8 == b.length;
  return switch (mime) {
    'image/jpeg' =>
      b.length >= 4 &&
          b[0] == 255 &&
          b[1] == 216 &&
          b[2] == 255 &&
          b[b.length - 2] == 255 &&
          b.last == 217,
    'image/png' =>
      b.length >= 45 &&
          base64Encode(b.sublist(0, 8)) == 'iVBORw0KGgo=' &&
          ascii(12, 16) == 'IHDR' &&
          ascii(b.length - 8, b.length - 4) == 'IEND',
    'image/webp' => riff() && ascii(0, 4) == 'RIFF' && ascii(8, 12) == 'WEBP',
    'audio/wav' => riff() && ascii(0, 4) == 'RIFF' && ascii(8, 12) == 'WAVE',
    'audio/ogg' => b.length >= 27 && ascii(0, 4) == 'OggS' && b[4] == 0,
    'audio/mpeg' =>
      b.length >= 10 &&
          (ascii(0, 3) == 'ID3' || (b[0] == 255 && (b[1] & 224) == 224)),
    'audio/mp4' =>
      b.length >= 16 &&
          ascii(4, 8) == 'ftyp' &&
          ['M4A ', 'M4B ', 'isom', 'mp42', 'mp41'].contains(ascii(8, 12)),
    _ => false,
  };
}
