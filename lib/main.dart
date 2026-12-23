import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

import 'app.dart';
import 'data/account_repository.dart';
import 'data/heritage_chat_repository.dart';
import 'data/contribution_repository.dart';
import 'data/pilot_location_repository.dart';
import 'data/public_catalog_repository.dart';
import 'data/approval_certificate_repository.dart';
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
  HeritageChatRepository? chat;
  if (configuration.configured) {
    configuration.validate();
    await Supabase.initialize(
      url: configuration.url,
      publishableKey: configuration.key,
    );
    repository = SupabaseAccountRepository(Supabase.instance.client);
    final chatUrl = HeritageChatRepository.parseOrigin(
      const String.fromEnvironment('HERITAGE_CHAT_URL'),
    );
    final nativeLoopbackChat = !kIsWeb && chatUrl?.scheme == 'http';
    if (chatUrl != null && (!nativeLoopbackChat || kDebugMode)) {
      final auth = Supabase.instance.client.auth;
      chat = HeritageChatRepository(
        endpoint: chatUrl,
        accessToken: () =>
            nativeLoopbackChat ? null : auth.currentSession?.accessToken,
        currentUserId: () => auth.currentUser?.id,
      );
    }
  }
  return ProviderScope(
    overrides: [
      publicCatalogRepositoryProvider.overrideWithValue(
        configuration.configured
            ? PublicCatalogRepository(
                (name, params) => Supabase.instance.client
                    .schema('api')
                    .rpc(name, params: params),
              )
            : null,
      ),
      approvalCertificateRepositoryProvider.overrideWithValue(
        configuration.configured
            ? ApprovalCertificateRepository(
                rpc: (name, params) => Supabase.instance.client
                    .schema('api')
                    .rpc(name, params: params),
                download: (path) => Supabase.instance.client.storage
                    .from('approval-certificates')
                    .download(path),
                currentUserId: () =>
                    Supabase.instance.client.auth.currentUser?.id,
              )
            : null,
      ),
      accountRepositoryProvider.overrideWithValue(repository),
      heritageChatProvider.overrideWithValue(chat),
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
