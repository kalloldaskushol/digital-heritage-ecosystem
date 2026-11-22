import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Only the public client key belongs in a mobile build. Permissions come from SQL.
class BackendConfiguration {
  const BackendConfiguration(this.url, this.key);
  final String url, key;
  static const environment = BackendConfiguration(
    String.fromEnvironment('SUPABASE_URL'),
    String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY'),
  );
  bool get configured => url.isNotEmpty || key.isNotEmpty;
  void validate() {
    final uri = Uri.tryParse(url);
    if (!configured ||
        uri == null ||
        uri.scheme != 'https' ||
        uri.host.isEmpty ||
        !key.startsWith('sb_publishable_')) {
      throw const FormatException(
        'Use an HTTPS Supabase URL and a publishable client key.',
      );
    }
  }
}

class AccountIdentity {
  const AccountIdentity({
    required this.id,
    required this.role,
    required this.email,
  });
  final String id, role, email;
  factory AccountIdentity.fromSession(
    Object? value,
    String userId,
    String email,
  ) {
    if (value is! Map ||
        value['id'] != userId ||
        value['accountStatus'] != 'ACTIVE' ||
        !const ['USER', 'ADMIN', 'SUPER_ADMIN'].contains(value['role'])) {
      throw const FormatException('Account access could not be confirmed.');
    }
    return AccountIdentity(
      id: userId,
      role: value['role'] as String,
      email: email,
    );
  }
}

abstract interface class AccountRepository {
  Stream<void> get changes;
  Future<AccountIdentity?> readIdentity();
  Future<void> signIn(String email, String password);
  Future<void> register(String name, String email, String password);
  Future<void> signOut();
}

class SupabaseAccountRepository implements AccountRepository {
  SupabaseAccountRepository(this.client);
  final SupabaseClient client;
  @override
  Stream<void> get changes => client.auth.onAuthStateChange
      .where((state) => state.event != AuthChangeEvent.initialSession)
      .map((_) {});
  @override
  Future<AccountIdentity?> readIdentity() async {
    final user = client.auth.currentUser;
    if (user == null) return null;
    final result = await client.schema('api').rpc('read_session');
    if (client.auth.currentUser?.id != user.id) {
      throw const FormatException('Account changed. Please try again.');
    }
    return AccountIdentity.fromSession(result, user.id, user.email ?? '');
  }

  @override
  Future<void> signIn(String email, String password) async {
    await client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
    await readIdentity();
  }

  @override
  Future<void> register(String name, String email, String password) async {
    await client.auth.signUp(
      email: email.trim(),
      password: password,
      data: {'display_name': name.trim()},
    );
  }

  @override
  Future<void> signOut() => client.auth.signOut(scope: SignOutScope.local);
}

final accountRepositoryProvider = Provider<AccountRepository?>((ref) => null);
final accountIdentityProvider = FutureProvider<AccountIdentity?>((ref) async {
  final repository = ref.watch(accountRepositoryProvider);
  if (repository == null) return null;
  final subscription = repository.changes.listen(
    (_) => ref.invalidateSelf(),
    onError: (Object error) => ref.invalidateSelf(),
  );
  ref.onDispose(subscription.cancel);
  return repository.readIdentity();
});
