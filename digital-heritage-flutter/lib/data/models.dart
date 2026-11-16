import 'dart:convert';

enum RightsStatus { cleared, prototypeOnly }

class HeritageImage {
  const HeritageImage({
    required this.id,
    required this.assetPath,
    required this.alt,
    required this.creator,
    required this.sourceUrl,
    required this.licenseName,
    required this.licenseUrl,
    required this.rightsStatus,
    required this.modifications,
  });

  final String id;
  final String assetPath;
  final String alt;
  final String creator;
  final String? sourceUrl;
  final String licenseName;
  final String? licenseUrl;
  final RightsStatus rightsStatus;
  final String modifications;

  factory HeritageImage.fromJson(String id, Map<String, dynamic> json) {
    return HeritageImage(
      id: id,
      assetPath: json['assetPath'] as String,
      alt: json['alt'] as String,
      creator: json['creator'] as String,
      sourceUrl: json['sourceUrl'] as String?,
      licenseName: json['licenseName'] as String,
      licenseUrl: json['licenseUrl'] as String?,
      rightsStatus: json['rightsStatus'] == 'cleared'
          ? RightsStatus.cleared
          : RightsStatus.prototypeOnly,
      modifications: json['modifications'] as String,
    );
  }
}

class LocationScope {
  const LocationScope({
    required this.id,
    required this.division,
    required this.area,
  });
  final String id;
  final String division;
  final String area;

  factory LocationScope.fromJson(Map<String, dynamic> json) => LocationScope(
    id: json['id'] as String,
    division: json['division'] as String,
    area: json['area'] as String,
  );
}

class HeritagePillar {
  const HeritagePillar({
    required this.id,
    required this.label,
    required this.count,
    required this.countLabel,
    required this.icon,
    required this.tone,
  });
  final String id;
  final String label;
  final int count;
  final String countLabel;
  final String icon;
  final String tone;

  factory HeritagePillar.fromJson(Map<String, dynamic> json) => HeritagePillar(
    id: json['id'] as String,
    label: json['label'] as String,
    count: json['count'] as int,
    countLabel: json['countLabel'] as String,
    icon: json['icon'] as String,
    tone: json['tone'] as String,
  );
}

class NearbyRecord {
  const NearbyRecord({
    required this.id,
    required this.distance,
    required this.type,
    required this.title,
    required this.location,
    required this.tone,
  });
  final String id;
  final String distance;
  final String type;
  final String title;
  final String location;
  final String tone;

  factory NearbyRecord.fromJson(Map<String, dynamic> json) => NearbyRecord(
    id: json['id'] as String,
    distance: json['distance'] as String,
    type: json['type'] as String,
    title: json['title'] as String,
    location: json['location'] as String,
    tone: json['tone'] as String,
  );
}

sealed class HighlightMedia {
  const HighlightMedia();
}

class ImageHighlightMedia extends HighlightMedia {
  const ImageHighlightMedia({required this.imageId, required this.fit});
  final String imageId;
  final BoxFitMode fit;
}

class PlaceholderHighlightMedia extends HighlightMedia {
  const PlaceholderHighlightMedia({required this.icon, required this.label});
  final String icon;
  final String label;
}

enum BoxFitMode { cover, contain }

class HighlightRecord {
  const HighlightRecord({
    required this.id,
    required this.category,
    required this.title,
    required this.description,
    required this.media,
    required this.actionLabel,
    required this.tone,
    this.location,
    this.verificationStatus,
    this.googlePlaceId,
  });
  final String id;
  final String category;
  final String title;
  final String description;
  final HighlightMedia media;
  final String actionLabel;
  final String tone;
  final String? location;
  final String? verificationStatus;
  final String? googlePlaceId;

  factory HighlightRecord.fromJson(Map<String, dynamic> json) {
    final mediaJson = json['media'] as Map<String, dynamic>;
    final HighlightMedia media = mediaJson['kind'] == 'image'
        ? ImageHighlightMedia(
            imageId: mediaJson['imageId'] as String,
            fit: mediaJson['fit'] == 'contain'
                ? BoxFitMode.contain
                : BoxFitMode.cover,
          )
        : PlaceholderHighlightMedia(
            icon: mediaJson['icon'] as String,
            label: mediaJson['label'] as String,
          );
    return HighlightRecord(
      id: json['id'] as String,
      category: json['category'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      media: media,
      actionLabel: json['actionLabel'] as String,
      tone: json['tone'] as String,
      location: json['location'] as String?,
      verificationStatus: json['verificationStatus'] as String?,
      googlePlaceId: json['googlePlaceId'] as String?,
    );
  }
}

class PlaceVaultRecord {
  const PlaceVaultRecord({
    required this.id,
    required this.category,
    required this.title,
    required this.location,
    required this.description,
    required this.imageId,
    required this.area,
    required this.badgeTone,
  });
  final String id;
  final String category;
  final String title;
  final String location;
  final String description;
  final String imageId;
  final String area;
  final String badgeTone;

  factory PlaceVaultRecord.fromJson(Map<String, dynamic> json) =>
      PlaceVaultRecord(
        id: json['id'] as String,
        category: json['category'] as String,
        title: json['title'] as String,
        location: json['location'] as String,
        description: json['description'] as String,
        imageId: json['imageId'] as String,
        area: json['area'] as String,
        badgeTone: json['badgeTone'] as String,
      );
}

class HeritageSource {
  const HeritageSource({required this.label, required this.url});
  final String label;
  final String url;

  factory HeritageSource.fromJson(Map<String, dynamic> json) => HeritageSource(
    label: json['label'] as String,
    url: json['url'] as String,
  );
}

class SignificanceEntry {
  const SignificanceEntry({required this.title, required this.description});
  final String title;
  final String description;

  factory SignificanceEntry.fromJson(Map<String, dynamic> json) =>
      SignificanceEntry(
        title: json['title'] as String,
        description: json['description'] as String,
      );
}

class ConnectedHeritageRecord {
  const ConnectedHeritageRecord({
    required this.id,
    required this.title,
    required this.meta,
    required this.imageId,
    this.href,
  });
  final String id;
  final String title;
  final String meta;
  final String imageId;
  final String? href;

  factory ConnectedHeritageRecord.fromJson(Map<String, dynamic> json) =>
      ConnectedHeritageRecord(
        id: json['id'] as String,
        title: json['title'] as String,
        meta: json['meta'] as String,
        imageId: json['imageId'] as String,
        href: json['href'] as String?,
      );
}

sealed class HeritageDossier {
  const HeritageDossier();
  String get id;
  String get title;
}

enum VerificationStatus {
  underReview('Under Review'),
  sourceReviewPending('Source Review Pending');

  const VerificationStatus(this.label);
  final String label;
  static VerificationStatus decode(String value) => switch (value) {
    'UNDER_REVIEW' => underReview,
    'SOURCE_REVIEW_PENDING' => sourceReviewPending,
    _ => throw FormatException('Unsupported verification status: $value'),
  };
}

class FoodVaultRecord extends HeritageDossier {
  const FoodVaultRecord({
    required this.id,
    required this.registryId,
    required this.category,
    required this.title,
    required this.location,
    required this.area,
    required this.description,
    required this.imageId,
    required this.imageFit,
    required this.verificationStatus,
    required this.googlePlaceId,
    required this.source,
    required this.verificationNeeded,
  });
  @override
  final String id;
  final String registryId;
  final String category;
  @override
  final String title;
  final String location;
  final String area;
  final String description;
  final String imageId;
  final BoxFitMode imageFit;
  final VerificationStatus verificationStatus;
  final String googlePlaceId;
  final HeritageSource source;
  final List<String> verificationNeeded;
  factory FoodVaultRecord.fromJson(Map<String, dynamic> json) =>
      FoodVaultRecord(
        id: json['id'] as String,
        registryId: json['registryId'] as String,
        category: json['category'] as String,
        title: json['title'] as String,
        location: json['location'] as String,
        area: json['area'] as String,
        description: json['description'] as String,
        imageId: json['imageId'] as String,
        imageFit: json['imageFit'] == 'contain'
            ? BoxFitMode.contain
            : BoxFitMode.cover,
        verificationStatus: VerificationStatus.decode(
          json['verificationStatus'] as String,
        ),
        googlePlaceId: json['googlePlaceId'] as String,
        source: HeritageSource.fromJson(json['source'] as Map<String, dynamic>),
        verificationNeeded: List.unmodifiable(
          (json['verificationNeeded'] as List).cast<String>(),
        ),
      );
}

class CultureVaultRecord {
  const CultureVaultRecord({
    required this.id,
    required this.registryId,
    required this.category,
    required this.classification,
    required this.title,
    required this.titleBangla,
    required this.location,
    required this.area,
    required this.description,
    required this.imageId,
    required this.verificationStatus,
    required this.actionLabel,
  });
  final String id;
  final String registryId;
  final String category;
  final String classification;
  final String title;
  final String titleBangla;
  final String location;
  final String area;
  final String description;
  final String imageId;
  final VerificationStatus verificationStatus;
  final String actionLabel;
  factory CultureVaultRecord.fromJson(Map<String, dynamic> json) =>
      CultureVaultRecord(
        id: json['id'] as String,
        registryId: json['registryId'] as String,
        category: json['category'] as String,
        classification: json['classification'] as String,
        title: json['title'] as String,
        titleBangla: json['titleBangla'] as String,
        location: json['location'] as String,
        area: json['area'] as String,
        description: json['description'] as String,
        imageId: json['imageId'] as String,
        verificationStatus: VerificationStatus.decode(
          json['verificationStatus'] as String,
        ),
        actionLabel: json['actionLabel'] as String,
      );
}

class CultureDetailRecord extends HeritageDossier {
  const CultureDetailRecord({
    required this.record,
    required this.overview,
    required this.historicalContext,
    required this.practices,
    required this.significance,
    required this.documentationProtocol,
    required this.verificationNeeded,
    required this.related,
    required this.sources,
  });
  final CultureVaultRecord record;
  @override
  String get id => record.id;
  @override
  String get title => record.title;
  final String overview;
  final String historicalContext;
  final List<SignificanceEntry> practices;
  final List<SignificanceEntry> significance;
  final List<String> documentationProtocol;
  final List<String> verificationNeeded;
  final List<CultureVaultRecord> related;
  final List<HeritageSource> sources;
  factory CultureDetailRecord.fromJson(Map<String, dynamic> json) =>
      CultureDetailRecord(
        record: CultureVaultRecord.fromJson(json),
        overview: json['overview'] as String,
        historicalContext: json['historicalContext'] as String,
        practices: List.unmodifiable(
          (json['practices'] as List).map(
            (item) => SignificanceEntry.fromJson(item as Map<String, dynamic>),
          ),
        ),
        significance: List.unmodifiable(
          (json['significance'] as List).map(
            (item) => SignificanceEntry.fromJson(item as Map<String, dynamic>),
          ),
        ),
        documentationProtocol: List.unmodifiable(
          (json['documentationProtocol'] as List).cast<String>(),
        ),
        verificationNeeded: List.unmodifiable(
          (json['verificationNeeded'] as List).cast<String>(),
        ),
        related: List.unmodifiable(
          (json['related'] as List).map(
            (item) => CultureVaultRecord.fromJson(item as Map<String, dynamic>),
          ),
        ),
        sources: List.unmodifiable(
          (json['sources'] as List).map(
            (item) => HeritageSource.fromJson(item as Map<String, dynamic>),
          ),
        ),
      );
}

class MonumentDetailRecord extends HeritageDossier {
  const MonumentDetailRecord({
    required this.id,
    required this.registryId,
    required this.statusLabel,
    required this.title,
    required this.titleBangla,
    required this.chronology,
    required this.location,
    required this.coordinates,
    required this.coordinateValue,
    required this.imageId,
    required this.plateLabel,
    required this.surveyLabel,
    required this.historicalLineage,
    required this.significance,
    required this.visitingHours,
    required this.terrain,
    required this.etiquette,
    required this.connected,
    required this.sources,
  });
  @override
  final String id;
  final String registryId;
  final String statusLabel;
  @override
  final String title;
  final String titleBangla;
  final String chronology;
  final String location;
  final String coordinates;
  final String? coordinateValue;
  final String imageId;
  final String plateLabel;
  final String surveyLabel;
  final List<String> historicalLineage;
  final List<SignificanceEntry> significance;
  final String visitingHours;
  final String terrain;
  final String etiquette;
  final List<ConnectedHeritageRecord> connected;
  final List<HeritageSource> sources;

  factory MonumentDetailRecord.fromJson(
    Map<String, dynamic> json,
  ) => MonumentDetailRecord(
    id: json['id'] as String,
    registryId: json['registryId'] as String,
    statusLabel: json['statusLabel'] as String,
    title: json['title'] as String,
    titleBangla: json['titleBangla'] as String,
    chronology: json['chronology'] as String,
    location: json['location'] as String,
    coordinates: json['coordinates'] as String,
    coordinateValue: json['coordinateValue'] as String?,
    imageId: json['imageId'] as String,
    plateLabel: json['plateLabel'] as String,
    surveyLabel: json['surveyLabel'] as String,
    historicalLineage: (json['historicalLineage'] as List<dynamic>)
        .cast<String>(),
    significance: (json['significance'] as List<dynamic>)
        .map((item) => SignificanceEntry.fromJson(item as Map<String, dynamic>))
        .toList(growable: false),
    visitingHours: json['visitingHours'] as String,
    terrain: json['terrain'] as String,
    etiquette: json['etiquette'] as String,
    connected: (json['connected'] as List<dynamic>)
        .map(
          (item) =>
              ConnectedHeritageRecord.fromJson(item as Map<String, dynamic>),
        )
        .toList(growable: false),
    sources: (json['sources'] as List<dynamic>)
        .map((item) => HeritageSource.fromJson(item as Map<String, dynamic>))
        .toList(growable: false),
  );
}

class ContributionPillar {
  const ContributionPillar({
    required this.id,
    required this.label,
    required this.labelBangla,
    required this.icon,
  });
  final String id;
  final String label;
  final String labelBangla;
  final String icon;

  factory ContributionPillar.fromJson(Map<String, dynamic> json) =>
      ContributionPillar(
        id: json['id'] as String,
        label: json['label'] as String,
        labelBangla: json['labelBangla'] as String,
        icon: json['icon'] as String,
      );
}

class ContributionLocation {
  const ContributionLocation({required this.id, required this.label});
  final String id;
  final String label;

  factory ContributionLocation.fromJson(Map<String, dynamic> json) =>
      ContributionLocation(
        id: json['id'] as String,
        label: json['label'] as String,
      );
}

class ContributionDraft {
  const ContributionDraft({
    required this.pillar,
    required this.title,
    required this.location,
    required this.landmark,
    required this.description,
    required this.hasTraditionBearer,
    required this.traditionBearer,
  });
  final String pillar;
  final String title;
  final String location;
  final String landmark;
  final String description;
  final bool hasTraditionBearer;
  final String traditionBearer;

  ContributionDraft copyWith({
    String? pillar,
    String? title,
    String? location,
    String? landmark,
    String? description,
    bool? hasTraditionBearer,
    String? traditionBearer,
  }) => ContributionDraft(
    pillar: pillar ?? this.pillar,
    title: title ?? this.title,
    location: location ?? this.location,
    landmark: landmark ?? this.landmark,
    description: description ?? this.description,
    hasTraditionBearer: hasTraditionBearer ?? this.hasTraditionBearer,
    traditionBearer: traditionBearer ?? this.traditionBearer,
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'pillar': pillar,
    'title': title,
    'location': location,
    'landmark': landmark,
    'description': description,
    'hasTraditionBearer': hasTraditionBearer,
    'traditionBearer': traditionBearer,
  };

  factory ContributionDraft.fromJson(Map<String, dynamic> json) =>
      ContributionDraft(
        pillar: json['pillar'] as String,
        title: json['title'] as String,
        location: json['location'] as String,
        landmark: json['landmark'] as String,
        description: json['description'] as String,
        hasTraditionBearer: json['hasTraditionBearer'] as bool,
        traditionBearer: json['traditionBearer'] as String,
      );

  String encode() => jsonEncode(toJson());

  static ContributionDraft decode(String value) {
    final draft = ContributionDraft.fromJson(
      jsonDecode(value) as Map<String, dynamic>,
    );
    if (!['places', 'food', 'culture'].contains(draft.pillar) ||
        ![
          'jaintapur',
          'jaintiapur',
          'gowainghat',
          'sreemangal',
          'paharpur',
          'bagerhat',
          'other',
        ].contains(draft.location)) {
      throw const FormatException('Unsupported draft identifiers');
    }
    return draft;
  }
}

class ContributionFixtures {
  const ContributionFixtures({
    required this.pillars,
    required this.locations,
    required this.defaultDraft,
  });
  final List<ContributionPillar> pillars;
  final List<ContributionLocation> locations;
  final ContributionDraft defaultDraft;
}

class HeritageCatalog {
  const HeritageCatalog({
    required this.dataStatus,
    required this.images,
    required this.locations,
    required this.pillars,
    required this.nearby,
    required this.highlights,
    required this.places,
    required this.dossiers,
    required this.food,
    required this.culture,
    required this.contribution,
  });
  final String dataStatus;
  final Map<String, HeritageImage> images;
  final List<LocationScope> locations;
  final List<HeritagePillar> pillars;
  final List<NearbyRecord> nearby;
  final List<HighlightRecord> highlights;
  final List<PlaceVaultRecord> places;
  final Map<String, HeritageDossier> dossiers;
  final List<FoodVaultRecord> food;
  final List<CultureVaultRecord> culture;

  /// Compatibility projection for Part 1 callers, not a separate fixture.
  MonumentDetailRecord get detail =>
      dossiers['prithimpasha-zamindar-bari']! as MonumentDetailRecord;

  String? routeFor(String id) => switch (dossiers[id]) {
    MonumentDetailRecord() => '/places/$id',
    FoodVaultRecord() => '/food/$id',
    CultureDetailRecord() => '/culture/$id',
    null => null,
  };
  Set<String> get savableIds => {
    ...places.map((r) => r.id),
    ...food.map((r) => r.id),
    ...culture.map((r) => r.id),
  };
  final ContributionFixtures contribution;
}
