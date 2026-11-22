import 'package:flutter_test/flutter_test.dart';
import 'package:digital_heritage_app/data/account_repository.dart';

void main() {
  test('only HTTPS and publishable client keys are accepted', () {
    expect(
      () => const BackendConfiguration(
        'https://example.supabase.co',
        'sb_publishable_test',
      ).validate(),
      returnsNormally,
    );
    for (final config in [
      const BackendConfiguration(
        'http://example.supabase.co',
        'sb_publishable_test',
      ),
      const BackendConfiguration(
        'https://example.supabase.co',
        'sb_secret_test',
      ),
      const BackendConfiguration('https://example.supabase.co', ''),
    ]) {
      expect(config.validate, throwsFormatException);
    }
  });
  test(
    'identity accepts only current active account and known server role',
    () {
      const value = {'id': 'a', 'accountStatus': 'ACTIVE', 'role': 'ADMIN'};
      expect(
        AccountIdentity.fromSession(value, 'a', 'a@example.com').role,
        'ADMIN',
      );
      for (final invalid in [
        null,
        {},
        {...value, 'id': 'b'},
        {...value, 'accountStatus': 'SUSPENDED'},
        {...value, 'role': 'OWNER'},
      ]) {
        expect(
          () => AccountIdentity.fromSession(invalid, 'a', ''),
          throwsFormatException,
        );
      }
    },
  );
}
