import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/heritage_theme.dart';
import '../../data/admin_review.dart';
import '../../l10n/heritage_localizations.dart';
import '../shared/reference_icon.dart';
import 'admin_widgets.dart';

const sampleQueuePath = '/admin/review-queue?preview=samples';

class SubmissionReviewScreen extends StatefulWidget {
  const SubmissionReviewScreen({required this.sampleKey, super.key});
  final String sampleKey;
  @override
  State<SubmissionReviewScreen> createState() => _SubmissionReviewScreenState();
}

class _SubmissionReviewScreenState extends State<SubmissionReviewScreen> {
  final _feedback = TextEditingController();
  final _feedbackFocus = FocusNode(), _resultFocus = FocusNode();
  final _scrollKey = GlobalKey();
  List<bool> _checks = [];
  String _error = '', _workspaceFeedback = '';
  ReviewDecisionPreview? _result;
  @override
  void dispose() {
    _feedback.dispose();
    _feedbackFocus.dispose();
    _resultFocus.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant SubmissionReviewScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.sampleKey != widget.sampleKey) {
      _feedback.clear();
      _checks = [];
      _result = null;
      _error = '';
      _workspaceFeedback = '';
    }
  }

  void _defer(String label) =>
      setState(() => _workspaceFeedback = adminDeferredMessage(label));
  @override
  Widget build(BuildContext context) => AdminCatalogGate(
    builder: (context, catalog) {
      final sample = catalog.find(widget.sampleKey);
      if (sample == null) {
        return AdminScaffold(
          active: 'Review Queue',
          onDeferred: _defer,
          children: [
            const AdminPanel(
              title: 'Sample contribution not available',
              children: [
                AdminCopy(
                  'This local prototype only provides the three illustrative contributions in the sample queue. No live submission was found or changed.',
                ),
              ],
            ),
            AdminButton(
              'Back to Review Queue',
              onPressed: () => context.go(sampleQueuePath),
              icon: 'arrow-left',
            ),
            if (_workspaceFeedback.isNotEmpty)
              AdminFeedback(_workspaceFeedback),
          ],
        );
      }
      if (_checks.length != catalog.checklist.length) {
        _checks = List.filled(catalog.checklist.length, false);
      }
      final result = _result;
      return AdminScaffold(
        active: 'Review Queue',
        onDeferred: _defer,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              onPressed: () => context.go(sampleQueuePath),
              icon: const ReferenceIcon('arrow-left', size: 16),
              label: const HeritageText(
                'Back to Review Queue',
                style: TextStyle(fontSize: 12),
              ),
            ),
          ),
          Focus(
            focusNode: _resultFocus,
            child: AdminPanel(
              key: _scrollKey,
              radius: 12,
              accentTop: true,
              children: [
                Semantics(
                  header: true,
                  child: HeritageText(
                    result == null
                        ? 'Submission Review'
                        : 'Submission Review: Decision Result',
                    style: context.serif.copyWith(
                      fontSize: 24,
                      height: 1.4,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  result == null
                      ? 'অবদান পর্যালোচনা'
                      : 'অবদান পর্যালোচনা: সিদ্ধান্তের ফলাফল',
                  style: context.bangla.copyWith(
                    fontSize: 16,
                    height: 1.7,
                    color: adminCoral,
                  ),
                ),
                const SizedBox(height: 8),
                AdminCopy(
                  result == null
                      ? 'Inspect contribution details and supporting evidence before making a review decision.'
                      : 'Review your selected action and feedback in this local demonstration.',
                ),
                if (result == null) ...[
                  const SizedBox(height: 16),
                  const AdminNotice(
                    'Sample contribution — preview only.',
                    'No live submission, assigned permissions or administrative decisions are connected.',
                  ),
                ],
              ],
            ),
          ),
          if (_workspaceFeedback.isNotEmpty) AdminFeedback(_workspaceFeedback),
          if (result != null)
            ..._resultWidgets(context, catalog, sample, result)
          else ...[
            AdminPanel(
              radius: 12,
              children: [
                const Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 8,
                  runSpacing: 8,
                  children: [AdminCopy('Overview'), AdminBadge('Preview only')],
                ),
                const SizedBox(height: 16),
                AdminHeading(sample.title),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(width: 48, height: 2, color: adminCoral),
                ),
                const SizedBox(height: 16),
                _summary(context, sample, sample.status),
              ],
            ),
            adminColumns(
              context,
              adminStack([
                AdminPanel(
                  radius: 12,
                  title: 'Submitted Details',
                  icon: 'book-open',
                  children: [
                    const AdminCopy('Sample Description', bold: true),
                    const SizedBox(height: 8),
                    AdminPanel(
                      radius: 8,
                      color: adminBlue,
                      children: [
                        AdminCopy(sample.description),
                        const AdminCopy(
                          'This example does not establish a factual heritage claim.',
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const AdminCopy('Location Information', bold: true),
                    AdminCopy(sample.location),
                    const AdminCopy(
                      'Regional placeholder. No exact site, upazila or coordinates supplied.',
                    ),
                    const SizedBox(height: 12),
                    const AdminCopy('Tradition Bearer', bold: true),
                    const AdminCopy('Not provided'),
                  ],
                ),
                AdminPanel(
                  radius: 12,
                  title: 'Supporting Evidence',
                  icon: 'gallery',
                  children: [
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: AdminBadge('2 placeholders'),
                    ),
                    const SizedBox(height: 12),
                    const AdminNotice(
                      'No real photo or audio is attached. These placeholders demonstrate the evidence interface only.',
                      '',
                    ),
                    const SizedBox(height: 16),
                    for (final media in ['Photo', 'Audio'])
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: AdminPanel(
                          radius: 12,
                          color: adminBlue,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ReferenceIcon(
                                  media == 'Photo' ? 'camera' : 'microphone',
                                  size: 32,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      AdminCopy(
                                        'Sample evidence placeholder — $media',
                                        bold: true,
                                      ),
                                      const AdminCopy(
                                        'Preview only · No attached file',
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            AdminButton(
                              media == 'Photo'
                                  ? 'View Evidence Details'
                                  : 'Inspect Audio Metadata',
                              buttonKey: Key('evidence-${media.toLowerCase()}'),
                              icon: media == 'Photo' ? 'eye' : 'audio-wave',
                              onPressed: () => _evidence(media),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ]),
              adminStack([
                AdminPanel(
                  radius: 12,
                  title: 'Review Checklist',
                  icon: 'check',
                  children: [
                    const AdminPanel(
                      radius: 8,
                      color: adminBlue,
                      children: [
                        AdminCopy(
                          'These checks do not establish official verification. Selections are optional in this preview.',
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    for (var i = 0; i < catalog.checklist.length; i++)
                      Material(
                        color: Colors.transparent,
                        child: CheckboxListTile(
                          key: Key('review-check-$i'),
                          value: _checks[i],
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          title: AdminCopy(catalog.checklist[i]),
                          onChanged: (value) =>
                              setState(() => _checks[i] = value ?? false),
                        ),
                      ),
                  ],
                ),
                AdminPanel(
                  radius: 12,
                  title: 'Reviewer Feedback',
                  icon: 'edit',
                  children: [
                    const AdminCopy('Review Notes', bold: true),
                    const SizedBox(height: 8),
                    Semantics(
                      label: localize(context, 'Review Notes'),
                      child: TextField(
                        key: const Key('review-feedback'),
                        controller: _feedback,
                        focusNode: _feedbackFocus,
                        minLines: 5,
                        maxLines: null,
                        onChanged: (_) {
                          if (_error.isNotEmpty) setState(() => _error = '');
                        },
                        style: const TextStyle(fontSize: 14, height: 1.7),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: adminBlue,
                          hintText: localize(
                            context,
                            'Enter observations, required revisions, or reasons for your decision…',
                          ),
                          errorText: _error.isEmpty
                              ? null
                              : localize(context, _error),
                          errorMaxLines: 5,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const AdminCopy(
                      'A reason is required when requesting changes or rejecting a contribution.',
                      color: adminCoral,
                    ),
                  ],
                ),
                AdminPanel(
                  radius: 12,
                  title: 'Decision Actions',
                  children: [
                    const AdminNotice(
                      'Approval does not mean publication. These actions open a local confirmation preview only.',
                      '',
                    ),
                    const SizedBox(height: 12),
                    for (final decision in ReviewDecision.values)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: AdminButton(
                          decision.action,
                          buttonKey: Key('review-decision-${decision.name}'),
                          icon: decision.icon,
                          primary: decision == ReviewDecision.approve,
                          color: switch (decision) {
                            ReviewDecision.approve => context.heritage.heritage,
                            ReviewDecision.changes => const Color(0xFFFFDBCF),
                            ReviewDecision.reject => adminBlueStrong,
                          },
                          onPressed: () => _requestDecision(sample, decision),
                        ),
                      ),
                  ],
                ),
              ]),
            ),
          ],
        ],
      );
    },
  );
  Widget _summary(
    BuildContext context,
    ReviewQueueSample sample,
    ReviewStatus status,
  ) => LayoutBuilder(
    builder: (context, constraints) {
      final count = MediaQuery.sizeOf(context).width >= 1024 ? 4 : 2;
      final width = (constraints.maxWidth - (count - 1) * 8) / count;
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final (label, value) in [
            ('Pillar', sample.pillar.label),
            ('Location', sample.location),
            ('Status', '${status.label} — Preview'),
            ('Scope', 'No scope assigned'),
          ])
            SizedBox(
              width: width,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: adminBlue,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HeritageText(
                      label,
                      style: context.mono.copyWith(
                        fontSize: 10,
                        height: 2,
                        color: const Color(0xFF59615C),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ReferenceIcon(switch (label) {
                          'Pillar' => sample.pillar.icon,
                          'Location' => 'location',
                          'Status' => 'eye',
                          _ => 'lock',
                        }, size: 16),
                        const SizedBox(width: 6),
                        Expanded(child: AdminCopy(value, bold: true)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      );
    },
  );
  List<Widget> _resultWidgets(
    BuildContext context,
    AdminReviewCatalog catalog,
    ReviewQueueSample sample,
    ReviewDecisionPreview result,
  ) => [
    const SemanticsResultNotice(),
    adminColumns(
      context,
      AdminPanel(
        radius: 12,
        title: 'Decision Summary',
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: AdminBadge('Preview only'),
          ),
          const SizedBox(height: 16),
          AdminPanel(
            radius: 8,
            color: adminDeep,
            children: [
              const AdminCopy('Selected action', color: Color(0xFFA5D0B9)),
              const SizedBox(height: 8),
              HeritageText(
                '${result.decision.status.label} — Preview',
                style: context.serif.copyWith(
                  fontSize: 20,
                  height: 1.6,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              const AdminCopy(
                'Approval does not mean publication.',
                color: Color(0xFFC1ECD4),
              ),
            ],
          ),
          const SizedBox(height: 16),
          AdminHeading(sample.title),
          const SizedBox(height: 16),
          _summary(context, sample, result.decision.status),
          const SizedBox(height: 16),
          AdminPanel(
            radius: 8,
            color: adminBlue,
            children: [
              const AdminCopy('Reviewer Feedback', bold: true),
              const SizedBox(height: 8),
              _literalFeedback(result.feedback),
            ],
          ),
          const SizedBox(height: 16),
          const AdminNotice(
            'No queue status, citizen submission, heritage record or permission was changed.',
            '',
            warning: true,
          ),
        ],
      ),
      AdminPanel(
        radius: 12,
        title: 'Review Checklist',
        children: [
          AdminCopy(
            '${result.checks.where((c) => c).length} of ${catalog.checklist.length} checks selected in this preview',
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < catalog.checklist.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    label: localize(
                      context,
                      result.checks[i] ? 'Selected:' : 'Not selected:',
                    ),
                    child: ReferenceIcon(
                      result.checks[i] ? 'check' : 'x',
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: AdminCopy(catalog.checklist[i])),
                ],
              ),
            ),
          const AdminPanel(
            radius: 8,
            color: adminBlue,
            children: [
              AdminCopy(
                'These checks do not establish official verification. No real evidence attachments were available in this example.',
              ),
            ],
          ),
        ],
      ),
    ),
    AdminButton(
      'Return to Review Queue',
      primary: true,
      icon: 'check',
      onPressed: () => context.go(sampleQueuePath),
    ),
    AdminButton(
      'Back to Admin Dashboard',
      icon: 'dashboard',
      onPressed: () => context.go('/admin'),
    ),
    AdminButton(
      'Edit decision preview',
      buttonKey: const Key('review-edit-preview'),
      onPressed: () {
        setState(() => _result = null);
        _toTop();
      },
    ),
  ];
  Widget _literalFeedback(String value) => value.isEmpty
      ? const AdminCopy('No reviewer feedback entered.')
      : Text(value, style: const TextStyle(fontSize: 12, height: 2));
  void _toTop() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted) return;
    final context = _scrollKey.currentContext;
    if (context != null) {
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 180),
      );
    }
    _resultFocus.requestFocus();
  });
  Future<void> _requestDecision(
    ReviewQueueSample sample,
    ReviewDecision decision,
  ) async {
    final message = decisionFeedbackError(decision, _feedback.text);
    setState(() => _error = message);
    if (message.isNotEmpty) {
      _feedbackFocus.requestFocus();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _feedbackFocus.context != null) {
          Scrollable.ensureVisible(_feedbackFocus.context!, alignment: .1);
        }
      });
      return;
    }
    FocusScope.of(context).unfocus();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => _PreviewDialog(
        title: 'Confirm preview: ${decision.action}',
        children: [
          const AdminNotice(
            'This is a decision preview only. Nothing will be sent to a server or published. No live status or permission will change.',
            '',
          ),
          const SizedBox(height: 16),
          AdminHeading(sample.title),
          const SizedBox(height: 16),
          AdminCopy('Selected action: ${decision.action}'),
          const SizedBox(height: 12),
          AdminPanel(
            radius: 8,
            children: [
              const AdminCopy('Your Feedback', bold: true),
              const SizedBox(height: 8),
              _literalFeedback(_feedback.text.trim()),
            ],
          ),
          const SizedBox(height: 16),
          const AdminCopy('Approval does not mean publication.'),
          const SizedBox(height: 16),
          AdminButton(
            'Cancel',
            onPressed: () => Navigator.pop(dialogContext, false),
          ),
          const SizedBox(height: 8),
          AdminButton(
            'Confirm Decision Preview',
            buttonKey: const Key('review-confirm'),
            primary: true,
            color: context.heritage.heritage,
            onPressed: () => Navigator.pop(dialogContext, true),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      setState(() {
        _result = ReviewDecisionPreview(
          decision: decision,
          feedback: _feedback.text,
          checks: _checks,
        );
        _workspaceFeedback = '';
      });
      _toTop();
    }
  }

  Future<void> _evidence(String media) => showDialog<void>(
    context: context,
    builder: (dialogContext) => _PreviewDialog(
      title: '$media evidence placeholder',
      children: [
        const AdminNotice(
          'No real attachment exists. This dialog demonstrates evidence inspection only.',
          '',
        ),
        const SizedBox(height: 16),
        Center(
          child: ReferenceIcon(
            media == 'Photo' ? 'camera' : 'microphone',
            size: 64,
          ),
        ),
        const SizedBox(height: 16),
        const AdminCopy('Type', bold: true),
        AdminCopy('$media placeholder'),
        const SizedBox(height: 12),
        const AdminCopy('File and metadata', bold: true),
        const AdminCopy(
          'Not supplied. No filename, duration, size, coordinates or documentary image is available.',
        ),
        const SizedBox(height: 16),
        AdminButton(
          'Close Evidence Preview',
          onPressed: () => Navigator.pop(dialogContext),
        ),
      ],
    ),
  );
}

class SemanticsResultNotice extends StatelessWidget {
  const SemanticsResultNotice({super.key});
  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: const AdminNotice(
      'Decision preview only. Nothing was sent to a server or published.',
      'Administrative and publication actions are not connected. This preview is held in memory only and disappears when you reload or leave this screen.',
    ),
  );
}

class _PreviewDialog extends StatelessWidget {
  const _PreviewDialog({required this.title, required this.children});
  final String title;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Dialog(
    insetPadding: const EdgeInsets.all(16),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: 512,
        maxHeight: MediaQuery.sizeOf(context).height * .9,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const AdminCopy('Local preview only'),
                      const SizedBox(height: 4),
                      AdminHeading(title),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                IconButton(
                  autofocus: true,
                  tooltip: localize(context, 'Close preview dialog'),
                  onPressed: () => Navigator.pop(context),
                  icon: const ReferenceIcon('x'),
                  style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    ),
  );
}
