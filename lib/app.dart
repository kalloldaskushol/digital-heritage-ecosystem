import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'l10n/generated/app_localizations.dart';
import 'l10n/heritage_localizations.dart';

import 'core/heritage_theme.dart';
import 'core/app_route_observer.dart';
import 'features/add/add_screen.dart';
import 'features/explore/explore_screen.dart';
import 'features/places/place_detail_screen.dart';
import 'features/places/places_screen.dart';
import 'features/discovery/discovery_screen.dart';
import 'features/discovery/research_detail_screen.dart';
import 'features/workspace/saved_screen.dart';
import 'features/workspace/submissions_screen.dart';
import 'features/workspace/profile_screen.dart';
import 'features/workspace/preview_forms.dart';
import 'features/admin/admin_dashboard_screen.dart';
import 'features/admin/submission_review_screen.dart';
import 'features/admin/connected_submission_review_screen.dart';
import 'features/admin/connected_review_widgets.dart';
import 'features/admin/heritage_records_workspace.dart';
import 'features/admin/admin_routes.dart';
import 'features/admin/workflow_screens.dart';
import 'features/admin/tag_screens.dart';
import 'features/admin/activity_screens.dart';
import 'features/admin/super_overview_screen.dart';
import 'features/admin/super_people_screen.dart';
import 'features/admin/super_admin_routes.dart';
import 'data/administration.dart';
import 'data/account_repository.dart';
import 'data/contribution_repository.dart';
import 'features/workspace/account_contributions.dart';
import 'features/workspace/connected_account_screen.dart';

final appRouter = _createRouter();

GoRouter _createRouter() {
  // Detail pushes retain native back history and publish the real web URL.
  GoRouter.optionURLReflectsImperativeAPIs = true;
  return GoRouter(
    observers: [appRouteObserver],
    routes: <RouteBase>[
      GoRoute(path: '/', builder: (context, state) => const ExploreScreen()),
      GoRoute(
        path: '/admin/verification',
        builder: (context, state) =>
            const WorkflowDirectoryScreen(kind: WorkflowKind.verification),
      ),
      GoRoute(
        path: '/admin/verification/:recordId',
        builder: (context, state) => WorkflowDetailScreen(
          key: ValueKey(state.path),
          kind: WorkflowKind.verification,
          recordId: state.pathParameters['recordId']!,
        ),
      ),
      GoRoute(
        path: '/admin/status',
        builder: (context, state) =>
            const WorkflowDirectoryScreen(kind: WorkflowKind.publication),
      ),
      GoRoute(
        path: '/admin/status/:recordId/publication',
        builder: (context, state) => WorkflowDetailScreen(
          key: ValueKey(state.path),
          kind: WorkflowKind.publication,
          recordId: state.pathParameters['recordId']!,
        ),
      ),
      GoRoute(
        path: '/admin/tags',
        builder: (context, state) => const TagsManagerScreen(),
      ),
      GoRoute(
        path: '/admin/tags/:tagId',
        builder: (context, state) => TagDetailScreen(
          key: ValueKey(state.path),
          tagId: state.pathParameters['tagId']!,
        ),
      ),
      GoRoute(
        path: '/admin/activity-audit',
        builder: (context, state) => const ActivityAuditScreen(),
      ),
      GoRoute(
        path: '/admin/activity-audit/:exampleKey',
        builder: (context, state) => ActivityDetailScreen(
          key: ValueKey(state.path),
          exampleKey: state.pathParameters['exampleKey']!,
        ),
      ),
      GoRoute(
        path: '/super-admin',
        builder: (context, state) => const SuperOverviewScreen(),
      ),
      GoRoute(
        path: '/super-admin/people',
        builder: (context, state) => const SuperPeopleScreen(),
      ),
      GoRoute(
        path: '/super-admin/requests',
        redirect: (context, state) => retiredSuperPeoplePath(state.uri),
      ),
      GoRoute(
        path: '/super-admin/requests/:exampleId',
        redirect: (context, state) => retiredSuperPeoplePath(
          state.uri,
          state.pathParameters['exampleId'],
        ),
      ),
      GoRoute(
        path: '/super-admin/administrators',
        redirect: (context, state) => retiredSuperPeoplePath(state.uri),
      ),
      GoRoute(
        path: '/super-admin/administrators/:exampleId',
        redirect: (context, state) => retiredSuperPeoplePath(
          state.uri,
          state.pathParameters['exampleId'],
        ),
      ),
      GoRoute(
        path: '/admin',
        builder: (context, state) => Consumer(
          builder: (context, ref, _) =>
              ref.watch(contributionGatewayProvider) == null ||
                  state.uri.queryParameters['preview'] == 'samples'
              ? const AdminDashboardScreen()
              : const ConnectedAdminHome(),
        ),
      ),
      GoRoute(
        path: '/admin/media-library',
        redirect: (context, state) => adminWorkspacePath,
      ),
      GoRoute(
        path: '/admin/media-library/:mediaKey',
        redirect: (context, state) => adminWorkspacePath,
      ),
      GoRoute(
        path: '/admin/heritage-records',
        builder: (context, state) => const HeritageRecordsWorkspace(),
      ),
      GoRoute(
        path: '/admin/heritage-records/:recordId/edit',
        redirect: (context, state) => legacyRecordDestination(
          state.uri,
          state.pathParameters['recordId']!,
          editing: true,
        ),
      ),
      GoRoute(
        path: '/admin/heritage-records/:recordId',
        redirect: (context, state) => legacyRecordDestination(
          state.uri,
          state.pathParameters['recordId']!,
        ),
      ),
      GoRoute(
        path: '/admin/review-queue',
        redirect: (context, state) => legacyQueueDestination(state.uri),
      ),
      GoRoute(
        path: '/admin/review-queue/:sampleKey',
        builder: (context, state) => Consumer(
          builder: (context, ref, _) =>
              ref.watch(contributionGatewayProvider) != null &&
                  !const [
                    'example-place',
                    'example-food',
                    'example-culture',
                  ].contains(state.pathParameters['sampleKey'])
              ? ConnectedSubmissionReviewScreen(
                  key: ValueKey(state.pathParameters['sampleKey']),
                  id: state.pathParameters['sampleKey']!,
                )
              : SubmissionReviewScreen(
                  key: ValueKey(state.pathParameters['sampleKey']),
                  sampleKey: state.pathParameters['sampleKey']!,
                ),
        ),
      ),
      GoRoute(
        path: '/registry',
        builder: (context, state) => const SavedHeritageScreen(),
      ),
      GoRoute(
        path: '/my-submissions',
        builder: (context, state) => Consumer(
          builder: (context, ref, _) =>
              ref.watch(contributionGatewayProvider) == null
              ? const MySubmissionsScreen()
              : const ConnectedSubmissionsScreen(),
        ),
      ),
      GoRoute(
        path: '/submission-status',
        builder: (context, state) => Consumer(
          builder: (context, ref, _) =>
              ref.watch(contributionGatewayProvider) == null
              ? const SubmissionStatusScreen()
              : ConnectedSubmissionsScreen(
                  key: ValueKey(state.uri.queryParameters['id']),
                  submissionId: state.uri.queryParameters['id'],
                ),
        ),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const UserProfileScreen(),
      ),
      GoRoute(
        path: '/auth',
        builder: (context, state) => Consumer(
          builder: (context, ref, _) =>
              ref.watch(accountRepositoryProvider) == null
              ? const AccountAccessScreen()
              : ConnectedAccountScreen(next: state.uri.queryParameters['next']),
        ),
      ),
      GoRoute(path: '/request-admin', redirect: (context, state) => '/profile'),
      GoRoute(
        path: '/places',
        builder: (context, state) => const PlacesScreen(),
      ),
      GoRoute(
        path: '/food',
        builder: (context, state) => const DiscoveryScreen(culture: false),
      ),
      GoRoute(
        path: '/culture',
        builder: (context, state) => const DiscoveryScreen(culture: true),
      ),
      GoRoute(
        path: '/food/:id',
        builder: (context, state) => ResearchDetailScreen(
          recordId: state.pathParameters['id']!,
          culture: false,
        ),
      ),
      GoRoute(
        path: '/culture/:id',
        builder: (context, state) => ResearchDetailScreen(
          recordId: state.pathParameters['id']!,
          culture: true,
        ),
      ),
      GoRoute(
        path: '/places/prithimpasha-zamindar-bari',
        builder: (context, state) => const PlaceDetailScreen(),
      ),
      GoRoute(
        path: '/places/jaintapur-megalithic-tombs',
        redirect: (context, state) => state.uri
            .replace(path: '/places/prithimpasha-zamindar-bari')
            .toString(),
      ),
      GoRoute(
        path: '/places/jaintiapur-megalithic-tombs',
        redirect: (context, state) => state.uri
            .replace(path: '/places/prithimpasha-zamindar-bari')
            .toString(),
      ),
      GoRoute(
        path: '/add',
        builder: (context, state) => AddScreen(
          key: ValueKey(state.uri.queryParameters['submission']),
          submissionId: state.uri.queryParameters['submission'],
          reportMode: state.uri.queryParameters['mode'] == 'report',
        ),
      ),
      GoRoute(
        path: '/places/:id',
        builder: (context, state) =>
            PlaceDetailScreen(recordId: state.pathParameters['id']!),
      ),
      GoRoute(path: '/image-credits', redirect: (context, state) => '/'),
    ],
    errorBuilder: (context, state) => const _NotFoundScreen(),
  );
}

class DigitalHeritageApp extends ConsumerWidget {
  const DigitalHeritageApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    return MaterialApp.router(
      title: 'Digital Heritage Ecosystem',
      debugShowCheckedModeBanner: false,
      theme: buildHeritageTheme(bangla: locale?.languageCode == 'bn'),
      locale: locale ?? const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      onGenerateTitle: (context) =>
          localize(context, 'Digital Heritage Ecosystem'),
      routerConfig: appRouter,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 2),
        ),
        child: ColoredBox(
          color: const Color(0xFFEDF0F5),
          child: Align(
            alignment: Alignment.topCenter,
            child: ListenableBuilder(
              listenable: appRouter.routeInformationProvider,
              builder: (context, _) => ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth:
                      appRouter.routeInformationProvider.value.uri.path
                          .startsWith('/super-admin')
                      ? 620
                      : appRouter.routeInformationProvider.value.uri.path ==
                                '/admin' ||
                            appRouter.routeInformationProvider.value.uri.path
                                .startsWith('/admin/')
                      ? 1440
                      : 1180,
                ),
                child: locale == null ? const LanguageOpening() : child!,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NotFoundScreen extends StatelessWidget {
  const _NotFoundScreen();
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Image.asset(
                  'assets/images/heritage-logo.png',
                  width: 72,
                  height: 72,
                ),
                const SizedBox(height: 18),
                HeritageText(
                  'This path is not in the archive.',
                  textAlign: TextAlign.center,
                  style: context.serif.copyWith(
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                const HeritageText(
                  'The requested screen does not exist in this prototype.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: () => context.go('/'),
                  icon: const Icon(Icons.home_outlined),
                  label: const HeritageText('Return to Explore'),
                ),
                const SizedBox(height: 16),
                const LanguageControl(),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
