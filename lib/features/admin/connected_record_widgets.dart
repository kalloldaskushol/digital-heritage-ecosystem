import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/account_repository.dart';
import '../../data/contribution_repository.dart';
import '../../l10n/heritage_localizations.dart';
import 'admin_widgets.dart';
import 'records_widgets.dart';
import 'admin_routes.dart';

const accountRecordsPath = heritageRecordsWorkspacePath;
String accountRecordPath(String id, {bool editing = false, int? version}) =>
    recordWorkspacePath(id, editing: editing, version: version);

String recordFeedback(Object error) => switch (error is ContributionFailure
    ? error.code
    : '') {
  'SAVED' =>
    'Record changes saved. A new revision and audit entry were created. Nothing was published.',
  'SESSION_REQUIRED' =>
    'Sign in with the separate editor account to open account records.',
  'RECORD_ACCESS_REQUIRED' =>
    'Record maintenance requires a separate administrator account with records.maintain for the assigned area. Reviewing submissions does not grant editing access.',
  'ACCOUNT_UNAVAILABLE' =>
    'Account access could not be confirmed. Please refresh your account access.',
  'NOT_FOUND' =>
    'This record or revision is unavailable, or your account does not have maintenance permission for its area.',
  'VERSION_CONFLICT' =>
    'This record changed since you opened it. Your proposed text is retained. Reload the latest record before comparing and saving again.',
  'INVALID_INPUT' =>
    'Check the required fields, text limits and change note before trying again.',
  'UNCERTAIN' =>
    'The save result could not be confirmed. Keep this page open and retry the same save before making further edits.',
  _ =>
    'Account records could not be loaded. Try again; your proposed text has not been cleared.',
};

class AccountRecordAccess extends ConsumerWidget {
  const AccountRecordAccess({
    required this.next,
    required this.builder,
    this.fallbackFrame,
    super.key,
  });
  final String next;
  final Widget Function(AccountIdentity) builder;
  final Widget Function(Widget)? fallbackFrame;
  Widget _fallback(Widget child) => fallbackFrame?.call(child) ?? child;
  @override
  Widget build(BuildContext context, WidgetRef ref) => ref
      .watch(accountIdentityProvider)
      .when(
        skipLoadingOnRefresh: true,
        loading: () => _fallback(
          const AdminPanel(children: [AdminCopy('Checking record access…')]),
        ),
        error: (_, _) => _fallback(
          AdminPanel(
            children: [
              AdminFeedback(
                recordFeedback(
                  const ContributionFailure('ACCOUNT_UNAVAILABLE'),
                ),
              ),
              AdminButton(
                'Refresh account access',
                onPressed: () => ref.invalidate(accountIdentityProvider),
              ),
            ],
          ),
        ),
        data: (actor) {
          if (actor == null) {
            return _fallback(
              AdminPanel(
                title: 'Sign in to manage records',
                children: [
                  AdminCopy(
                    recordFeedback(
                      const ContributionFailure('SESSION_REQUIRED'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  AdminButton(
                    'Sign In',
                    primary: true,
                    onPressed: () => context.push(
                      Uri(
                        path: '/auth',
                        queryParameters: {'next': next},
                      ).toString(),
                    ),
                  ),
                ],
              ),
            );
          }
          if (ref.read(contributionGatewayProvider)?.userId != actor.id) {
            return _fallback(
              const AdminPanel(
                children: [AdminCopy('Checking record access…')],
              ),
            );
          }
          if (!['ADMIN', 'SUPER_ADMIN'].contains(actor.role)) {
            return _fallback(
              AdminPanel(
                title: 'Record maintenance access required',
                children: [
                  AdminCopy(
                    recordFeedback(
                      const ContributionFailure('RECORD_ACCESS_REQUIRED'),
                    ),
                  ),
                  AdminButton(
                    'Refresh account access',
                    onPressed: () => ref.invalidate(accountIdentityProvider),
                  ),
                ],
              ),
            );
          }
          return KeyedSubtree(
            key: ValueKey('${actor.id}:${actor.role}'),
            child: builder(actor),
          );
        },
      );
}

class RecordSourceNavigation extends StatelessWidget {
  const RecordSourceNavigation({required this.account, super.key});
  final bool account;
  @override
  Widget build(BuildContext context) => AdminPanel(
    radius: 12,
    children: [
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          Semantics(
            selected: !account,
            child: AdminButton(
              'Demo Records',
              primary: !account,
              onPressed: () =>
                  context.go('/admin/heritage-records?source=demo'),
            ),
          ),
          Semantics(
            selected: account,
            child: AdminButton(
              'Account Records',
              primary: account,
              onPressed: () => context.go(accountRecordsPath),
            ),
          ),
        ],
      ),
    ],
  );
}

class ConnectedRecordLayout extends StatelessWidget {
  const ConnectedRecordLayout({
    required this.children,
    this.editing = false,
    this.bottomActions,
    this.embedded = false,
    this.scrollController,
    super.key,
  });
  final List<Widget> children;
  final bool editing;
  final bool embedded;
  final ScrollController? scrollController;
  final Widget? bottomActions;
  @override
  Widget build(BuildContext context) => AdminScaffold(
    embedded: embedded,
    scrollController: scrollController,
    active: 'Heritage Records',
    connected: true,
    connectedLabel: 'Account records',
    bottomActions: bottomActions,
    footer: const RecordsFooter(),
    footerNotice: const AdminCopy(
      'Record changes are sent only after explicit confirmation. Verification and publication remain separate.',
      center: true,
    ),
    onDeferred: (label) => ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: HeritageText(adminDeferredMessage(label))),
    ),
    children: [
      if (!embedded) const RecordSourceNavigation(account: true),
      if (!embedded)
        RecordTitlePanel(
          title: editing ? 'Edit Account Record' : 'Account Heritage Records',
          bangla: editing
              ? 'অ্যাকাউন্ট রেকর্ড সম্পাদনা'
              : 'অ্যাকাউন্টের ঐতিহ্য রেকর্ড',
          eyebrow: 'Private account workspace',
          description:
              'Maintain approved submission candidates within your assigned area.',
          notice:
              'These are unpublished, non-authoritative prototype candidates. Editing does not approve sources, verify heritage claims or publish a public dossier.',
        ),
      if (!embedded)
        const AdminNotice(
          'Private account records are separate from the seven demo records. Demo records are never uploaded by this directory.',
          'Record maintenance requires a separate administrator account with records.maintain for the assigned area. Reviewing submissions does not grant editing access.',
        ),
      ...children,
    ],
  );
}
