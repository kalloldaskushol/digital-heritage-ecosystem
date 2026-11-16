import '../l10n/heritage_localizations.dart';
import 'models.dart';

List<FoodVaultRecord> filterFood(
  Iterable<FoodVaultRecord> records, {
  String query = '',
  String area = 'All',
}) => records
    .where(
      (r) =>
          (area == 'All' || r.area == area) &&
          bilingualMatches([
            r.title,
            r.category,
            r.location,
            r.description,
          ], query),
    )
    .toList(growable: false);

List<CultureVaultRecord> filterCulture(
  Iterable<CultureVaultRecord> records, {
  String query = '',
  String area = 'All Areas',
  String classification = 'All Culture',
}) => records
    .where(
      (r) =>
          (area == 'All Areas' || r.area == area) &&
          (classification == 'All Culture' ||
              r.classification == classification) &&
          bilingualMatches([
            r.title,
            r.titleBangla,
            r.category,
            r.location,
            r.description,
          ], query),
    )
    .toList(growable: false);
