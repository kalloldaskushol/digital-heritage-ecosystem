import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/heritage_theme.dart';
import '../../data/public_catalog_repository.dart';
import '../../data/pilot_location_repository.dart';
import '../../data/providers.dart';
import '../../l10n/heritage_localizations.dart';
import '../explore/explore_vault_cards.dart';
import '../shared/app_chrome.dart';
import '../shared/reference_icon.dart';
import '../workspace/home_area_picker.dart';
import '../workspace/saved_heritage_quote_card.dart';
import '../workspace/workspace_widgets.dart';

class CatalogExperience extends ConsumerWidget {
  const CatalogExperience({
    required this.preview,
    this.category,
    this.recordId,
    this.saved = false,
    super.key,
  });
  final Widget preview;
  final String? category, recordId;
  final bool saved;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(publicCatalogRepositoryProvider) == null) return preview;
    if (recordId != null) {
      return PublicRecordScreen(
        key: ValueKey('$category:$recordId'),
        id: recordId!,
        category: category!,
      );
    }
    if (saved) return const PublicSavedScreen();
    return PublicCatalogScreen(key: ValueKey(category), category: category);
  }
}

String _path(String? category) => switch (category) {
  'PLACE' => '/places',
  'FOOD' => '/food',
  'CULTURE' => '/culture',
  _ => '/',
};
String _heading(String? category) => switch (category) {
  'PLACE' => 'Places Vault',
  'FOOD' => 'Food Vault',
  'CULTURE' => 'Culture Vault',
  _ => 'Living Tapestry of Sylhet',
};
String _vaultIcon(String category) => switch (category) {
  'PLACE' => 'building',
  'FOOD' => 'bowl',
  _ => 'community',
};
String _title(BuildContext context, PublicCatalogRecord record) =>
    preferredLocalizedText(context, record.title, record.titleBangla);
String _area(BuildContext context, PublicCatalogRecord record) {
  final suffix = Localizations.localeOf(context).languageCode == 'bn'
      ? 'Bn'
      : 'En';
  final region = suffix == 'Bn' ? record.exampleAreaBn : record.exampleAreaEn;
  if (region != null && region.isNotEmpty) return region;
  return '${record.location['upazila$suffix']}, ${record.location['district$suffix']}';
}

String _recordText(
  BuildContext context,
  PublicCatalogRecord record,
  String text,
) => record.isExample ? localize(context, text) : text;

String _recordStatus(PublicCatalogRecord record) => record.isExample
    ? 'Pilot example · Not officially verified'
    : 'Admin approved · Not officially verified';

final _publicCatalogAreaProvider =
    NotifierProvider<_PublicCatalogArea, PilotLocation?>(
      _PublicCatalogArea.new,
    );

class _PublicCatalogArea extends Notifier<PilotLocation?> {
  @override
  PilotLocation? build() => null;

  void select(PilotLocation? area) => state = area;
}

class PublicCatalogScreen extends ConsumerStatefulWidget {
  const PublicCatalogScreen({this.category, super.key});
  final String? category;
  @override
  ConsumerState<PublicCatalogScreen> createState() =>
      _PublicCatalogScreenState();
}

class _PublicCatalogScreenState extends ConsumerState<PublicCatalogScreen> {
  final _search = TextEditingController(), _focus = FocusNode();
  final _cursors = <PublicCatalogRecord?>[null];
  Timer? _debounce;
  late Future<PublicCatalogPage> _page;
  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _page = ref
        .read(publicCatalogRepositoryProvider)!
        .page(
          category: widget.category,
          search: _search.text,
          upazilaId: ref.read(_publicCatalogAreaProvider)?.id,
          before: _cursors.last,
        );
    // Refresh can fail before the next frame subscribes its FutureBuilder.
    // Keep the error available to the UI without an unhandled-zone exception.
    _page.ignore();
  }

  void _refresh() {
    setState(() {
      _cursors
        ..clear()
        ..add(null);
      _load();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _scope() async {
    String? selected = ref.read(_publicCatalogAreaProvider)?.id;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheet) => SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            24 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const HeritageText(
                'Choose pilot area',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              HomeAreaPicker(
                value: selected,
                onChanged: (value) {
                  setSheet(() => selected = value);
                },
              ),
              WorkspaceButton(
                'Apply area',
                primary: true,
                onPressed: selected == null
                    ? null
                    : () {
                        final area = ref
                            .read(enabledPilotLocationsProvider)
                            .asData
                            ?.value
                            .where((location) => location.id == selected)
                            .firstOrNull;
                        if (area == null) return;
                        ref
                            .read(_publicCatalogAreaProvider.notifier)
                            .select(area);
                        Navigator.pop(context);
                      },
              ),
              TextButton(
                onPressed: () {
                  ref.read(_publicCatalogAreaProvider.notifier).select(null);
                  Navigator.pop(context);
                },
                child: const HeritageText('All Areas'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const HeritageText('Close'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(publicCatalogEpochProvider, (_, _) => _refresh());
    ref.listen(_publicCatalogAreaProvider, (_, _) => _refresh());
    final area = ref.watch(_publicCatalogAreaProvider);
    final areaName = area == null
        ? null
        : Localizations.localeOf(context).languageCode == 'bn'
        ? area.nameBn
        : area.nameEn;
    final scopeLabel = areaName ?? 'All published pilot record';
    return Scaffold(
      appBar: ArchiveHeader(
        pageLabel: widget.category == null
            ? 'Explore'
            : _heading(widget.category),
        activePath: _path(widget.category),
        scopeLabel: scopeLabel,
        onLocation: _scope,
        onSearch: () => _focus.requestFocus(),
      ),
      bottomNavigationBar: HeritageBottomNavigation(
        activePath: _path(widget.category),
      ),
      body: SafeArea(
        top: false,
        child: WithMediaFooter(
          child: ContentWidth(
            child: Padding(
              padding: EdgeInsets.all(screenGutter(context)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: context.heritage.heritage,
                      borderRadius: BorderRadius.circular(26),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const HeritageText(
                          'SYLHET HERITAGE HUB',
                          style: TextStyle(
                            color: Color(0xFFFFAD89),
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 8),
                        HeritageText(
                          _heading(widget.category),
                          style: context.serif.copyWith(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const HeritageText(
                          'Explore pilot examples and community contributions from Sylhet.',
                          style: TextStyle(color: Colors.white, height: 1.6),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          key: const Key('public-catalog-search'),
                          controller: _search,
                          focusNode: _focus,
                          maxLength: 200,
                          decoration: InputDecoration(
                            counterText: '',
                            hintText: localize(
                              context,
                              'Search published heritage in English or Bangla',
                            ),
                            prefixIcon: const Center(
                              widthFactor: 1,
                              heightFactor: 1,
                              child: ReferenceIcon('search'),
                            ),
                          ),
                          onChanged: (_) {
                            _debounce?.cancel();
                            _debounce = Timer(
                              const Duration(milliseconds: 350),
                              _refresh,
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (widget.category == null) ...[
                    ExploreVaultCards(onOpen: (path) => context.push(path)),
                    const SizedBox(height: 12),
                  ],
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.spaceBetween,
                    children: [
                      TextButton.icon(
                        onPressed: _scope,
                        icon: const ReferenceIcon('location'),
                        label: HeritageText(areaName ?? 'All Areas'),
                      ),
                      IconButton(
                        onPressed: _refresh,
                        tooltip: localize(context, 'Refresh catalog'),
                        icon: const Icon(Icons.refresh, size: 20),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  FutureBuilder<PublicCatalogPage>(
                    future: _page,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState != ConnectionState.done) {
                        return const WorkspaceCard(
                          children: [
                            LinearProgressIndicator(),
                            WorkspaceCopy('Loading published heritage…'),
                          ],
                        );
                      }
                      if (snapshot.hasError) {
                        return WorkspaceCard(
                          children: [
                            const WorkspaceCopy(
                              'The public catalog could not be loaded. No sample records are shown.',
                            ),
                            WorkspaceButton('Retry', onPressed: _refresh),
                          ],
                        );
                      }
                      final page = snapshot.data!;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            '${NumberFormat.decimalPattern(Localizations.localeOf(context).languageCode).format(page.total)} ${localize(context, 'published records')}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 12),
                          if (page.items.isEmpty)
                            const WorkspaceCard(
                              children: [
                                WorkspaceCopy(
                                  'No published heritage matches this search or area.',
                                ),
                              ],
                            ),
                          LayoutBuilder(
                            builder: (context, c) {
                              final columns = c.maxWidth >= 900
                                  ? 3
                                  : c.maxWidth >= 640
                                  ? 2
                                  : 1;
                              final width =
                                  (c.maxWidth - 16 * (columns - 1)) / columns;
                              return Wrap(
                                spacing: 16,
                                runSpacing: 16,
                                children: [
                                  for (final item in page.items)
                                    SizedBox(
                                      width: width,
                                      child: PublicRecordCard(item: item),
                                    ),
                                ],
                              );
                            },
                          ),
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              if (_cursors.length > 1)
                                OutlinedButton(
                                  onPressed: () => setState(() {
                                    _cursors.removeLast();
                                    _load();
                                  }),
                                  child: const HeritageText('Previous'),
                                ),
                              if (page.items.length == 20)
                                OutlinedButton(
                                  onPressed: () => setState(() {
                                    _cursors.add(page.items.last);
                                    _load();
                                  }),
                                  child: const HeritageText('Next'),
                                ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  WorkspaceButton(
                    'Contribute Heritage',
                    primary: true,
                    onPressed: () => context.push('/add'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class PublicRecordCard extends ConsumerWidget {
  const PublicRecordCard({required this.item, super.key});
  final PublicCatalogRecord item;
  @override
  Widget build(BuildContext context, WidgetRef ref) => SurfaceCard(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _RecordPhotograph(item: item),
        const SizedBox(height: 12),
        Text(
          _title(context, item),
          style: context.serif.copyWith(
            fontSize: 21,
            fontWeight: FontWeight.bold,
            fontFamilyFallback: const ['NotoSerifBengali'],
          ),
        ),
        const SizedBox(height: 8),
        Text(_area(context, item)),
        const SizedBox(height: 8),
        Text(
          _recordText(context, item, item.description),
          maxLines: 4,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(height: 1.6),
        ),
        const SizedBox(height: 12),
        HeritageText(_recordStatus(item), style: const TextStyle(fontSize: 11)),
        const SizedBox(height: 12),
        WorkspaceButton(
          'Explore Record',
          onPressed: () => context.push(item.route),
        ),
        TextButton.icon(
          onPressed: () async {
            final ok = await ref
                .read(bookmarksProvider.notifier)
                .toggle(item.id);
            if (!ok && context.mounted) {
              showAppMessage(context, 'Saved heritage could not be updated.');
            }
          },
          icon: ReferenceIcon(
            ref.watch(bookmarksProvider).contains(item.id)
                ? 'bookmark-filled'
                : 'bookmark',
          ),
          label: HeritageText(
            ref.watch(bookmarksProvider).contains(item.id) ? 'Saved' : 'Save',
          ),
        ),
      ],
    ),
  );
}

class _RecordPhotograph extends ConsumerWidget {
  const _RecordPhotograph({required this.item});

  final PublicCatalogRecord item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photo = item.isExample
        ? ref.watch(catalogProvider).asData?.value.images[item.examplePhoto]
        : null;
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: photo != null
          ? AspectRatio(
              aspectRatio: 16 / 9,
              child: ColoredBox(
                color: const Color(0xFFECE6D6),
                child: HeritageAssetImage(
                  image: photo,
                  fit:
                      const {
                        'jaintapurRajbari',
                        'gopalMishtyGhor',
                        'jainteshwariBari',
                        'sevenColourTea',
                      }.contains(photo.id)
                      ? BoxFit.contain
                      : BoxFit.cover,
                ),
              ),
            )
          : Container(
              constraints: const BoxConstraints(minHeight: 150),
              padding: const EdgeInsets.all(12),
              color: const Color(0xFFECE6D6),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ReferenceIcon(_vaultIcon(item.category), size: 38),
                    const SizedBox(height: 8),
                    const HeritageText('No public photograph'),
                  ],
                ),
              ),
            ),
    );
  }
}

class PublicRecordScreen extends ConsumerStatefulWidget {
  const PublicRecordScreen({
    required this.id,
    required this.category,
    super.key,
  });
  final String id, category;
  @override
  ConsumerState<PublicRecordScreen> createState() => _PublicRecordScreenState();
}

class _PublicRecordScreenState extends ConsumerState<PublicRecordScreen> {
  late Future<PublicCatalogRecord> _record;
  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _record = ref.read(publicCatalogRepositoryProvider)!.read(widget.id);
    _record.ignore();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: CompactHeader(
      title: 'Heritage Record',
      onBack: () => backOrGo(context, _path(widget.category)),
    ),
    bottomNavigationBar: HeritageBottomNavigation(
      activePath: _path(widget.category),
    ),
    body: SafeArea(
      child: WithMediaFooter(
        child: ContentWidth(
          maxWidth: 900,
          child: Padding(
            padding: EdgeInsets.all(screenGutter(context)),
            child: FutureBuilder<PublicCatalogRecord>(
              future: _record,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const WorkspaceCard(
                    children: [
                      LinearProgressIndicator(),
                      WorkspaceCopy('Loading published heritage…'),
                    ],
                  );
                }
                if (snapshot.hasError ||
                    snapshot.data?.category != widget.category) {
                  return WorkspaceCard(
                    children: [
                      const WorkspaceCopy(
                        'This record is not published or is unavailable.',
                      ),
                      WorkspaceButton(
                        'Retry',
                        onPressed: () => setState(_load),
                      ),
                    ],
                  );
                }
                final item = snapshot.data!;
                return Column(
                  spacing: 16,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (item.isExample) _RecordPhotograph(item: item),
                    WorkspaceCard(
                      children: [
                        HeritageText(_recordStatus(item)),
                        Text(
                          _title(context, item),
                          style: context.serif.copyWith(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            fontFamilyFallback: const ['NotoSerifBengali'],
                          ),
                        ),
                        Text(_area(context, item)),
                        Text(item.id),
                        const SizedBox(height: 12),
                        WorkspaceCopy(
                          item.isExample
                              ? 'This record is an example from the Sylhet pilot.'
                              : 'Only approved public fields are shown. Private evidence, personal details and reviewer notes are not public.',
                        ),
                      ],
                    ),
                    WorkspaceCard(
                      title: 'Description',
                      children: [
                        Text(
                          _recordText(context, item, item.description),
                          style: const TextStyle(height: 1.8),
                        ),
                      ],
                    ),
                    if (item.history.isNotEmpty)
                      WorkspaceCard(
                        title: 'Historical context',
                        children: [
                          Text(
                            _recordText(context, item, item.history),
                            style: const TextStyle(height: 1.8),
                          ),
                        ],
                      ),
                    for (final field in [
                      ('visitingHours', 'Visiting information'),
                      ('conditions', 'Site Conditions'),
                      ('etiquette', 'Visitor Etiquette'),
                    ])
                      if (item.fields[field.$1]!.isNotEmpty)
                        WorkspaceCard(
                          title: field.$2,
                          children: [Text(item.fields[field.$1]!)],
                        ),
                    WorkspaceButton(
                      'Report Update',
                      onPressed: () => context.push('/add?mode=report'),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    ),
  );
}

class PublicSavedScreen extends ConsumerWidget {
  const PublicSavedScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ids =
        ref
            .watch(bookmarksProvider)
            .where((id) => RegExp(r'^[0-9a-f-]{36}$').hasMatch(id))
            .toList()
          ..sort();
    return Scaffold(
      appBar: CompactHeader(
        title: 'Saved Heritage',
        onBack: () => backOrGo(context, '/'),
      ),
      bottomNavigationBar: HeritageBottomNavigation(activePath: '/registry'),
      body: SafeArea(
        child: WithMediaFooter(
          centerContent: ids.isEmpty,
          child: ContentWidth(
            child: Padding(
              padding: EdgeInsets.all(screenGutter(context)),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 16,
                children: [
                  if (ids.isEmpty)
                    FutureBuilder<void>(
                      future: ref.read(bookmarksProvider.notifier).ready,
                      builder: (context, snapshot) =>
                          snapshot.connectionState == ConnectionState.done
                          ? const SavedHeritageQuoteCard()
                          : const WorkspaceCard(
                              children: [
                                WorkspaceCopy('Loading your collection…'),
                              ],
                            ),
                    ),
                  for (final id in ids)
                    _SavedPublishedRecord(key: ValueKey(id), id: id),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SavedPublishedRecord extends ConsumerStatefulWidget {
  const _SavedPublishedRecord({required this.id, super.key});
  final String id;
  @override
  ConsumerState<_SavedPublishedRecord> createState() =>
      _SavedPublishedRecordState();
}

class _SavedPublishedRecordState extends ConsumerState<_SavedPublishedRecord> {
  late final _record = ref
      .read(publicCatalogRepositoryProvider)!
      .read(widget.id);
  @override
  Widget build(BuildContext context) => FutureBuilder<PublicCatalogRecord>(
    future: _record,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return const WorkspaceCard(
          children: [WorkspaceCopy('A saved record is currently unavailable.')],
        );
      }
      if (!snapshot.hasData) return const LinearProgressIndicator();
      return PublicRecordCard(item: snapshot.data!);
    },
  );
}
