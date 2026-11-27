import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/heritage_theme.dart';
import '../../l10n/heritage_localizations.dart';
import '../shared/reference_icon.dart';
import 'workspace_widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/account_repository.dart';
import '../../data/contribution_repository.dart';
import 'connected_account_screen.dart';

/// Navigation only: never fabricates identity, account details or contribution counts.
class UserProfileScreen extends ConsumerWidget {
  const UserProfileScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => CitizenScaffold(
    title: 'User Profile',
    children: [
      const WorkspaceHero(
        title: 'User Profile',
        bangla: 'ব্যবহারকারীর প্রোফাইল',
        eyebrow: 'Citizen workspace',
        description:
            'Access your saved heritage and local contribution workspace.',
      ),
      if (ref.watch(accountRepositoryProvider) != null)
        const ConnectedProfileAccount()
      else
        WorkspaceCard(
          title: 'Account not connected',
          description:
              'Accounts and sign-in are not connected in this pilot. You can still browse heritage, save records, and prepare a local draft.',
          center: true,
          leading: const WorkspaceEmblem('user'),
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 384),
              child: WorkspaceButton(
                'Sign In / Register',
                icon: 'user',
                onPressed: () => context.push('/auth'),
              ),
            ),
            const SizedBox(height: 8),
            const WorkspaceCopy(
              'Prototype preview — authentication not connected.',
              center: true,
            ),
          ],
        ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HeritageText(
            'Your Workspace',
            style: context.serif.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          const WorkspaceCopy('Local browser activity'),
        ],
      ),
      LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth >= 850
              ? (constraints.maxWidth - 20) / 3
              : constraints.maxWidth;
          return Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final (title, description, path, icon) in [
                (
                  'Saved Heritage',
                  'Revisit heritage records saved on this device.',
                  '/registry',
                  'bookmark',
                ),
                (
                  'My Submissions',
                  ref.watch(contributionGatewayProvider) == null
                      ? 'Continue your local heritage draft.'
                      : 'View account contributions and continue your drafts.',
                  '/my-submissions',
                  'edit',
                ),
                (
                  'Submission Status',
                  ref.watch(contributionGatewayProvider) == null
                      ? 'View the pilot tracking state and illustrative workflow.'
                      : 'Follow account submissions and citizen-visible Admin feedback.',
                  '/submission-status',
                  'archive',
                ),
              ])
                SizedBox(
                  width: width,
                  child: Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    child: InkWell(
                      key: Key('profile-link-$path'),
                      borderRadius: BorderRadius.circular(22),
                      onTap: () => context.push(path),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: const Color(0xFFC1ECD4),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Center(
                                child: ReferenceIcon(icon, size: 20),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  HeritageText(
                                    title,
                                    style: context.serif.copyWith(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      height: 1.5,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  WorkspaceCopy(description),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            const ReferenceIcon('chevron-right', size: 20),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
      WorkspaceCard(
        title: 'Support local heritage',
        description:
            'Explore the admin request form. Only Super Admin can approve access and assign permissions.',
        tinted: true,
        children: [
          WorkspaceButton(
            'Request to Become Admin',
            icon: 'shield',
            onPressed: () => context.push('/request-admin'),
          ),
          const SizedBox(height: 8),
          const WorkspaceCopy('Prototype preview — requests are not sent.'),
          for (final (label, description, path) in [
            (
              ref.watch(contributionGatewayProvider) == null
                  ? 'Admin Workspace Preview'
                  : 'Admin Workspace',
              ref.watch(contributionGatewayProvider) == null
                  ? 'View the disconnected dashboard. This does not grant admin access.'
                  : 'Open the account review workspace. The server checks your assigned permissions.',
              '/admin',
            ),
            (
              'Super Admin Workspace Preview',
              'View illustrative access-management screens. This does not grant Super Admin access.',
              '/super-admin',
            ),
          ]) ...[
            const SizedBox(height: 12),
            WorkspaceButton(
              label,
              icon: 'shield',
              onPressed: () => context.push(path),
            ),
            const SizedBox(height: 8),
            WorkspaceCopy(description),
          ],
        ],
      ),
      WorkspaceNotice(
        'On this device',
        ref.watch(contributionGatewayProvider) == null
            ? 'Saved heritage and drafts are local to this browser. They are not synced across devices. Submission tracking is not connected.'
            : 'Offline drafts and saved heritage stay on this device. Account contributions sync only through explicit account actions.',
      ),
    ],
  );
}
