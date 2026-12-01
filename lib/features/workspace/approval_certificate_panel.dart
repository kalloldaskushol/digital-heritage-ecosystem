import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/approval_certificate_repository.dart';
import '../../data/public_catalog_repository.dart';
import '../../data/save_certificate.dart';
import 'workspace_widgets.dart';

final saveCertificateProvider =
    Provider<Future<bool> Function(Uint8List, String)>(
      (ref) => saveCertificate,
    );

class ApprovalCertificatePanel extends ConsumerStatefulWidget {
  const ApprovalCertificatePanel({
    required this.owner,
    required this.submissionId,
    this.access = ApprovalCertificateAccess.applicant,
    super.key,
  });
  final String owner, submissionId;
  final ApprovalCertificateAccess access;
  @override
  ConsumerState<ApprovalCertificatePanel> createState() =>
      _ApprovalCertificatePanelState();
}

class _ApprovalCertificatePanelState
    extends ConsumerState<ApprovalCertificatePanel> {
  Timer? _poll;
  ApprovalCertificate? _certificate;
  bool _loading = true, _busy = false;
  String? _error, _feedback;
  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    _poll?.cancel();
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final item = await ref
          .read(approvalCertificateRepositoryProvider)!
          .read(widget.owner, widget.submissionId, access: widget.access);
      if (!mounted) return;
      setState(() => _certificate = item);
      if (item.pending) _poll = Timer(const Duration(seconds: 10), _load);
    } on Object {
      if (mounted) {
        setState(
          () => _error = widget.access == ApprovalCertificateAccess.staff
              ? 'This certificate could not be opened.'
              : 'The certificate service is unavailable. Your approval has not been changed.',
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _download() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _feedback = null;
    });
    try {
      final repo = ref.read(approvalCertificateRepositoryProvider)!;
      final result = await repo.fetch(
        widget.owner,
        widget.submissionId,
        access: widget.access,
      );
      if (!mounted) return;
      repo.checkOwner(widget.owner);
      final saved = await ref.read(saveCertificateProvider)(
        result.$2,
        'approval-certificate-${result.$1.id}.pdf',
      );
      if (mounted) {
        setState(
          () => _feedback = saved
              ? 'Certificate download started.'
              : 'Certificate save cancelled.',
        );
      }
    } on Object {
      if (mounted) {
        setState(
          () => _feedback =
              'The certificate could not be downloaded. Retry without approving again.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => WorkspaceCard(
    title: 'Approval Certificate',
    children: [
      if (_loading)
        const WorkspaceCopy('Checking certificate…')
      else if (_error != null)
        WorkspaceCopy(_error!)
      else if (_certificate?.state == 'LEGACY_NOT_ISSUED')
        const WorkspaceCopy(
          'This older approval needs a separate publication decision. No certificate was issued by the new workflow.',
        )
      else if (_certificate?.pending == true)
        WorkspaceCopy(
          widget.access == ApprovalCertificateAccess.staff
              ? 'The certificate is being prepared.'
              : 'Your approval is saved. The private PDF is being prepared automatically; failed generation retries without another Admin decision.',
        )
      else if (_certificate?.state == 'READY') ...[
        if (widget.access == ApprovalCertificateAccess.applicant) ...[
          const WorkspaceCopy(
            'Your private certificate records the approval-time names, record and approval date. It is not official heritage verification.',
          ),
          const SizedBox(height: 12),
        ],
        WorkspaceButton(
          'Download Approval Certificate',
          primary: true,
          onPressed: _busy ? null : _download,
        ),
      ],
      if (_feedback != null)
        Semantics(liveRegion: true, child: WorkspaceCopy(_feedback!)),
      if (!_busy) ...[
        const SizedBox(height: 8),
        WorkspaceButton('Refresh certificate', onPressed: _load),
      ],
      if (widget.access == ApprovalCertificateAccess.applicant &&
          _certificate?.recordId != null &&
          ref.watch(publicCatalogRepositoryProvider) != null)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: WorkspaceButton(
            'Open published record',
            onPressed: () async {
              try {
                final record = await ref
                    .read(publicCatalogRepositoryProvider)!
                    .read(_certificate!.recordId!);
                if (context.mounted) context.push(record.route);
              } on Object {
                if (mounted) {
                  setState(
                    () => _feedback =
                        'This record is not published or is unavailable.',
                  );
                }
              }
            },
          ),
        ),
    ],
  );
}
