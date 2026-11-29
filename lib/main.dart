import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

import 'app.dart';
import 'data/account_repository.dart';
import 'data/contribution_repository.dart';
import 'data/pilot_location_repository.dart';
import 'core/app_startup.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();
  runApp(AppStartup(initialize: initializeApplication));
}

Future<Widget> initializeApplication() async {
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
  return ProviderScope(
    overrides: [
      accountRepositoryProvider.overrideWithValue(repository),
      pilotLocationRepositoryProvider.overrideWithValue(
        configuration.configured
            ? PilotLocationRepository(
                (name, params) => Supabase.instance.client
                    .schema('api')
                    .rpc(name, params: params),
              )
            : null,
      ),
      contributionGatewayProvider.overrideWithValue(
        configuration.configured
            ? SupabaseContributionGateway(Supabase.instance.client)
            : null,
      ),
    ],
    child: const DigitalHeritageApp(),
  );
}
