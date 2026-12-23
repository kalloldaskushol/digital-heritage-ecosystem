import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../core/heritage_theme.dart';
import '../../data/external_links.dart';
import '../../data/heritage_map.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/heritage_localizations.dart';
import '../shared/app_chrome.dart';

final heritageMapTileProvider = Provider<TileProvider Function()>(
  (ref) =>
      () => NetworkTileProvider(
        headers: {
          if (!kIsWeb)
            'User-Agent':
                'DigitalHeritageEcosystem/0.1 (https://github.com/kalloldaskushol/digital-heritage-ecosystem)',
        },
      ),
);

class HeritageMapScreen extends ConsumerWidget {
  const HeritageMapScreen({this.initialPlace, super.key});

  final String? initialPlace;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final places = ref.watch(heritageMapPlacesProvider);
    return Scaffold(
      appBar: CompactHeader(
        title: l10n.heritageMapTitle,
        onBack: () => backOrGo(context, '/'),
      ),
      bottomNavigationBar: const HeritageBottomNavigation(activePath: ''),
      body: SafeArea(
        top: false,
        child: WithMediaFooter(
          child: ContentWidth(
            maxWidth: 1040,
            child: Padding(
              padding: EdgeInsets.all(screenGutter(context)),
              child: places.when(
                loading: () => const LinearProgressIndicator(),
                error: (error, stack) => SurfaceCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.heritageMapPlacesError),
                      TextButton(
                        onPressed: () =>
                            ref.invalidate(heritageMapPlacesProvider),
                        child: const HeritageText('Retry'),
                      ),
                    ],
                  ),
                ),
                data: (items) => items.isEmpty
                    ? SurfaceCard(
                        padding: const EdgeInsets.all(16),
                        child: Text(l10n.heritageMapEmpty),
                      )
                    : _MappedPlaces(
                        key: ValueKey(initialPlace),
                        places: items,
                        initialPlace: initialPlace,
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MappedPlaces extends ConsumerStatefulWidget {
  const _MappedPlaces({
    required this.places,
    required this.initialPlace,
    super.key,
  });

  final List<HeritageMapPlace> places;
  final String? initialPlace;

  @override
  ConsumerState<_MappedPlaces> createState() => _MappedPlacesState();
}

class _MappedPlacesState extends ConsumerState<_MappedPlaces> {
  final _controller = MapController();
  final _mapKey = GlobalKey();
  late String? _selectedId = widget.initialPlace;
  late final HeritageMapPlace? _initial = _selected;
  late TileProvider _tiles = ref.read(heritageMapTileProvider)();
  bool _ready = false;
  bool _tileError = false;
  int _tileAttempt = 0;

  HeritageMapPlace? get _selected =>
      widget.places.where((place) => place.id == _selectedId).firstOrNull ??
      widget.places.where((place) => place.recordId == _selectedId).firstOrNull;

  Iterable<HeritageMapPlace> get _plotted =>
      widget.places.where((place) => place.point != null);

  List<HeritageMapPlace> _linkedTo(HeritageMapPlace? place) =>
      _plotted.where((pin) => pin.recordId == place?.recordId).toList();

  CameraFit _fit(Iterable<LatLng> points, {double maxZoom = 18}) =>
      CameraFit.bounds(
        bounds: LatLngBounds.fromPoints(points.toList(growable: false)),
        padding: const EdgeInsets.fromLTRB(54, 54, 68, 100),
        maxZoom: maxZoom,
      );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _select(HeritageMapPlace place) {
    setState(() => _selectedId = place.id);
    if (!_ready || place.point == null) return;
    final linked = _linkedTo(place);
    if (linked.length > 1) {
      _controller.fitCamera(_fit(linked.map((pin) => pin.point!)));
    } else {
      _controller.move(place.point!, place.approximate ? 13 : 17);
    }
  }

  void _showAll() {
    setState(() => _selectedId = null);
    if (_ready && _plotted.isNotEmpty) {
      _controller.fitCamera(
        _fit(_plotted.map((pin) => pin.point!), maxZoom: 15),
      );
    }
  }

  void _zoom(double delta) {
    if (!_ready) return;
    final camera = _controller.camera;
    _controller.move(camera.center, (camera.zoom + delta).clamp(5.0, 18.0));
  }

  void _retryTiles() {
    setState(() {
      _tileError = false;
      _tileAttempt++;
      _tiles = ref.read(heritageMapTileProvider)();
    });
  }

  Future<void> _openLink(Uri url) async {
    final failed = AppLocalizations.of(context).heritageMapLinkError;
    try {
      if (await ref.read(linkLauncherProvider)(url)) return;
    } catch (_) {
      // Use the same feedback if the platform has no handler for the URL.
    }
    if (mounted) showAppMessage(context, failed);
  }

  String _title(HeritageMapPlace place) =>
      preferredLocalizedText(context, place.title, place.titleBangla);

  String _area(HeritageMapPlace place, AppLocalizations l10n) {
    final area = preferredLocalizedText(context, place.area, place.areaBangla);
    if (place.point == null) return '$area · ${l10n.heritageMapNoPoint}';
    return place.approximate ? '$area · ${l10n.heritageMapApproximate}' : area;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final selected = _selected;
    final initial = _initial ?? _plotted.firstOrNull;
    final linked = _linkedTo(selected);
    final initialLinked = _linkedTo(_initial);
    final palette = context.heritage;
    final attribution = '© OpenStreetMap ${l10n.heritageMapContributors}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Text(l10n.heritageMapIntro),
        ClipRRect(
          key: _mapKey,
          borderRadius: BorderRadius.circular(20),
          child: SizedBox(
            height: MediaQuery.sizeOf(context).width < smBreakpoint ? 320 : 460,
            child: Stack(
              fit: StackFit.expand,
              children: [
                FlutterMap(
                  mapController: _controller,
                  options: MapOptions(
                    initialCenter: initial?.point ?? const LatLng(24.9, 91.88),
                    initialZoom: initial?.approximate == true ? 13 : 15,
                    initialCameraFit: initialLinked.length > 1
                        ? _fit(initialLinked.map((pin) => pin.point!))
                        : _initial == null && _plotted.length > 1
                        ? _fit(_plotted.map((pin) => pin.point!), maxZoom: 15)
                        : null,
                    minZoom: 5,
                    maxZoom: 18,
                    backgroundColor: palette.heritageSoft,
                    interactionOptions: const InteractionOptions(
                      flags:
                          InteractiveFlag.all &
                          ~InteractiveFlag.rotate &
                          ~InteractiveFlag.scrollWheelZoom,
                    ),
                    onMapReady: () => _ready = true,
                  ),
                  children: [
                    TileLayer(
                      key: ValueKey(_tileAttempt),
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      tileProvider: _tiles,
                      userAgentPackageName: 'com.digitalheritage.app',
                      panBuffer: 0,
                      errorTileCallback: (tile, error, stack) {
                        if (_tileError) return;
                        final attempt = _tileAttempt;
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (mounted &&
                              !_tileError &&
                              attempt == _tileAttempt) {
                            setState(() => _tileError = true);
                          }
                        });
                      },
                    ),
                    if (linked.length > 1)
                      PolylineLayer(
                        polylines: [
                          Polyline(
                            points: linked.map((pin) => pin.point!).toList(),
                            color: palette.terracotta,
                            strokeWidth: 3,
                            pattern: const StrokePattern.dotted(),
                          ),
                        ],
                      ),
                    Builder(
                      builder: (context) => MarkerLayer(
                        markers: _markers(MapCamera.of(context), l10n),
                      ),
                    ),
                  ],
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Material(
                    color: Colors.white,
                    elevation: 2,
                    borderRadius: BorderRadius.circular(12),
                    child: Column(
                      children: [
                        IconButton(
                          tooltip: l10n.heritageMapZoomIn,
                          onPressed: () => _zoom(1),
                          icon: const Icon(Icons.add),
                        ),
                        IconButton(
                          tooltip: l10n.heritageMapZoomOut,
                          onPressed: () => _zoom(-1),
                          icon: const Icon(Icons.remove),
                        ),
                        if (_plotted.length > 1)
                          IconButton(
                            tooltip: l10n.heritageMapFitAll,
                            onPressed: _showAll,
                            icon: const Icon(Icons.fit_screen_outlined),
                          ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Material(
                    color: Colors.white.withValues(alpha: .94),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => _openLink(
                          Uri.https('www.openstreetmap.org', '/copyright'),
                        ),
                        child: Text(attribution, textAlign: TextAlign.end),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_tileError)
          SurfaceCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.heritageMapTilesError),
                TextButton(
                  onPressed: _retryTiles,
                  child: const HeritageText('Retry'),
                ),
              ],
            ),
          ),
        if (selected != null)
          SurfaceCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                Text(
                  _title(selected),
                  style: context.serif.copyWith(fontSize: 20),
                ),
                HeritageText(_area(selected, l10n)),
                for (final pin in linked.where((pin) => pin.id != selected.id))
                  TextButton.icon(
                    onPressed: () => _select(pin),
                    icon: const Icon(Icons.location_on_outlined),
                    label: Text(_title(pin)),
                  ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton(
                      onPressed: () => context.push(selected.recordRoute),
                      child: Text(l10n.heritageMapOpenRecord),
                    ),
                    if (selected.directions case final directions?)
                      OutlinedButton.icon(
                        onPressed: () => _openLink(directions),
                        icon: const Icon(Icons.directions_outlined),
                        label: const HeritageText('Get Directions'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        SurfaceCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.heritageMapList,
                style: context.serif.copyWith(fontSize: 20),
              ),
              for (final place in widget.places)
                Material(
                  color: Colors.transparent,
                  child: ListTile(
                    key: ValueKey('map-place-${place.id}'),
                    contentPadding: EdgeInsets.zero,
                    selected: place.id == selected?.id,
                    leading: const Icon(Icons.location_on_outlined),
                    title: Text(_title(place)),
                    subtitle: HeritageText(_area(place, l10n)),
                    onTap: () {
                      _select(place);
                      if (_mapKey.currentContext case final mapContext?) {
                        Scrollable.ensureVisible(mapContext);
                      }
                    },
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  List<Marker> _markers(MapCamera camera, AppLocalizations l10n) {
    final groups = <List<HeritageMapPlace>>[];
    for (final place in _plotted) {
      final position = camera.projectAtZoom(place.point!);
      final nearby = groups.where((group) {
        return (camera.projectAtZoom(group.first.point!) - position).distance <
            48;
      }).firstOrNull;
      if (nearby == null) {
        groups.add([place]);
      } else {
        nearby.add(place);
      }
    }
    return [
      for (final group in groups)
        if (group.length == 1)
          _marker(group.single, group.single.id == _selected?.id)
        else if (camera.zoom >= 18)
          _marker(
            group.where((pin) => pin.id == _selected?.id).firstOrNull ??
                group.first,
            group.any((pin) => pin.id == _selected?.id),
          )
        else
          _cluster(group, l10n),
    ];
  }

  Marker _cluster(List<HeritageMapPlace> places, AppLocalizations l10n) {
    final bounds = LatLngBounds.fromPoints(
      places.map((place) => place.point!).toList(),
    );
    return Marker(
      point: bounds.center,
      width: 48,
      height: 48,
      child: IconButton.filled(
        tooltip: l10n.heritageMapCluster(places.length),
        onPressed: () =>
            _controller.fitCamera(_fit(places.map((place) => place.point!))),
        icon: ExcludeSemantics(
          child: Text(
            MaterialLocalizations.of(context).formatDecimal(places.length),
            style: TextStyle(color: Theme.of(context).colorScheme.onPrimary),
          ),
        ),
      ),
    );
  }

  Marker _marker(HeritageMapPlace place, bool selected) => Marker(
    point: place.point!,
    width: 48,
    height: 48,
    child: Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        IconButton.filled(
          key: ValueKey('map-pin-${place.id}'),
          tooltip: _title(place),
          style: IconButton.styleFrom(
            backgroundColor: selected
                ? context.heritage.terracotta
                : place.approximate
                ? context.heritage.muted
                : context.heritage.heritage,
            foregroundColor: Colors.white,
          ),
          onPressed: () => _select(place),
          icon: Icon(
            place.approximate
                ? Icons.location_searching
                : Icons.location_on_outlined,
          ),
        ),
        if (place.recordId == _selected?.recordId &&
            _linkedTo(place).length > 1)
          Positioned(
            right: 50,
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 116),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(color: Colors.black12, blurRadius: 6),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 4,
                      ),
                      child: Text(
                        _title(place),
                        key: ValueKey('map-name-${place.id}'),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textScaler: MediaQuery.textScalerOf(
                          context,
                        ).clamp(maxScaleFactor: 1.3),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
