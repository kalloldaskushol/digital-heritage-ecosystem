import 'dart:convert';
import 'package:digital_heritage_app/data/admin_review.dart';
import 'package:digital_heritage_app/data/heritage_repository.dart';
import 'package:digital_heritage_app/data/models.dart';
import 'package:digital_heritage_app/l10n/heritage_localizations.dart';
import 'package:digital_heritage_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Fixture invariants remain useful; retired screen behavior is covered by
// admin_workspace_routes_test.dart rather than obsolete decision previews.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AdminReviewCatalog catalog;
  late HeritageCatalog heritage;
  setUpAll(() async {
    catalog = await FixtureAdminReviewRepository().load();
    heritage = await FixtureHeritageRepository().loadCatalog();
  });
  test(
    'review fixtures are immutable, fictional, independent from heritage records',
    () {
      expect(catalog.samples.map((s) => s.key), [
        'example-place',
        'example-food',
        'example-culture',
      ]);
      expect(catalog.checklist, hasLength(4));
      for (final sample in catalog.samples) {
        expect(sample.purpose, illustrativePurpose);
        expect(sample.dataStatus, 'NON_AUTHORITATIVE_PROTOTYPE');
        expect(sample.location, 'Sylhet Pilot');
        expect(heritage.savableIds, isNot(contains(sample.key)));
      }
      expect(() => catalog.samples.clear(), throwsUnsupportedError);
      expect(() => catalog.checklist.clear(), throwsUnsupportedError);
      expect(catalog.find('unknown'), isNull);
    },
  );
  test(
    'invalid status, purpose, place assignment and duplicate keys are rejected',
    () {
      final raw =
          jsonDecode(
                jsonEncode({
                  'samples': [
                    {
                      'key': 'example',
                      'title': 'Example',
                      'pillar': 'Places',
                      'location': 'Sylhet Pilot',
                      'status': 'Submitted',
                      'description': 'Example',
                      'note': 'Example',
                      'purpose': illustrativePurpose,
                      'dataStatus': 'NON_AUTHORITATIVE_PROTOTYPE',
                    },
                  ],
                  'checklist': ['Example'],
                }),
              )
              as Map<String, dynamic>;
      for (final field in [
        'purpose',
        'dataStatus',
        'location',
        'status',
        'pillar',
      ]) {
        final sample = Map<String, dynamic>.from(
          (raw['samples'] as List).first as Map,
        );
        sample[field] = 'invalid';
        expect(() => ReviewQueueSample.fromJson(sample), throwsFormatException);
      }
      expect(
        () => AdminReviewCatalog.fromJson({
          ...raw,
          'samples': [...raw['samples'], ...raw['samples']],
        }),
        throwsFormatException,
      );
    },
  );
  test('bilingual queue filters never assign examples to an upazila', () {
    expect(
      filterReviewQueue(catalog.samples, const ReviewQueueFilters()),
      hasLength(3),
    );
    expect(
      filterReviewQueue(
        catalog.samples,
        const ReviewQueueFilters(pillar: ReviewPillar.food),
      ).single.key,
      'example-food',
    );
    expect(
      filterReviewQueue(
        catalog.samples,
        const ReviewQueueFilters(status: ReviewStatus.approved),
      ),
      isEmpty,
    );
    for (final area in ['jaintiapur', 'kulaura', 'sylhet-sadar', 'unknown']) {
      expect(
        filterReviewQueue(catalog.samples, ReviewQueueFilters(area: area)),
        isEmpty,
      );
    }
    expect(
      filterReviewQueue(
        catalog.samples,
        const ReviewQueueFilters(area: 'sylhet-pilot'),
      ),
      hasLength(3),
    );
    final bn = lookupAppLocalizations(const Locale('bn'));
    for (final sample in catalog.samples) {
      for (final query in [sample.title, translated(sample.title, bn)]) {
        expect(
          filterReviewQueue(
            catalog.samples,
            ReviewQueueFilters(search: query),
          ).single.key,
          sample.key,
        );
      }
    }
  });
  test(
    'changes and rejection require reasons; approval does not require optional checks',
    () {
      expect(decisionFeedbackError(ReviewDecision.approve, ''), isEmpty);
      expect(
        decisionFeedbackError(ReviewDecision.changes, '  '),
        'Enter a reason for requesting changes.',
      );
      expect(
        decisionFeedbackError(ReviewDecision.reject, ''),
        'Enter a reason for rejecting the contribution.',
      );
      for (final decision in ReviewDecision.values) {
        expect(decisionFeedbackError(decision, ' Literal feedback '), isEmpty);
      }
      final checks = [true, false, true, false];
      final result = ReviewDecisionPreview(
        decision: ReviewDecision.approve,
        feedback: ' Literal বাংলা ',
        checks: checks,
      );
      checks[0] = false;
      expect(result.checks.first, isTrue);
      expect(result.feedback, 'Literal বাংলা');
      expect(() => result.checks.clear(), throwsUnsupportedError);
      expect(result.purpose, illustrativePurpose);
      expect(catalog.samples.first.status, ReviewStatus.submitted);
    },
  );
}
