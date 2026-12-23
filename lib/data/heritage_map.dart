import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import 'models.dart';
import 'providers.dart';
import 'public_catalog_repository.dart';

typedef _Site = ({LatLng point, bool approximate});

// Catalog IDs from the two pilot seeds. Map sources are recorded beside each
// site. Approximate sites mark a public area and do not offer directions.
const _publicSites = <String, _Site>{
  // https://www.offroadbangladesh.com/places/jainta-rajbari
  '73100000-0000-4000-8000-000000000001': (
    point: LatLng(25.1348, 92.1223),
    approximate: false,
  ),
  // Coordinates from the bundled Prithimpasha dossier.
  '73100000-0000-4000-8000-000000000002': (
    point: LatLng(24.440881, 91.995096),
    approximate: false,
  ),
  // Coordinates from the bundled Shah Jalal dossier.
  '73100000-0000-4000-8000-000000000003': (
    point: LatLng(24.902592, 91.866589),
    approximate: false,
  ),
  // The Irabati dossier locates it beyond Sarighat. The point is the village.
  // https://online-bn.thedailystar.net/news/bangladesh/news-662796
  // https://mapcarta.com/N14111540249
  '73100000-0000-4000-8000-000000000005': _irabatiSite,
  // The series beside Jainteswari Rajbari. https://study-research.net/cultural-heritage/megalithic-tombs-of-sylhet/
  '73100000-0000-4000-8000-000000000008': (
    point: LatLng(25.134972, 92.122583),
    approximate: false,
  ),
  // Approximate temple location, from a photograph taken inside its enclosure.
  // https://commons.wikimedia.org/wiki/File:Stage_Inside_Jaintiaswari_Bari.jpg
  '73100000-0000-4000-8000-000000000009': (
    point: LatLng(25.135333, 92.122667),
    approximate: true,
  ),
  // https://offroadbangladesh.com/places/tomb-of-hazrat-shah-paran-ra
  '73100000-0000-4000-8000-000000000010': (
    point: LatLng(24.9067, 91.9346),
    approximate: false,
  ),
  // General community area mapped by the tourism guide.
  // https://visitsylhet.bd/en/stays/jaflong-khasi-punji-community-homestays
  '73100000-0000-4000-8000-000000000011': (
    point: LatLng(25.172, 92.022),
    approximate: true,
  ),
};

const _irabatiSite = (point: LatLng(25.08962, 92.11739), approximate: true);
const _publicClockBridge = '73100000-0000-4000-8000-000000000004';
const _previewClockBridge = 'ali-amjad-clock-keane-bridge';

// General Upazila references for published records without a precise site.
const _pilotAreaPoints = {
  '73000000-0000-4000-8000-000000000004': LatLng(
    25.1356,
    92.1234,
  ), // mapcarta.com/27637170
  '73000000-0000-4000-8000-000000000005': LatLng(
    25.0935,
    91.9829,
  ), // mapcarta.com/27637208
  '73000000-0000-4000-8000-000000000006': LatLng(
    24.9,
    91.88,
  ), // geonames.org/7647202
  '73000000-0000-4000-8000-000000000007': LatLng(
    24.3099,
    91.7309,
  ), // mapcarta.com/Srimangal
  '73000000-0000-4000-8000-000000000008': LatLng(
    24.5333,
    92.05,
  ), // timeanddate.com/worldclock/@1185200
};

LatLng? parseMapCoordinates(String? value) {
  final parts = value?.split(',');
  if (parts == null || parts.length != 2) return null;
  final lat = double.tryParse(parts.first.trim());
  final lng = double.tryParse(parts.last.trim());
  if (lat == null ||
      lng == null ||
      !lat.isFinite ||
      !lng.isFinite ||
      lat.abs() > 85.05112878 ||
      lng.abs() > 180) {
    return null;
  }
  return LatLng(lat, lng);
}

class HeritageMapPlace {
  const HeritageMapPlace({
    required this.id,
    required this.recordId,
    required this.title,
    required this.titleBangla,
    required this.area,
    required this.areaBangla,
    required this.point,
    this.approximate = false,
  });

  final String id, recordId, title, titleBangla, area, areaBangla;
  final LatLng? point;
  final bool approximate;

  String get recordRoute => '/places/$recordId';

  Uri? get directions {
    final destination = point;
    if (destination == null || approximate) return null;
    return Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'destination': '${destination.latitude},${destination.longitude}',
    });
  }
}

String heritageMapRoute(String id) =>
    Uri(path: '/map', queryParameters: {'place': id}).toString();

final heritageMapPlacesProvider =
    FutureProvider.autoDispose<List<HeritageMapPlace>>((ref) async {
      final repository = ref.watch(publicCatalogRepositoryProvider);
      if (repository == null) {
        final catalog = await ref.watch(catalogProvider.future);
        return [
          for (final record
              in catalog.dossiers.values.whereType<MonumentDetailRecord>())
            if (record.id == _previewClockBridge)
              ..._clockAndBridge(record.id, record.location, '')
            else
              HeritageMapPlace(
                id: record.id,
                recordId: record.id,
                title: record.title,
                titleBangla: record.titleBangla,
                area: record.location,
                areaBangla: '',
                point: record.id == 'irabati-panthashala'
                    ? _irabatiSite.point
                    : parseMapCoordinates(record.coordinateValue),
                approximate: record.id == 'irabati-panthashala',
              ),
        ];
      }

      ref.watch(publicCatalogEpochProvider);
      final places = <HeritageMapPlace>[];
      final seen = <String>{};
      PublicCatalogRecord? before;
      int total;
      do {
        final page = await repository.page(category: 'PLACE', before: before);
        if (page.items.isEmpty) break;
        total = page.total;
        for (final record in page.items) {
          if (record.category == 'PLACE' && seen.add(record.id)) {
            places.addAll(_mapPublicRecord(record));
          }
        }
        final last = page.items.last;
        if (last.id == before?.id) {
          throw const FormatException('Repeated map catalog page');
        }
        before = last;
      } while (seen.length < total);
      return places;
    });

Iterable<HeritageMapPlace> _mapPublicRecord(PublicCatalogRecord record) {
  final location = record.location;
  final area = '${location['upazilaEn']}, ${location['districtEn']}';
  final areaBangla = '${location['upazilaBn']}, ${location['districtBn']}';
  if (record.id == _publicClockBridge) {
    return _clockAndBridge(record.id, area, areaBangla);
  }
  final site = _publicSites[record.id];
  return [
    HeritageMapPlace(
      id: record.id,
      recordId: record.id,
      title: record.title,
      titleBangla: record.titleBangla,
      area: area,
      areaBangla: areaBangla,
      point: site?.point ?? _pilotAreaPoints[location['upazilaId']],
      approximate: site?.approximate ?? true,
    ),
  ];
}

List<HeritageMapPlace> _clockAndBridge(
  String id,
  String area,
  String areaBangla,
) => [
  HeritageMapPlace(
    id: '$id-clock',
    recordId: id,
    title: "Ali Amjad's Clock",
    titleBangla: 'আলী আমজাদের ঘড়ি',
    area: area,
    areaBangla: areaBangla,
    // https://www.offroadbangladesh.com/places/ali-amjads-clock-tower
    point: const LatLng(24.8884, 91.8678),
  ),
  HeritageMapPlace(
    id: '$id-bridge',
    recordId: id,
    title: 'Keane Bridge',
    titleBangla: 'কীন ব্রিজ',
    area: area,
    areaBangla: areaBangla,
    // https://iabse-bd.org/2020/pdf/17.pdf#page=3
    point: const LatLng(24.887970, 91.867934),
  ),
];
