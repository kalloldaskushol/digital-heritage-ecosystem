import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../l10n/heritage_localizations.dart';
import 'admin_records.dart';
import 'models.dart';
import 'providers.dart';

/// Presentation-only projection of existing photographs; never an upload store.
class MediaUsage {
  const MediaUsage({
    required this.label,
    required this.href,
    required this.context,
  });
  final String label, href, context;
  factory MediaUsage.fromJson(Map<String, dynamic> json) {
    final href = json['href'] as String;
    if (!href.startsWith('/') ||
        href.startsWith('//') ||
        href.contains('://')) {
      throw const FormatException('Media usage must have a local destination');
    }
    return MediaUsage(
      label: json['label'] as String,
      href: href,
      context: json['context'] as String,
    );
  }
}

class AdminMediaRecord {
  AdminMediaRecord({
    required this.key,
    required this.subject,
    required this.pillar,
    required this.evidenceOnly,
    required this.image,
    required this.format,
    required List<MediaUsage> usages,
    this.recordHref,
  }) : usages = List.unmodifiable(usages);
  final String key, subject, format;
  final RecordPillar pillar;
  final bool evidenceOnly;
  final HeritageImage image;
  final List<MediaUsage> usages;
  final String? recordHref;
  String get detailHref => '/admin/media-library/$key';

  factory AdminMediaRecord.fromJson(
    Map<String, dynamic> json,
    Map<String, HeritageImage> images,
  ) {
    final key = json['key'] as String, imageId = json['imageId'] as String;
    if (key != imageId || !images.containsKey(imageId)) {
      throw const FormatException(
        'Media must reference the existing image register',
      );
    }
    final format = json['format'] as String;
    if (!['JPEG', 'PNG'].contains(format)) {
      throw const FormatException('Unknown photograph format');
    }
    final usages = (json['usages'] as List)
        .map((value) => MediaUsage.fromJson(value as Map<String, dynamic>))
        .toList();
    if (usages.isEmpty ||
        usages.map((usage) => usage.href).toSet().length != usages.length) {
      throw const FormatException(
        'Media destinations must be nonempty and unique',
      );
    }
    final href = json['recordHref'] as String?;
    if (href != null &&
        !RegExp(r'^/(places|food|culture)/[a-z0-9-]+$').hasMatch(href)) {
      throw const FormatException('Invalid media dossier link');
    }
    return AdminMediaRecord(
      key: key,
      subject: json['subject'] as String,
      pillar: RecordPillar.decode(json['pillar'] as String),
      evidenceOnly: json['evidenceOnly'] as bool,
      image: images[imageId]!,
      format: format,
      usages: usages,
      recordHref: href,
    );
  }
}

class AdminMediaCatalog {
  AdminMediaCatalog(List<AdminMediaRecord> records)
    : records = List.unmodifiable(records) {
    if (records.map((r) => r.key).toSet().length != records.length) {
      throw const FormatException('Duplicate media key');
    }
  }
  final List<AdminMediaRecord> records;
  AdminMediaRecord? find(String key) =>
      records.where((r) => r.key == key).firstOrNull;
  List<AdminMediaRecord> filter(String search, RecordPillar? pillar) =>
      List.unmodifiable(
        records.where(
          (r) =>
              (pillar == null || pillar == r.pillar) &&
              bilingualMatches([r.subject, r.image.alt], search),
        ),
      );
  factory AdminMediaCatalog.fromJson(
    Map<String, dynamic> json,
    Map<String, HeritageImage> images,
  ) {
    final catalog = AdminMediaCatalog(
      (json['records'] as List)
          .map(
            (value) => AdminMediaRecord.fromJson(
              value as Map<String, dynamic>,
              images,
            ),
          )
          .toList(),
    );
    if (catalog.records.length != images.length ||
        !catalog.records.every((r) => images.containsKey(r.key))) {
      throw const FormatException(
        'Media library must cover the complete image register',
      );
    }
    return catalog;
  }
}

abstract interface class AdminMediaRepository {
  Future<AdminMediaCatalog> load(Map<String, HeritageImage> images);
}

class FixtureAdminMediaRepository implements AdminMediaRepository {
  @override
  Future<AdminMediaCatalog> load(Map<String, HeritageImage> images) async =>
      AdminMediaCatalog.fromJson(
        jsonDecode(
              await rootBundle.loadString(
                'assets/data/admin_media_library.json',
              ),
            )
            as Map<String, dynamic>,
        images,
      );
}

final adminMediaRepositoryProvider = Provider<AdminMediaRepository>(
  (ref) => FixtureAdminMediaRepository(),
);
final adminMediaProvider = FutureProvider<AdminMediaCatalog>((ref) async {
  final heritage = await ref.watch(catalogProvider.future);
  return ref.watch(adminMediaRepositoryProvider).load(heritage.images);
}, retry: (retryCount, error) => null);
