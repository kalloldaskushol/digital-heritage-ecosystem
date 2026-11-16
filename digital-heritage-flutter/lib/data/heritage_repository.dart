import 'dart:convert';

import 'package:flutter/services.dart';

import 'models.dart';

abstract interface class HeritageRepository {
  Future<HeritageCatalog> loadCatalog();
}

class FixtureHeritageRepository implements HeritageRepository {
  HeritageCatalog? _cache;

  @override
  Future<HeritageCatalog> loadCatalog() async {
    if (_cache case final catalog?) return catalog;

    final responses = await Future.wait(<Future<String>>[
      rootBundle.loadString('assets/data/heritage_content.json'),
      rootBundle.loadString('assets/data/heritage_images.json'),
    ]);
    final content = jsonDecode(responses[0]) as Map<String, dynamic>;
    final imageJson = jsonDecode(responses[1]) as Map<String, dynamic>;
    final images = imageJson.map(
      (id, value) => MapEntry(
        id,
        HeritageImage.fromJson(id, value as Map<String, dynamic>),
      ),
    );
    final contribution = content['contribution'] as Map<String, dynamic>;

    return _cache = HeritageCatalog(
      dataStatus: content['dataStatus'] as String,
      images: Map<String, HeritageImage>.unmodifiable(images),
      locations: (content['locations'] as List<dynamic>)
          .map((item) => LocationScope.fromJson(item as Map<String, dynamic>))
          .toList(growable: false),
      pillars: (content['pillars'] as List<dynamic>)
          .map((item) => HeritagePillar.fromJson(item as Map<String, dynamic>))
          .toList(growable: false),
      nearby: (content['nearby'] as List<dynamic>)
          .map((item) => NearbyRecord.fromJson(item as Map<String, dynamic>))
          .toList(growable: false),
      highlights: (content['highlights'] as List<dynamic>)
          .map((item) => HighlightRecord.fromJson(item as Map<String, dynamic>))
          .toList(growable: false),
      places: (content['places'] as List<dynamic>)
          .map(
            (item) => PlaceVaultRecord.fromJson(item as Map<String, dynamic>),
          )
          .toList(growable: false),
      dossiers: Map.unmodifiable(
        (content['dossiers'] as Map<String, dynamic>).map((id, raw) {
          final json = raw as Map<String, dynamic>;
          final HeritageDossier dossier = switch (json['kind']) {
            'places' => MonumentDetailRecord.fromJson(json),
            'food' => FoodVaultRecord.fromJson(json),
            'culture' => CultureDetailRecord.fromJson(json),
            _ => throw FormatException('Unsupported dossier kind for $id'),
          };
          if (dossier.id != id) {
            throw FormatException('Dossier ID/key mismatch: $id');
          }
          return MapEntry(id, dossier);
        }),
      ),
      food: List.unmodifiable(
        (content['food'] as List).map(
          (item) => FoodVaultRecord.fromJson(item as Map<String, dynamic>),
        ),
      ),
      culture: List.unmodifiable(
        (content['culture'] as List).map(
          (item) => CultureVaultRecord.fromJson(item as Map<String, dynamic>),
        ),
      ),
      contribution: ContributionFixtures(
        pillars: (contribution['pillars'] as List<dynamic>)
            .map(
              (item) =>
                  ContributionPillar.fromJson(item as Map<String, dynamic>),
            )
            .toList(growable: false),
        locations: (contribution['locations'] as List<dynamic>)
            .map(
              (item) =>
                  ContributionLocation.fromJson(item as Map<String, dynamic>),
            )
            .toList(growable: false),
        defaultDraft: ContributionDraft.fromJson(
          contribution['defaultDraft'] as Map<String, dynamic>,
        ),
      ),
    );
  }
}
