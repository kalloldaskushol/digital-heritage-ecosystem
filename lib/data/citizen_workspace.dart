import '../l10n/heritage_localizations.dart';
import 'models.dart';

enum SavedKind { places, food, culture }

/// Display projection only: saving does not upgrade verification or media rights.
class SavedHeritageRecord {
  const SavedHeritageRecord({
    required this.id,
    required this.kind,
    required this.title,
    required this.category,
    required this.location,
    required this.description,
    required this.imageId,
    this.titleBangla,
    this.contain = false,
  });
  final String id, title, category, location, description, imageId;
  final String? titleBangla;
  final SavedKind kind;
  final bool contain;
}

List<SavedHeritageRecord> savedRecords(
  HeritageCatalog catalog,
  Set<String> ids,
) {
  final records = <SavedHeritageRecord>[
    for (final r in catalog.places)
      SavedHeritageRecord(
        id: r.id,
        kind: SavedKind.places,
        title: r.title,
        category: r.category,
        location: r.location,
        description: r.description,
        imageId: r.imageId,
      ),
    for (final r in catalog.food)
      SavedHeritageRecord(
        id: r.id,
        kind: SavedKind.food,
        title: r.title,
        category: r.category,
        location: r.location,
        description: r.description,
        imageId: r.imageId,
        contain: r.imageFit == BoxFitMode.contain,
      ),
    for (final r in catalog.culture)
      SavedHeritageRecord(
        id: r.id,
        kind: SavedKind.culture,
        title: r.title,
        titleBangla: r.titleBangla,
        category: r.category,
        location: r.location,
        description: r.description,
        imageId: r.imageId,
      ),
  ];
  final byId = {for (final record in records) record.id: record};
  return List.unmodifiable([for (final id in ids) ?byId[id]]);
}

List<SavedHeritageRecord> filterSavedRecords(
  List<SavedHeritageRecord> records,
  SavedKind? kind,
  String query,
) => records
    .where(
      (r) =>
          (kind == null || r.kind == kind) &&
          bilingualMatches([
            r.title,
            r.titleBangla ?? '',
            r.category,
            r.location,
            r.description,
          ], query),
    )
    .toList(growable: false);

bool validPreviewEmail(String email) =>
    RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email.trim());

/// Demonstration validation. No credentials are stored, logged or submitted.
Map<String, String> validateAccountPreview({
  required bool register,
  required String name,
  required String email,
  required String password,
  required String confirmation,
}) {
  return {
    if (register && name.trim().isEmpty) 'name': 'Please enter your full name.',
    if (email.trim().isEmpty)
      'email': 'Please enter an email address.'
    else if (!validPreviewEmail(email))
      'email': 'Please enter a valid email address.',
    if (password.isEmpty) 'password': 'Please enter a password.',
    if (register && confirmation.isEmpty)
      'confirmation': 'Please confirm your password.'
    else if (register && password != confirmation)
      'confirmation': 'Passwords do not match.',
  };
}

const pilotRequestUpazilas = <String, List<String>>{
  'Sylhet': ['Sylhet Sadar', 'Jaintiapur'],
  'Moulvibazar': ['Kulaura'],
};
const adminAcknowledgement =
    'I understand that only Super Admin can approve access and assign my scope and permissions.';
Map<String, String> validateAdminPreview({
  required String name,
  required String email,
  required String district,
  required String upazila,
  required bool acknowledged,
}) => {
  if (name.trim().isEmpty) 'name': 'Please enter your full name.',
  if (email.trim().isEmpty)
    'email': 'Please enter an email address.'
  else if (!validPreviewEmail(email))
    'email': 'Please enter a valid email address.',
  if (!(pilotRequestUpazilas[district]?.contains(upazila) ?? false))
    'upazila': 'Please select a pilot upazila.',
  if (!acknowledged)
    'acknowledgement':
        'Please acknowledge the Super Admin approval and permissions requirement.',
};
