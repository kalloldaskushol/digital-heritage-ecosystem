import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

import 'app.dart';
import 'data/account_repository.dart';
import 'data/contribution_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();
  const configuration = BackendConfiguration.environment;
  AccountRepository? repository;
  if (configuration.configured) {
    configuration.validate();
    await Supabase.initialize(
      url: configuration.url,
      publishableKey: configuration.key,
    );
    repository = SupabaseAccountRepository(Supabase.instance.client);
  }
  runApp(
    ProviderScope(
      overrides: [
        accountRepositoryProvider.overrideWithValue(repository),
        contributionGatewayProvider.overrideWithValue(
          configuration.configured
              ? SupabaseContributionGateway(Supabase.instance.client)
              : null,
        ),
      ],
      child: const DigitalHeritageApp(),
    ),
  );
}
