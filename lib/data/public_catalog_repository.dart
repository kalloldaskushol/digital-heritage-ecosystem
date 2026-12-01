import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'contribution_repository.dart';
import 'pilot_location_repository.dart';

class PublicCatalogRecord {
  const PublicCatalogRecord({
    required this.id,
    required this.category,
    required this.title,
    required this.titleBangla,
    required this.description,
    required this.history,
    required this.publishedAt,
    required this.location,
    required this.fields,
    this.examplePhoto,
    this.exampleAreaEn,
    this.exampleAreaBn,
  });
  final String id,
      category,
      title,
      titleBangla,
      description,
      history,
      publishedAt;
  final Map<String, String> location, fields;
  final String? examplePhoto, exampleAreaEn, exampleAreaBn;
  bool get isExample => examplePhoto != null;
  String get route =>
      '/${switch (category) {
        'FOOD' => 'food',
        'CULTURE' => 'culture',
        _ => 'places',
      }}/$id';
  factory PublicCatalogRecord.fromJson(Object? raw) {
    if (raw is! Map ||
        !validContributionId(raw['id']) ||
        !['PLACE', 'FOOD', 'CULTURE'].contains(raw['category']) ||
        raw['publication'] != 'PUBLISHED' ||
        ![
          'ADMIN_APPROVED_NOT_OFFICIALLY_VERIFIED',
          'PILOT_EXAMPLE_NOT_VERIFIED',
        ].contains(raw['verification']) ||
        raw['location'] is! Map ||
        DateTime.tryParse(raw['publishedAt']?.toString() ?? '') == null) {
      throw const FormatException('Invalid public record');
    }
    String text(String key, [int limit = 20000]) {
      final value = raw[key];
      if (value is! String || value.runes.length > limit) {
        throw const FormatException('Invalid public text');
      }
      return value;
    }

    final loc = raw['location'] as Map;
    final example = raw['verification'] == 'PILOT_EXAMPLE_NOT_VERIFIED';
    if (!validContributionId(loc['upazilaId'])) {
      throw const FormatException('Invalid public location');
    }
    final location = <String, String>{};
    for (final key in [
      'upazilaId',
      'upazilaEn',
      'upazilaBn',
      'districtEn',
      'districtBn',
      'divisionEn',
      'divisionBn',
    ]) {
      if (loc[key] is! String) {
        throw const FormatException('Invalid public location');
      }
      location[key] = loc[key] as String;
    }
    return PublicCatalogRecord(
      id: raw['id'] as String,
      category: raw['category'] as String,
      title: text('title', 300),
      titleBangla: text('titleBangla', 300),
      description: text('description'),
      history: text('history'),
      publishedAt: raw['publishedAt'] as String,
      location: Map.unmodifiable(location),
      examplePhoto: example ? text('examplePhoto', 64) : null,
      exampleAreaEn: example ? text('exampleAreaEn', 120) : null,
      exampleAreaBn: example ? text('exampleAreaBn', 120) : null,
      fields: Map.unmodifiable({
        for (final key in ['visitingHours', 'conditions', 'etiquette'])
          key: text(key),
      }),
    );
  }
}

class PublicCatalogPage {
  const PublicCatalogPage(this.items, this.total);
  final List<PublicCatalogRecord> items;
  final int total;
}

class PublicCatalogRepository {
  PublicCatalogRepository(this.rpc);
  final LocationRpc rpc;
  Future<PublicCatalogPage> page({
    String? category,
    String search = '',
    String? upazilaId,
    PublicCatalogRecord? before,
  }) async {
    final raw = await rpc('list_public_catalog', {
      'p_category': category,
      'p_search': search.trim(),
      'p_upazila_id': upazilaId,
      'p_limit': 20,
      'p_before_time': before?.publishedAt,
      'p_before_id': before?.id,
      'p_include_examples': true,
    }).timeout(const Duration(seconds: 25));
    if (raw is! Map ||
        raw['items'] is! List ||
        raw['total'] is! int ||
        raw['total'] < 0 ||
        (raw['items'] as List).length > 20) {
      throw const FormatException('Invalid public page');
    }
    return PublicCatalogPage(
      List.unmodifiable(
        (raw['items'] as List).map(PublicCatalogRecord.fromJson),
      ),
      raw['total'] as int,
    );
  }

  Future<PublicCatalogRecord> read(String id) async {
    if (!validContributionId(id)) {
      throw const FormatException('Record is not published');
    }
    final item = PublicCatalogRecord.fromJson(
      await rpc('read_public_catalog_record', {
        'p_id': id,
        'p_include_examples': true,
      }).timeout(const Duration(seconds: 25)),
    );
    if (item.id != id) throw const FormatException('Wrong public record');
    return item;
  }
}

final publicCatalogRepositoryProvider = Provider<PublicCatalogRepository?>(
  (ref) => null,
);

class PublicCatalogEpoch extends Notifier<int> {
  @override
  int build() => 0;
  void refresh() => state++;
}

final publicCatalogEpochProvider = NotifierProvider<PublicCatalogEpoch, int>(
  PublicCatalogEpoch.new,
);
