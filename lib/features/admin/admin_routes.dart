import '../../data/contribution_repository.dart' show validContributionId;

const adminWorkspacePath = '/admin';
const heritageRecordsWorkspacePath = '/admin/heritage-records';

String legacyQueueDestination(Uri uri) =>
    uri.replace(path: adminWorkspacePath).toString();

String recordWorkspacePath(
  String id, {
  bool editing = false,
  int? version,
  bool demo = false,
}) => Uri(
  path: heritageRecordsWorkspacePath,
  queryParameters: {
    if (demo) 'source': 'demo',
    'record': id,
    if (editing) 'edit': '1',
    if (!editing && version != null) 'version': '$version',
  },
).toString();

String legacyRecordDestination(Uri uri, String id, {bool editing = false}) {
  final query = Map<String, String>.from(uri.queryParameters)..['record'] = id;
  if (!validContributionId(id)) {
    query['source'] = 'demo';
  } else {
    // A live UUID must never be turned into a sample by a legacy source flag.
    query.remove('source');
  }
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
  return uri
      .replace(
        path: heritageRecordsWorkspacePath,
        queryParameters: query.isEmpty ? null : query,
        query: query.isEmpty ? '' : null,
      )
      .toString();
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
