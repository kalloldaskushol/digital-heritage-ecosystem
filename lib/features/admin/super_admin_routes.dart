import '../../data/contribution_repository.dart';

String superPersonPath(String id) => Uri(
  path: '/super-admin/people',
  queryParameters: {'person': id},
).toString();
String retiredSuperPeoplePath(Uri uri, [String? id]) {
  final params = Map<String, String>.of(uri.queryParameters);
  if (validContributionId(id)) params['person'] = id!;
  return Uri(
    path: '/super-admin/people',
    queryParameters: params.isEmpty ? null : params,
    fragment: uri.hasFragment ? uri.fragment : null,
  ).toString();
}
