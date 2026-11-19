import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class BookmarkReadResult {
  const BookmarkReadResult({
    this.ids = const {},
    this.storageAvailable = true,
    this.invalid = false,
  });
  final Set<String> ids;
  final bool storageAvailable;
  final bool invalid;
}

abstract interface class BookmarkStore {
  Future<BookmarkReadResult> load();
  Future<bool> save(Set<String> ids);
}

class PreferencesBookmarkStore implements BookmarkStore {
  static const storageKey = 'digital-heritage-saved-heritage-v1';
  final _preferences = SharedPreferencesAsync();
  @override
  Future<BookmarkReadResult> load() async {
    try {
      final raw = await _preferences.getString(storageKey);
      if (raw == null) return const BookmarkReadResult();
      try {
        final json = jsonDecode(raw);
        if (json is! Map || json['version'] != 1 || json['ids'] is! List) {
          return const BookmarkReadResult(invalid: true);
        }
        return BookmarkReadResult(
          ids: Set.unmodifiable((json['ids'] as List).whereType<String>()),
        );
      } on Object {
        return const BookmarkReadResult(invalid: true);
      }
    } on Object {
      return const BookmarkReadResult(storageAvailable: false);
    }
  }

  @override
  Future<bool> save(Set<String> ids) async {
    try {
      await _preferences.setString(
        storageKey,
        jsonEncode({'version': 1, 'ids': ids.toList(growable: false)}),
      );
      return true;
    } on Object {
      return false;
    }
  }
}
