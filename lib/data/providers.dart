import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';
import 'bookmark_store.dart';

import 'draft_store.dart';
import 'heritage_repository.dart';
import 'models.dart';
import 'public_catalog_repository.dart';
import 'contribution_repository.dart' show validContributionId;

final heritageRepositoryProvider = Provider<HeritageRepository>(
  (ref) => FixtureHeritageRepository(),
);

final catalogProvider = FutureProvider<HeritageCatalog>(
  (ref) => ref.watch(heritageRepositoryProvider).loadCatalog(),
);

final Provider<ContributionDraftStore> draftStoreProvider =
    Provider<ContributionDraftStore>(
      (ref) => NotifyingContributionDraftStore(
        PreferencesContributionDraftStore(),
        () {
          if (ref.mounted) ref.invalidate(savedDraftProvider);
        },
      ),
    );

final FutureProvider<DraftReadResult> savedDraftProvider =
    FutureProvider<DraftReadResult>((ref) async {
      try {
        return await ref.watch(draftStoreProvider).load();
      } on Object {
        return const DraftReadResult(storageAvailable: false);
      }
    });

final bookmarkStoreProvider = Provider<BookmarkStore>(
  (ref) => PreferencesBookmarkStore(),
);

class BookmarksController extends Notifier<Set<String>> {
  late BookmarkStore _store;
  late Future<void> ready;
  final _pending = <String, bool>{};
  Future<void> _writes = Future.value();
  bool _restored = false;
  bool storageAvailable = true;
  Future<void> flush() => _writes;
  @override
  Set<String> build() {
    _store = ref.watch(bookmarkStoreProvider);
    ready = _restore(ref.read(catalogProvider.future));
    return const <String>{};
  }

  Future<void> _restore(Future<HeritageCatalog> catalogFuture) async {
    late BookmarkReadResult loaded;
    late HeritageCatalog catalog;
    try {
      loaded = await _store.load();
      catalog = await catalogFuture;
    } on Object {
      storageAvailable = false;
      _restored = true;
      return;
    }
    if (!ref.mounted) return;
    final ids = ref.read(publicCatalogRepositoryProvider) != null
        ? Set<String>.from(loaded.ids)
        : loaded.ids.intersection(catalog.savableIds);
    for (final change in _pending.entries) {
      if (change.value) {
        ids.add(change.key);
      } else {
        ids.remove(change.key);
      }
    }
    state = Set.unmodifiable(ids);
    storageAvailable = loaded.storageAvailable;
    _restored = true;
    if (_pending.isNotEmpty) await _persist(state);
    _pending.clear();
  }

  Future<bool> toggle(String id) async {
    var valid =
        ref.read(catalogProvider).asData?.value.savableIds.contains(id) ??
        false;
    final public = ref.read(publicCatalogRepositoryProvider);
    if (public != null && state.contains(id)) {
      valid = true;
    }
    if (!valid && public != null && validContributionId(id)) {
      try {
        await public.read(id);
        valid = true;
      } on Object {
        return false;
      }
    }
    if (!valid) return false;
    _pending[id] = !state.contains(id);
    state = state.contains(id)
        ? Set.unmodifiable(Set<String>.from(state)..remove(id))
        : Set.unmodifiable(Set<String>.from(state)..add(id));
    if (!_restored) {
      await ready;
      return storageAvailable;
    }
    _pending.clear();
    return _persist(state);
  }

  Future<bool> _persist(Set<String> snapshot) {
    final result = Completer<bool>();
    _writes = _writes.then((_) async {
      try {
        storageAvailable = await _store.save(snapshot);
      } on Object {
        storageAvailable = false;
      }
      if (ref.mounted) state = Set.unmodifiable(state);
      result.complete(storageAvailable);
    });
    return result.future;
  }
}

final bookmarksProvider = NotifierProvider<BookmarksController, Set<String>>(
  BookmarksController.new,
);
