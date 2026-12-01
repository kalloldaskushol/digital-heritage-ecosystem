import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/account_repository.dart';
import '../../data/approval_certificate_repository.dart';
import '../../data/contribution_repository.dart';
import '../../l10n/heritage_localizations.dart';
import '../workspace/approval_certificate_panel.dart';
import 'admin_widgets.dart';

class StaffApprovalCertificatesButton extends ConsumerWidget {
  const StaffApprovalCertificatesButton({required this.actor, super.key});
  final AccountIdentity actor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(approvalCertificateRepositoryProvider) == null) {
      return const SizedBox.shrink();
    }
    return AdminButton(
      'Approved certificates',
      onPressed: () => showDialog<void>(
        context: context,
        builder: (_) => _StaffApprovalCertificates(actor: actor),
      ),
    );
  }
}

class _StaffApprovalCertificates extends ConsumerStatefulWidget {
  const _StaffApprovalCertificates({required this.actor});
  final AccountIdentity actor;

  @override
  ConsumerState<_StaffApprovalCertificates> createState() =>
      _StaffApprovalCertificatesState();
}

class _StaffApprovalCertificatesState
    extends ConsumerState<_StaffApprovalCertificates> {
  final _cursors = <ContributionCursor?>[null];
  late Future<(List<StaffCertificateEntry>, ContributionCursor?)> _page;
  StaffCertificateEntry? _selected;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _page = ref
        .read(approvalCertificateRepositoryProvider)!
        .listStaff(widget.actor.id, _cursors.last);
    _page.ignore();
  }

  @override
  Widget build(BuildContext context) {
    final actor = ref.watch(accountIdentityProvider).asData?.value;
    final selected = _selected;
    return AlertDialog(
      title: const HeritageText('Approved certificates'),
      scrollable: true,
      content: SizedBox(
        width: 540,
        child: actor?.id != widget.actor.id || actor?.role != widget.actor.role
            ? const AdminCopy('Account access unavailable')
            : selected == null
            ? _list()
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(selected.title),
                  const SizedBox(height: 12),
                  ApprovalCertificatePanel(
                    key: ValueKey(selected.submissionId),
                    owner: widget.actor.id,
                    submissionId: selected.submissionId,
                    access: ApprovalCertificateAccess.staff,
                  ),
                  const SizedBox(height: 8),
                  AdminButton(
                    'Back to certificates',
                    onPressed: () => setState(() => _selected = null),
                  ),
                ],
              ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const HeritageText('Close'),
        ),
      ],
    );
  }

  Widget _list() => FutureBuilder(
    future: _page,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const AdminCopy('Loading certificates…');
      }
      if (snapshot.hasError) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AdminCopy('Approved certificates could not be loaded.'),
            AdminButton('Retry', onPressed: () => setState(_load)),
          ],
        );
      }
      final (entries, next) = snapshot.data!;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (entries.isEmpty)
            const AdminCopy(
              'No approval certificates are available for this account.',
            ),
          for (final entry in entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: AdminPanel(
                children: [
                  Text(entry.title),
                  const SizedBox(height: 8),
                  AdminButton(
                    'Open certificate',
                    buttonKey: ValueKey(
                      'staff-certificate-${entry.submissionId}',
                    ),
                    onPressed: () => setState(() => _selected = entry),
                  ),
                ],
              ),
            ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (_cursors.length > 1)
                AdminButton(
                  'Previous',
                  onPressed: () => setState(() {
                    _cursors.removeLast();
                    _load();
                  }),
                ),
              if (next != null)
                AdminButton(
                  'Next',
                  onPressed: () => setState(() {
                    _cursors.add(next);
                    _load();
                  }),
                ),
            ],
          ),
        ],
      );
    },
  );
}
