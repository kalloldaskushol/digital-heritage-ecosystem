import '../../data/contribution_repository.dart' show validContributionId;

const adminWorkspacePath = '/admin';
const heritageRecordsWorkspacePath = '/admin/heritage-records';

// Retired illustration-only entry points. They never select a live record or
// run a review command; canonical workspace guards still enforce sign-in.
const retiredAdminDemoRoutes = [
  '/admin/verification',
  '/admin/verification/:recordId',
  '/admin/status',
  '/admin/status/:recordId/publication',
  '/admin/tags',
  '/admin/tags/:tagId',
  '/admin/activity-audit',
  '/admin/activity-audit/:exampleKey',
];

String _destination(Uri uri, String path, Map<String, String> query) => Uri(
  path: path,
  queryParameters: query.isEmpty ? null : query,
  fragment: uri.hasFragment ? uri.fragment : null,
).toString();

String retiredAdminDestination(Uri uri) {
  final query = Map<String, String>.from(uri.queryParameters)
    ..remove('preview')
    ..remove('source')
    ..remove('record')
    ..remove('version')
    ..remove('edit');
  return _destination(uri, adminWorkspacePath, query);
}

String? canonicalRecordsDestination(Uri uri) {
  final query = Map<String, String>.from(uri.queryParameters)
    ..remove('preview')
    ..remove('source');
  if (query.containsKey('record') && !validContributionId(query['record'])) {
    query
      ..remove('record')
      ..remove('version')
      ..remove('edit');
  }
  final target = _destination(uri, heritageRecordsWorkspacePath, query);
  return target == uri.toString() ? null : target;
}

String legacyQueueDestination(Uri uri) => retiredAdminDestination(uri);

String? canonicalReviewDestination(Uri uri) {
  final query = Map<String, String>.from(uri.queryParameters)
    ..remove('preview')
    ..remove('source');
  final target = _destination(uri, uri.path, query);
  return target == uri.toString() ? null : target;
}

String recordWorkspacePath(String id, {bool editing = false, int? version}) =>
    Uri(
      path: heritageRecordsWorkspacePath,
      queryParameters: {
        'record': id,
        if (editing) 'edit': '1',
        if (!editing && version != null) 'version': '$version',
      },
    ).toString();

String legacyRecordDestination(Uri uri, String id, {bool editing = false}) {
  final query = Map<String, String>.from(uri.queryParameters)
    ..remove('source')
    ..remove('preview');
  if (!validContributionId(id)) {
    query
      ..remove('record')
      ..remove('version')
      ..remove('edit');
    return _destination(uri, heritageRecordsWorkspacePath, query);
  }
  query['record'] = id;
  if (editing) {
    query['edit'] = '1';
    // Editing always starts from the latest revision, just as before.
    query.remove('version');
  }
  return uri
      .replace(path: heritageRecordsWorkspacePath, queryParameters: query)
      .toString();
}

String recordsDirectoryPath(Uri uri) {
  final query = Map<String, String>.from(uri.queryParameters)
    ..remove('record')
    ..remove('version')
    ..remove('edit');
  return _destination(uri, heritageRecordsWorkspacePath, query);
}

class RecordSelection {
  RecordSelection.fromUri(Uri uri)
    : id = uri.queryParameters['record'],
      editing = uri.queryParameters['edit'] == '1',
      rawVersion = uri.queryParameters['version'];
  final String? id, rawVersion;
  final bool editing;
  int? get version => editing ? null : int.tryParse(rawVersion ?? '');
  bool get invalidVersion =>
      !editing &&
      rawVersion != null &&
      (!RegExp(r'^[1-9][0-9]{0,8}$').hasMatch(rawVersion!) || version == null);
}
