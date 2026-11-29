import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/heritage_theme.dart';
import '../../l10n/heritage_localizations.dart';
import '../shared/reference_icon.dart';
import 'admin_widgets.dart';
import 'review_queue_screen.dart';
import '../shared/app_chrome.dart' show CatalogGate;

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});
  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final _scroll = ScrollController();
  final _queueKey = GlobalKey();
  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _queue() =>
      Scrollable.ensureVisible(_queueKey.currentContext!, alignment: 0);
  String _feedback = '';
  void _defer(String label) =>
      setState(() => _feedback = adminDeferredMessage(label));
  @override
  Widget build(BuildContext context) => AdminCatalogGate(
    builder: (context, _) => CatalogGate(
      builder: (context, _) => AdminScaffold(
        scrollController: _scroll,
        active: 'Dashboard',
        onDeferred: _defer,
        children: [
          const AdminHero(
            title: 'Dashboard & Review Queue',
            bangla: 'প্রশাসনিক ড্যাশবোর্ড',
            description:
                'Review contributions and maintain heritage information within assigned permissions.',
            dashboard: true,
          ),
          const AdminNotice(
            'Administration not connected',
            'Administration is not connected in this prototype. No live submissions, assigned permissions or publication actions are available.',
            boxedIcon: true,
          ),
          if (_feedback.isNotEmpty) AdminFeedback(_feedback),
          adminColumns(
            context,
            adminStack([
              const AdminPanel(
                title: 'Geographic Scope',
                icon: 'compass',
                headerTrailing: AdminBadge('No scope assigned'),
                children: [
                  AdminCopy(
                    'Only Super Admin can assign geographic scope and permissions.',
                  ),
                  SizedBox(height: 12),
                  AdminPanel(
                    radius: 12,
                    color: adminBlue,
                    children: [
                      AdminCopy(
                        'Pilot geography: Sylhet Division.',
                        bold: true,
                      ),
                      SizedBox(height: 4),
                      AdminCopy(
                        'Viewing this dashboard does not grant administrative control or permissions.',
                      ),
                    ],
                  ),
                ],
              ),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  AdminCopy('Overview', bold: true),
                  AdminBadge('Not connected'),
                ],
              ),
              LayoutBuilder(
                builder: (context, constraints) => Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final (label, icon) in const [
                      ('Contributions Awaiting Review', 'archive'),
                      ('Records Needing Updates', 'edit'),
                      ('Published Records', 'shield'),
                      ('Restricted Records', 'lock'),
                    ])
                      SizedBox(
                        width: (constraints.maxWidth - 10) / 2,
                        child: AdminPanel(
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: AdminCopy(label, bold: true)),
                                if (MediaQuery.sizeOf(context).width >=
                                    640) ...[
                                  const SizedBox(width: 8),
                                  ReferenceIcon(icon, size: 16),
                                ],
                              ],
                            ),
                            const SizedBox(height: 20),
                            Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.end,
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                Semantics(
                                  label: localize(context, 'Count unavailable'),
                                  child: ExcludeSemantics(
                                    child: Text(
                                      '—',
                                      style: context.mono.copyWith(
                                        fontSize: 28,
                                        height: 1.3,
                                        color: adminDeep,
                                      ),
                                    ),
                                  ),
                                ),
                                const AdminBadge('Not connected'),
                              ],
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              AdminPanel(
                title: 'Contribution Review',
                icon: 'check',
                children: [
                  const AdminPanel(
                    radius: 12,
                    color: adminBlue,
                    children: [
                      Center(child: ReferenceIcon('archive', size: 48)),
                      SizedBox(height: 12),
                      AdminCopy(
                        'No live review queue is connected.',
                        center: true,
                        bold: true,
                      ),
                      SizedBox(height: 4),
                      AdminCopy(
                        'Citizen contributions must be reviewed before publication.',
                        center: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  AdminButton(
                    'Open Review Queue',
                    primary: true,
                    icon: 'archive',
                    onPressed: _queue,
                  ),
                ],
              ),
            ]),
            adminStack([
              const AdminHeading('Workspace Tools'),
              const AdminCopy('Planned heritage maintenance tools'),
              for (final (title, description, icon, destination) in const [
                (
                  'Review Contributions',
                  'Inspect submitted information and supporting evidence.',
                  'check',
                  'Review Queue',
                ),
                (
                  'Maintain Heritage Records',
                  'Manage Food, Places and Culture within assigned scope.',
                  'book-open',
                  'Heritage Records',
                ),
              ])
                Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  child: InkWell(
                    key: Key('admin-tool-$destination'),
                    borderRadius: BorderRadius.circular(22),
                    onTap: () => switch (destination) {
                      'Review Queue' => _queue(),
                      'Heritage Records' => context.go(
                        '/admin/heritage-records',
                      ),
                      _ => _defer(destination),
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: adminNoticeBlue,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(child: ReferenceIcon(icon, size: 20)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                AdminCopy(title, bold: true),
                                const SizedBox(height: 2),
                                AdminCopy(
                                  description,
                                  color: const Color(0xFF59615C),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          const ReferenceIcon('chevron-right', size: 16),
                        ],
                      ),
                    ),
                  ),
                ),
              AdminPanel(
                title: 'Review Workflow Guidance',
                children: [
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: AdminBadge('Planned workflow'),
                  ),
                  const SizedBox(height: 16),
                  LayoutBuilder(
                    builder: (context, constraints) => Wrap(
                      spacing: 4,
                      runSpacing: 12,
                      children: [
                        for (final (index, label) in const [
                          (1, 'Submission'),
                          (2, 'Review'),
                          (3, 'Verification'),
                          (4, 'Publication'),
                        ])
                          SizedBox(
                            width: (constraints.maxWidth - 12) / 4,
                            child: Column(
                              children: [
                                CircleAvatar(
                                  radius: 14,
                                  backgroundColor: adminBlueStrong,
                                  child: Text(
                                    '$index',
                                    style: const TextStyle(fontSize: 10),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                HeritageText(
                                  label,
                                  textAlign: TextAlign.center,
                                  style: context.mono.copyWith(
                                    fontSize: 9,
                                    height: 2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  for (final text in const [
                    'Submission does not mean publication.',
                    'Verification and publication are separate decisions.',
                    'Sensitive cultural information may require restricted visibility.',
                    'Administrators operate only within assigned permissions.',
                  ])
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const ReferenceIcon(
                            'shield',
                            size: 16,
                            color: adminCoral,
                          ),
                          const SizedBox(width: 8),
                          Expanded(child: AdminCopy(text)),
                        ],
                      ),
                    ),
                ],
              ),
            ]),
          ),
          ReviewQueueScreen(
            key: _queueKey,
            embedded: true,
            samplePreview:
                GoRouterState.of(context).uri.queryParameters['preview'] ==
                'samples',
          ),
          const AdminPanel(
            title: 'Recent Activity',
            icon: 'history',
            children: [
              AdminPanel(
                radius: 12,
                color: adminBlue,
                children: [
                  AdminCopy('Activity logging is not connected.', bold: true),
                  SizedBox(height: 4),
                  AdminCopy(
                    'Administrative changes will be recorded here when the service is connected.',
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
