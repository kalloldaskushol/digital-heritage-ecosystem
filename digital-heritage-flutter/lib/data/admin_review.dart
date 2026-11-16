import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../l10n/heritage_localizations.dart';

const illustrativePurpose = 'ILLUSTRATIVE_WORKFLOW_ONLY';

enum ReviewStatus {
  submitted('Submitted'),
  underReview('Under Review'),
  changesRequested('Changes Requested'),
  approved('Approved'),
  rejected('Rejected');

  const ReviewStatus(this.label);
  final String label;
  static ReviewStatus decode(String label) => values.firstWhere(
    (s) => s.label == label,
    orElse: () => throw FormatException('Unknown review status: $label'),
  );
}

enum ReviewPillar {
  places('Places', 'building'),
  food('Food', 'bowl'),
  culture('Culture', 'community');

  const ReviewPillar(this.label, this.icon);
  final String label, icon;
  static ReviewPillar decode(String label) => values.firstWhere(
    (p) => p.label == label,
    orElse: () => throw FormatException('Unknown review pillar: $label'),
  );
}

class ReviewQueueSample {
  const ReviewQueueSample({
    required this.key,
    required this.title,
    required this.pillar,
    required this.location,
    required this.status,
    required this.description,
    required this.note,
    required this.purpose,
    required this.dataStatus,
  });
  final String key, title, location, description, note, purpose, dataStatus;
  final ReviewPillar pillar;
  final ReviewStatus status;
  factory ReviewQueueSample.fromJson(Map<String, dynamic> json) {
    if (json['purpose'] != illustrativePurpose ||
        json['location'] != 'Sylhet Pilot' ||
        json['dataStatus'] != 'NON_AUTHORITATIVE_PROTOTYPE') {
      throw const FormatException(
        'Review examples must remain explicitly illustrative and non-authoritative.',
      );
    }
    return ReviewQueueSample(
      key: json['key'] as String,
      title: json['title'] as String,
      pillar: ReviewPillar.decode(json['pillar'] as String),
      location: json['location'] as String,
      status: ReviewStatus.decode(json['status'] as String),
      description: json['description'] as String,
      note: json['note'] as String,
      purpose: json['purpose'] as String,
      dataStatus: json['dataStatus'] as String,
    );
  }
}

class ReviewQueueFilters {
  const ReviewQueueFilters({
    this.search = '',
    this.pillar,
    this.status,
    this.area = 'all',
  });
  final String search, area;
  final ReviewPillar? pillar;
  final ReviewStatus? status;
}

List<ReviewQueueSample> filterReviewQueue(
  List<ReviewQueueSample> samples,
  ReviewQueueFilters filters,
) => List.unmodifiable(
  samples.where(
    (sample) =>
        (filters.pillar == null || sample.pillar == filters.pillar) &&
        (filters.status == null || sample.status == filters.status) &&
        (filters.area == 'all' || filters.area == 'sylhet-pilot') &&
        bilingualMatches([
          sample.title,
          sample.pillar.label,
          sample.location,
          sample.status.label,
          sample.description,
        ], filters.search),
  ),
);

enum ReviewDecision {
  approve('Approve Contribution', ReviewStatus.approved, 'check'),
  changes('Request Changes', ReviewStatus.changesRequested, 'edit'),
  reject('Reject Contribution', ReviewStatus.rejected, 'x');

  const ReviewDecision(this.action, this.status, this.icon);
  final String action, icon;
  final ReviewStatus status;
}

String decisionFeedbackError(ReviewDecision decision, String feedback) =>
    decision == ReviewDecision.approve || feedback.trim().isNotEmpty
    ? ''
    : decision == ReviewDecision.changes
    ? 'Enter a reason for requesting changes.'
    : 'Enter a reason for rejecting the contribution.';

/// A transient decision snapshot, deliberately not a submission/status mutation.
class ReviewDecisionPreview {
  ReviewDecisionPreview({
    required this.decision,
    required String feedback,
    required List<bool> checks,
  }) : feedback = feedback.trim(),
       checks = List.unmodifiable(checks);
  final ReviewDecision decision;
  final String feedback;
  final List<bool> checks;
  String get purpose => illustrativePurpose;
}

class AdminReviewCatalog {
  AdminReviewCatalog({
    required List<ReviewQueueSample> samples,
    required List<String> checklist,
  }) : samples = List.unmodifiable(samples),
       checklist = List.unmodifiable(checklist);
  final List<ReviewQueueSample> samples;
  final List<String> checklist;
  ReviewQueueSample? find(String key) =>
      samples.where((s) => s.key == key).firstOrNull;
  factory AdminReviewCatalog.fromJson(Map<String, dynamic> json) {
    final samples = (json['samples'] as List)
        .map((s) => ReviewQueueSample.fromJson(s as Map<String, dynamic>))
        .toList();
    if (samples.map((s) => s.key).toSet().length != samples.length) {
      throw const FormatException('Duplicate review example key');
    }
    return AdminReviewCatalog(
      samples: samples,
      checklist: (json['checklist'] as List).cast<String>(),
    );
  }
}

abstract interface class AdminReviewRepository {
  Future<AdminReviewCatalog> load();
}

class FixtureAdminReviewRepository implements AdminReviewRepository {
  @override
  Future<AdminReviewCatalog> load() async => AdminReviewCatalog.fromJson(
    jsonDecode(
          await rootBundle.loadString('assets/data/admin_review_preview.json'),
        )
        as Map<String, dynamic>,
  );
}

final adminReviewRepositoryProvider = Provider<AdminReviewRepository>(
  (ref) => FixtureAdminReviewRepository(),
);
final adminReviewCatalogProvider = FutureProvider<AdminReviewCatalog>(
  (ref) => ref.watch(adminReviewRepositoryProvider).load(),
);
