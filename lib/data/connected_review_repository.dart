import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'account_repository.dart';
import 'contribution_repository.dart';

enum ReviewAction {
  begin('UNDER_REVIEW', 'Begin Review'),
  approve('APPROVED', 'Approve Contribution'),
  changes('CHANGES_REQUESTED', 'Request Changes'),
  reject('REJECTED', 'Reject Contribution');

  const ReviewAction(this.value, this.label);
  final String value, label;
  bool allowed(ContributionState state) => state == ContributionState.submitted
      ? this == begin
      : state == ContributionState.underReview && this != begin;
}

class ReviewEntry {
  const ReviewEntry(this.from, this.to, this.citizenMessage, this.internalNote);
  final ContributionState from, to;
  final String citizenMessage, internalNote;
  factory ReviewEntry.fromJson(Object? value) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException('Invalid review entry');
    }
    final from = ContributionState.decode(value['fromState']);
    final to = ContributionState.decode(value['toState']);
    final message = value['citizenMessage'], note = value['internalNote'];
    if (![
          ContributionState.submitted,
          ContributionState.underReview,
        ].contains(from) ||
        ![
          ContributionState.underReview,
          ContributionState.changesRequested,
          ContributionState.approved,
          ContributionState.rejected,
        ].contains(to) ||
        message is! String ||
        message.runes.length > 4000 ||
        note is! String ||
        note.runes.length > 8000) {
      throw const FormatException('Invalid review entry');
    }
    return ReviewEntry(from, to, message, note);
  }
}

class ReviewSubmission {
  ReviewSubmission(this.revision, this.content, List<ReviewEntry> history)
    : history = List.unmodifiable(history);
  final SubmissionVersion revision;
  final ContributionContent content;
  final List<ReviewEntry> history;
  factory ReviewSubmission.fromJson(Object? value) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException('Invalid review');
    }
    final revision = SubmissionVersion.fromJson(value);
    final content = ContributionContent.fromJson(value['content']);
    final history = value['reviews'];
    if (revision.state == ContributionState.draft ||
        content.geography == null ||
        history is! List ||
        history.length > 1000) {
      throw const FormatException('Invalid submitted snapshot');
    }
    return ReviewSubmission(
      revision,
      content,
      history.map(ReviewEntry.fromJson).toList(),
    );
  }
}

class ReviewSummary {
  const ReviewSummary(this.submission, this.createdAt);
  final ReviewSubmission submission;
  final String createdAt;
}

class ReviewPage {
  ReviewPage(List<ReviewSummary> items, this.cursor)
    : items = List.unmodifiable(items);
  final List<ReviewSummary> items;
  final ContributionCursor? cursor;
}

final connectedReviewRepositoryProvider =
    Provider.family<ConnectedReviewRepository, AccountIdentity>(
      (ref, actor) => ConnectedReviewRepository(
        ref.watch(contributionGatewayProvider)!,
        actor,
      ),
    );

/// Only narrow api RPCs and authenticated Storage reads. A role label is a UI
/// gate, not proof of an area grant: SQL always decides scope and self-review.
class ConnectedReviewRepository {
  ConnectedReviewRepository(this.gateway, this.actor);
  static const queuePageSize = 5;
  final ContributionGateway gateway;
  final AccountIdentity actor;
  void checkActor() {
    if (gateway.userId != actor.id) {
      throw const ContributionFailure('SESSION_REQUIRED');
    }
    if (!['ADMIN', 'SUPER_ADMIN'].contains(actor.role)) {
      throw const ContributionFailure('REVIEW_ACCESS_REQUIRED');
    }
  }

  Future<T> _read<T>(Future<T> Function() run) async {
    checkActor();
    try {
      final result = await run().timeout(const Duration(seconds: 25));
      checkActor();
      return result;
    } on ContributionFailure {
      rethrow;
    } on PostgrestException catch (e) {
      throw ContributionFailure(
        const {
              'PT401': 'SESSION_REQUIRED',
              'PT403': 'ACCOUNT_UNAVAILABLE',
              'PT404': 'NOT_FOUND',
              'PT412': 'VERSION_CONFLICT',
              'PT409': 'INVALID_TRANSITION',
              'PT422': 'INVALID_INPUT',
            }[e.code] ??
            'UNAVAILABLE',
      );
    } on Object {
      throw const ContributionFailure('UNAVAILABLE');
    }
  }

  Future<ReviewSubmission> read(String id) => _read(() async {
    if (!validContributionId(id)) throw const ContributionFailure('NOT_FOUND');
    final result = ReviewSubmission.fromJson(
      await gateway.rpc('read_review_submission', {'p_id': id}),
    );
    if (result.revision.id != id) {
      throw const FormatException('Wrong snapshot ID');
    }
    return result;
  });
  Future<ReviewPage> page([ContributionCursor? cursor]) => _read(() async {
    final rows = await gateway.rpc('list_review_queue', {
      'p_limit': queuePageSize + 1,
      'p_before_time': cursor?.time,
      'p_before_id': cursor?.id,
    });
    if (rows is! List || rows.length > queuePageSize + 1) {
      throw const FormatException('Invalid queue page');
    }
    final parsed = <({String id, String time})>[];
    for (final row in rows) {
      final revision = SubmissionVersion.fromJson(row);
      if (row is! Map<String, dynamic> ||
          row['createdAt'] is! String ||
          (row['createdAt'] as String).length > 40 ||
          DateTime.tryParse(row['createdAt'] as String) == null ||
          ![
            ContributionState.submitted,
            ContributionState.underReview,
          ].contains(revision.state)) {
        throw const FormatException('Invalid queue row');
      }
      parsed.add((id: revision.id, time: row['createdAt'] as String));
    }
    if (parsed.map((r) => r.id).toSet().length != parsed.length) {
      throw const FormatException('Duplicate queue row');
    }
    final items = await Future.wait(
      parsed
          .take(queuePageSize)
          .map((row) async => ReviewSummary(await read(row.id), row.time)),
    );
    return ReviewPage(
      items,
      parsed.length > queuePageSize
          ? ContributionCursor(
              items.last.createdAt,
              items.last.submission.revision.id,
            )
          : null,
    );
  });
  Future<List<PilotLocation>> locations() {
    checkActor();
    return ContributionRepository(gateway, actor.id).locations();
  }

  Future<PrivateEvidence> evidence(
    String submissionId,
    String mediaId,
  ) => _read(() async {
    if (!validContributionId(submissionId) || !validContributionId(mediaId)) {
      throw const ContributionFailure('NOT_FOUND');
    }
    // list_evidence_uploads is owner-only. Read only explicitly submitted IDs.
    final snapshot = await read(submissionId);
    if (!snapshot.content.mediaIds.contains(mediaId)) {
      throw const ContributionFailure('NOT_FOUND');
    }
    final media = PrivateEvidence.fromJson(
      await gateway.rpc('read_evidence_upload', {'p_id': mediaId}),
    );
    _validateEvidence(media, submissionId, mediaId);
    return media;
  });
  void _validateEvidence(
    PrivateEvidence media,
    String submissionId,
    String mediaId,
  ) {
    final parts = media.path.split('/');
    if (media.id != mediaId ||
        media.submissionId != submissionId ||
        media.state != 'UPLOADED' ||
        parts.length != 3 ||
        !validContributionId(parts.first) ||
        parts[1] != mediaId ||
        parts[2] != 'evidence.bin') {
      throw const ContributionFailure('NOT_FOUND');
    }
  }

  Future<Uint8List> download(
    String submissionId,
    String mediaId,
  ) => _read(() async {
    // Re-read the submitted snapshot AND media authorization before every file.
    // The owner segment is not the Admin ID. Do not loosen citizen-owner reads.
    final media = await evidence(submissionId, mediaId);
    checkActor();
    final bytes = await gateway.download(media.path);
    checkEvidenceBytes(bytes, media.mime, media.byteCount, media.checksum);
    return bytes;
  });
}

class ReviewCommand {
  const ReviewCommand({
    required this.revision,
    required this.action,
    required this.message,
    required this.note,
  });
  final SubmissionVersion revision;
  final ReviewAction action;
  final String message, note;
  void validate() {
    if (!action.allowed(revision.state)) {
      throw const ContributionFailure('INVALID_TRANSITION');
    }
    if (!validContributionId(revision.id) ||
        revision.version < 1 ||
        message.runes.length > 4000 ||
        note.runes.length > 8000 ||
        ([ReviewAction.changes, ReviewAction.reject].contains(action) &&
            message.trim().isEmpty)) {
      throw const ContributionFailure('INVALID_INPUT');
    }
  }

  Map<String, dynamic> toParams() => {
    'p_id': revision.id,
    'p_version': revision.version,
    'p_next': action.value,
    'p_citizen_message': message,
    'p_internal_note': note,
  };
}

/// Freeze the entire decision, including its version and literal notes, until
/// an uncertain response is resolved. No second click can choose a new action.
class ReviewMutation {
  ReviewMutation(this.repository)
    : _mutation = ContributionMutation(
        ContributionRepository(repository.gateway, repository.actor.id),
      );
  final ConnectedReviewRepository repository;
  final ContributionMutation _mutation;
  ReviewCommand? _pending;
  bool get busy => _mutation.busy;
  bool get uncertain => _mutation.uncertain;
  ReviewCommand? get pending => _pending;
  Future<SubmissionVersion> send(ReviewCommand command) async {
    repository.checkActor();
    if (uncertain) throw const ContributionFailure('UNCERTAIN');
    if (busy) throw const ContributionFailure('BUSY');
    command.validate();
    _pending = command;
    return _sendPending();
  }

  Future<SubmissionVersion> retry() async {
    repository.checkActor();
    if (_pending == null || !uncertain) {
      throw const ContributionFailure('INVALID_INPUT');
    }
    return _sendPending();
  }

  Future<SubmissionVersion> _sendPending() async {
    final command = _pending!;
    try {
      final result = await _mutation.send(
        'transition_submission',
        command.toParams(),
        (raw) {
          final version = SubmissionVersion.fromJson(raw);
          if (version.id != command.revision.id ||
              version.state.value != command.action.value ||
              version.version != command.revision.version + 1) {
            throw const FormatException('Unconfirmed decision response');
          }
          return version;
        },
      );
      repository.checkActor();
      _pending = null;
      return result;
    } finally {
      if (!_mutation.busy && !_mutation.uncertain) _pending = null;
    }
  }
}
