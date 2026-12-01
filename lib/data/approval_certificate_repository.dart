import 'dart:convert';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'contribution_repository.dart';
import 'pilot_location_repository.dart';

const approvalCertificateByteLimit = 2 * 1024 * 1024;

enum ApprovalCertificateAccess { applicant, staff }

class StaffCertificateEntry {
  const StaffCertificateEntry(this.submissionId, this.title, this.cursor);

  final String submissionId, title;
  final ContributionCursor cursor;

  factory StaffCertificateEntry.fromJson(Object? raw) {
    if (raw is! Map ||
        !validContributionId(raw['id']) ||
        !validContributionId(raw['submissionId']) ||
        raw['title'] is! String ||
        raw['approvedAt'] is! String ||
        DateTime.tryParse(raw['approvedAt'] as String) == null) {
      throw const FormatException('Invalid certificate listing');
    }
    return StaffCertificateEntry(
      raw['submissionId'] as String,
      raw['title'] as String,
      ContributionCursor(raw['approvedAt'] as String, raw['id'] as String),
    );
  }
}

class ApprovalCertificate {
  const ApprovalCertificate({
    required this.state,
    this.id,
    this.recordId,
    this.path,
    this.checksum,
    this.byteCount,
  });
  final String state;
  final String? id, recordId, path, checksum;
  final int? byteCount;
  bool get pending => ['PENDING', 'PROCESSING', 'RETRY'].contains(state);
  factory ApprovalCertificate.fromJson(Object? raw, String submissionId) {
    if (raw is! Map ||
        ![
          'PENDING',
          'PROCESSING',
          'RETRY',
          'READY',
          'LEGACY_NOT_ISSUED',
        ].contains(raw['state'])) {
      throw const FormatException('Invalid certificate');
    }
    if (raw['state'] == 'LEGACY_NOT_ISSUED') {
      return const ApprovalCertificate(state: 'LEGACY_NOT_ISSUED');
    }
    if (!validContributionId(raw['id']) ||
        !validContributionId(raw['recordId']) ||
        raw['bucket'] != 'approval-certificates') {
      throw const FormatException('Invalid certificate identity');
    }
    if (raw['state'] == 'READY' &&
        (raw['path'] != '$submissionId/${raw['id']}.pdf' ||
            raw['bytes'] is! int ||
            raw['bytes'] < 1 ||
            raw['bytes'] > approvalCertificateByteLimit ||
            raw['sha256'] is! String ||
            !RegExp(r'^[a-f0-9]{64}$').hasMatch(raw['sha256'] as String))) {
      throw const FormatException('Invalid certificate receipt');
    }
    return ApprovalCertificate(
      state: raw['state'] as String,
      id: raw['id'] as String,
      recordId: raw['recordId'] as String,
      path: raw['path'] as String?,
      byteCount: raw['bytes'] as int?,
      checksum: raw['sha256'] as String?,
    );
  }
}

class ApprovalCertificateRepository {
  ApprovalCertificateRepository({
    required this.rpc,
    required this.download,
    required this.currentUserId,
  });
  final LocationRpc rpc;
  final Future<Uint8List> Function(String path) download;
  final String? Function() currentUserId;
  void checkOwner(String owner) {
    if (currentUserId() != owner) {
      throw const ContributionFailure('SESSION_REQUIRED');
    }
  }

  Future<(List<StaffCertificateEntry>, ContributionCursor?)> listStaff(
    String viewer,
    ContributionCursor? cursor,
  ) async {
    checkOwner(viewer);
    const pageSize = 10;
    final raw = await rpc('list_staff_approval_certificates', {
      'p_limit': pageSize + 1,
      if (cursor != null) 'p_before_time': cursor.time,
      if (cursor != null) 'p_before_id': cursor.id,
    }).timeout(const Duration(seconds: 25));
    checkOwner(viewer);
    if (raw is! List || raw.length > pageSize + 1) {
      throw const FormatException('Invalid certificate listing');
    }
    final entries = raw
        .take(pageSize)
        .map(StaffCertificateEntry.fromJson)
        .toList();
    return (entries, raw.length > pageSize ? entries.last.cursor : null);
  }

  Future<ApprovalCertificate> read(
    String owner,
    String submissionId, {
    ApprovalCertificateAccess access = ApprovalCertificateAccess.applicant,
  }) async {
    checkOwner(owner);
    if (!validContributionId(submissionId)) {
      throw const ContributionFailure('NOT_FOUND');
    }
    final rpcName = access == ApprovalCertificateAccess.staff
        ? 'read_staff_approval_certificate'
        : 'read_own_approval_certificate';
    final raw = await rpc(rpcName, {
      'p_submission_id': submissionId,
    }).timeout(const Duration(seconds: 25));
    checkOwner(owner);
    return ApprovalCertificate.fromJson(raw, submissionId);
  }

  Future<(ApprovalCertificate, Uint8List)> fetch(
    String owner,
    String submissionId, {
    ApprovalCertificateAccess access = ApprovalCertificateAccess.applicant,
  }) async {
    final item = await read(owner, submissionId, access: access);
    if (item.state != 'READY') {
      throw const ContributionFailure('CERTIFICATE_NOT_READY');
    }
    final bytes = await download(
      item.path!,
    ).timeout(const Duration(seconds: 30));
    checkOwner(owner);
    if (bytes.length != item.byteCount ||
        bytes.length > approvalCertificateByteLimit ||
        bytes.length < 5 ||
        ascii.decode(bytes.sublist(0, 5), allowInvalid: true) != '%PDF-' ||
        sha256.convert(bytes).toString() != item.checksum) {
      throw const ContributionFailure('FILE_MISMATCH');
    }
    return (item, bytes);
  }
}

final approvalCertificateRepositoryProvider =
    Provider<ApprovalCertificateRepository?>((ref) => null);
