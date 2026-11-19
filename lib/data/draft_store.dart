import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

abstract interface class ContributionDraftStore {
  Future<DraftReadResult> load();
  Future<bool> save(ContributionDraft draft, {bool replaceInvalid = false});
  Future<bool> clear();
}

class DraftReadResult {
  const DraftReadResult({
    this.draft,
    this.invalid = false,
    this.storageAvailable = true,
  });
  final ContributionDraft? draft;
  final bool invalid;
  final bool storageAvailable;
}

/// Read-only workspace projections refresh after a successful explicit/local save.
class NotifyingContributionDraftStore implements ContributionDraftStore {
  NotifyingContributionDraftStore(this.inner, this.onChange);
  final ContributionDraftStore inner;
  final void Function() onChange;
  @override
  Future<DraftReadResult> load() => inner.load();
  @override
  Future<bool> save(
    ContributionDraft draft, {
    bool replaceInvalid = false,
  }) async {
    final saved = await inner.save(draft, replaceInvalid: replaceInvalid);
    if (saved) onChange();
    return saved;
  }

  @override
  Future<bool> clear() async {
    final cleared = await inner.clear();
    if (cleared) onChange();
    return cleared;
  }
}

class PreferencesContributionDraftStore implements ContributionDraftStore {
  static const storageKey = 'digital-heritage-contribution-draft-v1';
  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();

  @override
  Future<DraftReadResult> load() async {
    try {
      final value = await _preferences.getString(storageKey);
      if (value == null) return const DraftReadResult();
      try {
        return DraftReadResult(draft: ContributionDraft.decode(value));
      } on Object {
        return const DraftReadResult(invalid: true);
      }
    } on Object {
      return const DraftReadResult(storageAvailable: false);
    }
  }

  @override
  Future<bool> save(
    ContributionDraft draft, {
    bool replaceInvalid = false,
  }) async {
    final current = await load();
    if (!current.storageAvailable || (current.invalid && !replaceInvalid)) {
      return false;
    }
    try {
      await _preferences.setString(storageKey, draft.encode());
      return true;
    } on Object {
      return false;
    }
  }

  @override
  Future<bool> clear() async {
    try {
      await _preferences.remove(storageKey);
      return true;
    } on Object {
      return false;
    }
  }
}
