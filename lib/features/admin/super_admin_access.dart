import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/account_repository.dart';
import '../../data/contribution_repository.dart';
import 'admin_widgets.dart';
import 'super_admin_screens.dart';

String superFeedback(Object error) => switch (error is ContributionFailure
    ? error.code
    : '') {
  'SESSION_REQUIRED' => 'Sign in to open the Super Admin workspace.',
  'SUPER_ADMIN_REQUIRED' ||
  'ACCOUNT_UNAVAILABLE' => 'Verified, active Super Admin access is required.',
  'INVALID_INPUT' =>
    'Choose an area, permissions and a reason before confirming.',
  'VERSION_CONFLICT' =>
    'Access changed elsewhere. Reload the person and review your choices again. Your proposed choices are retained.',
  'INVALID_TRANSITION' =>
    'This assignment cannot be changed here. Reload the person and check the existing permissions.',
  'NOT_FOUND' =>
    'This person is unavailable or is not eligible for this directory.',
  'UNCERTAIN' =>
    'The access-change result is uncertain. Retry the same change before editing or leaving this person.',
  _ =>
    'Super Admin data could not be confirmed. Try again. No zero has been assumed.',
};

class SuperAdminAccess extends ConsumerWidget {
  const SuperAdminAccess({
    required this.active,
    required this.builder,
    this.selection,
    this.navigationEnabled = true,
    super.key,
  });
  final String active;
  final String? selection;
  final bool navigationEnabled;
  final Widget Function(AccountIdentity) builder;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gateway = ref.watch(contributionGatewayProvider);
    final identity = ref.watch(accountIdentityProvider);
    return SuperFrame(
      active: active,
      title: active,
      connected: gateway != null,
      selection: selection,
      navigationEnabled: navigationEnabled,
      children: [
        AdminHeading(active),
        if (gateway == null)
          const AdminPanel(
            children: [
              AdminCopy(
                'Connect the shared backend to load this workspace. No live totals are available.',
              ),
            ],
          )
        else
          identity.when(
            skipLoadingOnRefresh: true,
            loading: () => const AdminFeedback('Checking Super Admin access…'),
            error: (_, _) => Column(
              children: [
                const AdminFeedback(
                  'Verified, active Super Admin access is required.',
                ),
                AdminButton(
                  'Refresh account access',
                  onPressed: () => ref.invalidate(accountIdentityProvider),
                ),
              ],
            ),
            data: (actor) {
              if (actor == null) {
                return AdminPanel(
                  children: [
                    const AdminCopy(
                      'Sign in to open the Super Admin workspace.',
                    ),
                    AdminButton(
                      'Sign In',
                      onPressed: () => context.push(
                        Uri(
                          path: '/auth',
                          queryParameters: {
                            'next': GoRouterState.of(context).uri.toString(),
                          },
                        ).toString(),
                      ),
                    ),
                  ],
                );
              }
              if (actor.role != 'SUPER_ADMIN' || gateway.userId != actor.id) {
                return const AdminFeedback(
                  'Verified, active Super Admin access is required.',
                );
              }
              return KeyedSubtree(
                key: ValueKey('${actor.id}:${actor.role}'),
                child: builder(actor),
              );
            },
          ),
      ],
    );
  }
}

String superNumber(BuildContext context, int value) {
  final text = '$value';
  return Localizations.localeOf(context).languageCode == 'bn'
      ? String.fromCharCodes(
          text.codeUnits.map((c) => c >= 48 && c <= 57 ? c + 0x09e6 - 48 : c),
        )
      : text;
}
