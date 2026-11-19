import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../core/heritage_theme.dart';
import '../../data/administration.dart';
import '../../l10n/heritage_localizations.dart';
import '../shared/reference_icon.dart';
import 'admin_widgets.dart';
import 'management_widgets.dart';
import 'media_widgets.dart';
import 'records_widgets.dart';

const _superLinks = <(String, String)>[
  ('Dashboard', '/super-admin'),
  ('Admin Access Requests', '/super-admin/requests'),
  ('Administrators', '/super-admin/administrators'),
];

class SuperFrame extends StatefulWidget {
  const SuperFrame({
    required this.active,
    required this.children,
    this.title,
    this.actions,
    super.key,
  });
  final String active;
  final String? title;
  final Widget? actions;
  final List<Widget> children;
  @override
  State<SuperFrame> createState() => _SuperFrameState();
}

class _SuperFrameState extends State<SuperFrame> {
  bool _menu = false;
  final _toggle = FocusNode(), _scroll = ScrollController();
  @override
  void dispose() {
    _toggle.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _close() {
    setState(() => _menu = false);
    _toggle.requestFocus();
  }

  Widget _nav(BuildContext context) => Wrap(
    spacing: 4,
    runSpacing: 4,
    children: [
      for (final (label, route) in _superLinks)
        Semantics(
          selected: widget.active == label,
          child: TextButton(
            key: Key('super-nav-$route'),
            onPressed: () {
              if (_menu) _close();
              context.go(route);
            },
            style: TextButton.styleFrom(
              minimumSize: const Size(48, 48),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              backgroundColor: widget.active == label
                  ? context.heritage.heritage
                  : Colors.transparent,
              foregroundColor: widget.active == label
                  ? Colors.white
                  : const Color(0xFF414844),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: HeritageText(
              label,
              style: TextStyle(
                fontSize: 12,
                height: 2,
                fontWeight: widget.active == label
                    ? FontWeight.w600
                    : FontWeight.w400,
              ),
            ),
          ),
        ),
    ],
  );
  Widget _header(BuildContext context, double gutter) => CallbackShortcuts(
    bindings: {
      const SingleActivator(LogicalKeyboardKey.escape): () {
        if (_menu) _close();
      },
    },
    child: Container(
      padding: EdgeInsets.symmetric(horizontal: gutter, vertical: 8),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFE5E8EE))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              InkWell(
                onTap: () => context.go('/'),
                child: Image.asset(
                  'assets/images/heritage-logo.png',
                  width: 32,
                  height: 32,
                  semanticLabel: localize(
                    context,
                    'Digital Heritage Ecosystem emblem',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HeritageText(
                      'Digital Heritage Ecosystem',
                      style: context.serif.copyWith(
                        fontSize: 13,
                        height: 20 / 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const HeritageText(
                      'Super Admin Workspace',
                      style: TextStyle(
                        fontSize: 10,
                        height: 2,
                        color: Color(0xFF414844),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                key: const Key('super-menu'),
                focusNode: _toggle,
                tooltip: localize(
                  context,
                  _menu ? 'Close Super Admin menu' : 'Open Super Admin menu',
                ),
                onPressed: () => setState(() => _menu = !_menu),
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                icon: ReferenceIcon(_menu ? 'x' : 'menu', size: 24),
              ),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              MediaAction(
                'Back to Citizen App',
                shrink: true,
                onPressed: () => context.go('/'),
              ),
              const AdminBadge('Sylhet Pilot'),
            ],
          ),
          if (_menu)
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: adminBlue,
                borderRadius: BorderRadius.circular(12),
              ),
              child: _nav(context),
            )
          else
            _nav(context),
        ],
      ),
    ),
  );
  @override
  Widget build(BuildContext context) => Title(
    title:
        '${localize(context, widget.title ?? widget.active)} | ${localize(context, 'Digital Heritage Ecosystem')}',
    color: context.heritage.heritage,
    child: PopScope(
      canPop: !_menu,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _menu) _close();
      },
      child: Scaffold(
        bottomNavigationBar: widget.actions == null
            ? null
            : SafeArea(
                top: false,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE5E8EE)),
                  ),
                  child: widget.actions,
                ),
              ),
        body: SafeArea(
          bottom: false,
          child: LayoutBuilder(
            builder: (context, c) {
              final gutter = MediaQuery.sizeOf(context).width >= 640
                  ? 20.0
                  : 12.0;
              // Oversized chrome and keyboard viewports scroll with the form instead
              // of consuming nearly all usable space. Controllers remain above here.
              final flow =
                  _menu ||
                  MediaQuery.textScalerOf(context).scale(1) > 1.3 ||
                  c.maxHeight < 650;
              final content = Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: spaced([
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: adminNoticeBlue,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 4),
                          child: ReferenceIcon(
                            'shield',
                            size: 16,
                            color: adminCoral,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text:
                                      '${localize(context, 'Access management not connected.')} ',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                TextSpan(
                                  text: localize(
                                    context,
                                    'People, requests and assignments shown below are illustrative examples.',
                                  ),
                                ),
                              ],
                            ),
                            style: const TextStyle(
                              fontSize: 12,
                              height: 2,
                              letterSpacing: 0,
                              fontWeight: FontWeight.w400,
                              color: Color(0xFF414844),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  ...widget.children,
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 16,
                    ),
                    child: HeritageText(
                      'Local prototype — no access or permissions are changed.',
                      textAlign: TextAlign.center,
                      style: context.mono.copyWith(
                        fontSize: 10,
                        height: 2.4,
                        color: const Color(0xFF414844),
                      ),
                    ),
                  ),
                  const RecordsFooter(),
                ], 20),
              );
              final scroll = SingleChildScrollView(
                key: const Key('super-scroll'),
                controller: _scroll,
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (flow) _header(context, gutter),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        gutter,
                        16,
                        gutter,
                        24 + MediaQuery.paddingOf(context).bottom,
                      ),
                      child: content,
                    ),
                  ],
                ),
              );
              return flow
                  ? scroll
                  : Column(
                      children: [
                        _header(context, gutter),
                        Expanded(child: scroll),
                      ],
                    );
            },
          ),
        ),
      ),
    ),
  );
}

class SuperPanel extends StatelessWidget {
  const SuperPanel({required this.children, this.gap = 12, super.key});
  final List<Widget> children;
  final double gap;
  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.all(MediaQuery.sizeOf(context).width >= 640 ? 20 : 16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: const Color(0xFFE5E8EE)),
      boxShadow: const [
        BoxShadow(
          color: Color(0x081B4332),
          blurRadius: 6,
          offset: Offset(0, 2),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: spaced(children, gap),
    ),
  );
}

class SuperDashboardScreen extends StatelessWidget {
  const SuperDashboardScreen({super.key});
  @override
  Widget build(BuildContext context) => SuperFrame(
    active: 'Dashboard',
    title: 'Super Admin Dashboard',
    children: [
      const ManagementTitle(
        'Super Admin Dashboard',
        superStyle: true,
        'সুপার অ্যাডমিন ড্যাশবোর্ড',
        copy:
            'Review administrator access requests and preview geographic scope and permissions.',
      ),
      ManagementSection(
        'Access Overview',
        compact: true,
        children: [
          LayoutBuilder(
            builder: (context, c) {
              final columns = MediaQuery.textScalerOf(context).scale(1) > 1.3
                  ? 1
                  : 2;
              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final metric in [
                    'Access Requests',
                    'Administrators',
                    'Scope Assignments',
                    'Suspended Access',
                  ])
                    SizedBox(
                      width: (c.maxWidth - (columns - 1) * 10) / columns,
                      child: SuperPanel(
                        gap: 8,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: AdminCopy(metric)),
                              ReferenceIcon(
                                switch (metric) {
                                  'Access Requests' => 'archive',
                                  'Administrators' => 'shield',
                                  'Scope Assignments' => 'location',
                                  _ => 'lock',
                                },
                                size: 16,
                                color: const Color(0xFF717973),
                              ),
                            ],
                          ),
                          Semantics(
                            label: localize(context, 'Count unavailable'),
                            child: Text(
                              '—',
                              style: context.mono.copyWith(
                                fontSize: 24,
                                height: 4 / 3,
                              ),
                            ),
                          ),
                          const AdminCopy('Not connected', color: adminCoral),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
      ManagementSection(
        'Workspace Tools',
        compact: true,
        children: [
          for (final (title, copy, action, route) in [
            (
              'Admin Access Requests',
              'Browse illustrative applications and preview access decisions.',
              'Open Requests',
              '/super-admin/requests',
            ),
            (
              'Administrators',
              'Inspect example administrators and preview scope or permission changes.',
              'Open Administrators',
              '/super-admin/administrators',
            ),
          ])
            SuperPanel(
              children: [
                AdminHeading(title),
                HeritageText(
                  copy,
                  style: const TextStyle(fontSize: 14, height: 2),
                ),
                MediaAction(
                  action,
                  icon: 'arrow-right',
                  background: adminCoral,
                  foreground: Colors.white,
                  center: true,
                  onPressed: () => context.push(route),
                ),
              ],
            ),
        ],
      ),
      SuperPanel(
        children: [
          const AdminHeading('Access Principles'),
          for (final principle in [
            'An access request does not grant administrator access.',
            'Geographic scope and permissions are separate choices.',
            'Contribution review, verification and publication are separate responsibilities.',
            'Preview confirmation does not change a real account.',
          ])
            ManagementNotice(principle, color: adminBlue, icon: 'shield'),
        ],
      ),
    ],
  );
}

class SuperIdentity extends StatelessWidget {
  const SuperIdentity(this.entry, {this.detail = false, super.key});
  final AccessExample entry;
  final bool detail;
  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ExcludeSemantics(
        child: Container(
          width: 48,
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: detail ? context.heritage.heritage : adminBlueStrong,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            entry.id.split('-').last.toUpperCase(),
            style: context.serif.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: detail ? Colors.white : context.heritage.heritage,
            ),
          ),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: spaced([
            if (detail)
              HeritageText(
                entry.name,
                style: const TextStyle(
                  fontSize: 14,
                  height: 2,
                  fontWeight: FontWeight.w600,
                ),
              )
            else
              AdminHeading(entry.name),
            if (!entry.administrator || detail)
              AdminCopy(
                entry.administrator ? 'Role: Administrator' : entry.background,
              ),
            if (!detail)
              AdminBadge(
                entry.administrator
                    ? 'Illustrative administrator'
                    : 'Illustrative request',
              ),
          ], 4),
        ),
      ),
    ],
  );
}

class AccessDirectoryScreen extends StatefulWidget {
  const AccessDirectoryScreen({required this.administrator, super.key});
  final bool administrator;
  @override
  State<AccessDirectoryScreen> createState() => _AccessDirectoryScreenState();
}

class _AccessDirectoryScreenState extends State<AccessDirectoryScreen> {
  final _search = TextEditingController();
  String _district = 'All';
  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() => setState(() {
    _search.clear();
    _district = 'All';
  });
  @override
  Widget build(BuildContext context) => ManagementGate(
    builder: (context, catalog) {
      final admin = widget.administrator;
      final entries = catalog.examples.filterAccess(
        admin,
        _search.text,
        _district,
      );
      return SuperFrame(
        active: admin ? 'Administrators' : 'Admin Access Requests',
        children: [
          ManagementTitle(
            admin ? 'Administrators' : 'Admin Access Requests',
            superStyle: true,
            admin ? 'প্রশাসক তালিকা' : 'অ্যাডমিন প্রবেশাধিকারের আবেদন',
            copy: admin
                ? 'Browse illustrative administrators and inspect example access settings.'
                : 'Explore example applications before access management is connected.',
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: spaced([
              ManagementSearch(
                admin
                    ? 'Search example administrators'
                    : 'Search example requests',
                controller: _search,
                id: 'access-search',
                onChanged: (_) => setState(() {}),
              ),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final district in [
                    'All',
                    ...catalog.examples.pilotAreas.keys,
                  ])
                    ManagementChip(
                      district,
                      key: Key('access-filter-$district'),
                      selected: _district == district,
                      onPressed: () => setState(() => _district = district),
                    ),
                  RecordButton(
                    'Clear Filters',
                    key: const Key('access-clear'),
                    plain: true,
                    onPressed: _clear,
                  ),
                ],
              ),
              Semantics(
                liveRegion: true,
                child: RecordMeta(
                  '${entries.length} illustrative ${admin ? 'administrators' : 'requests'}',
                  uppercase: false,
                ),
              ),
            ], 12),
          ),
          for (final entry in entries)
            SuperPanel(
              key: Key('access-card-${entry.id}'),
              children: [
                SuperIdentity(entry),
                ManagementValues({
                  if (admin) 'Example access status': entry.access,
                  admin ? 'Example Scope' : 'Requested Scope': entry.scope,
                }),
                if (!admin) ManagementValues({'Motivation': entry.motivation}),
                MediaAction(
                  admin ? 'Open Administrator Preview' : 'Open Request Preview',
                  key: Key('access-open-${entry.id}'),
                  icon: 'eye',
                  background: context.heritage.heritage,
                  foreground: Colors.white,
                  center: true,
                  semanticLabel:
                      '${admin ? 'Open Administrator Preview' : 'Open Request Preview'}: ${entry.name}',
                  onPressed: () => context.push(entry.route),
                ),
              ],
            ),
          if (entries.isEmpty)
            SuperPanel(
              children: [
                AdminHeading(
                  admin
                      ? 'No matching example administrators.'
                      : 'No matching example requests.',
                ),
                const AdminCopy(
                  'No illustrative examples match these filters. This is not a live directory.',
                ),
                RecordButton('Clear Filters', primary: true, onPressed: _clear),
              ],
            ),
        ],
      );
    },
  );
}

class SuperDetailScreen extends StatefulWidget {
  const SuperDetailScreen({
    required this.administrator,
    required this.exampleId,
    super.key,
  });
  final bool administrator;
  final String exampleId;
  @override
  State<SuperDetailScreen> createState() => _SuperDetailScreenState();
}

class _SuperDetailScreenState extends State<SuperDetailScreen> {
  final _notes = TextEditingController();
  final _proposalKey = GlobalKey();
  AccessFields? _fields;
  Map<String, String> _errors = {};
  String _feedback = '';
  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  void _update(AccessFields fields) => setState(() {
    _fields = fields;
    _errors = {};
    _feedback = '';
  });
  @override
  Widget build(BuildContext context) => ManagementGate(
    builder: (context, catalog) {
      final admin = widget.administrator;
      final examples = catalog.examples;
      final entry = (admin ? examples.administrators : examples.requests)
          .where((e) => e.id == widget.exampleId)
          .firstOrNull;
      final back = admin
          ? '/super-admin/administrators'
          : '/super-admin/requests';
      if (entry == null) {
        return SuperFrame(
          active: admin ? 'Administrators' : 'Admin Access Requests',
          children: [
            ManagementTitle(
              admin
                  ? 'Example administrator not found'
                  : 'Example request not found',
              'উদাহরণ পাওয়া যায়নি',
              copy: 'This URL does not identify an illustrative example.',
            ),
            managementBack(
              context,
              admin ? 'Back to Administrators' : 'Back to Requests',
              back,
            ),
          ],
        );
      }
      final fields = _fields ??= admin
          ? AccessFields.baseline(entry)
          : AccessFields();
      return SuperFrame(
        active: admin ? 'Administrators' : 'Admin Access Requests',
        title: admin ? 'Administrator Detail' : 'Admin Request Detail',
        actions: _actions(entry, fields, examples, admin),
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              managementBack(
                context,
                admin ? 'Back to Administrators' : 'Back to Requests',
                back,
              ),
              AdminBadge(
                admin ? 'Illustrative administrator' : 'Illustrative request',
              ),
            ],
          ),
          ManagementTitle(
            admin ? 'Administrator Detail' : 'Admin Request Detail',
            superStyle: true,
            admin ? 'প্রশাসকের বিবরণ' : 'অ্যাডমিন আবেদনের বিবরণ',
          ),
          SuperPanel(
            children: [
              AdminHeading(
                admin ? 'Example Access Baseline' : 'Applicant Information',
              ),
              SuperIdentity(entry, detail: true),
              if (admin)
                ManagementValues({
                  'Example access status': entry.access,
                  'Example scope': entry.scope,
                  'Example permissions': entry.permissions.join('\n'),
                })
              else
                ManagementValues({
                  'Experience': 'Not provided in this example',
                  'Motivation': entry.motivation,
                }),
              if (admin)
                const AdminCopy(
                  'These settings describe an illustrative example, not a real account.',
                ),
            ],
          ),
          if (!admin)
            SuperPanel(
              children: [
                const AdminHeading('Requested Geographic Scope'),
                ManagementNotice(entry.scope, color: adminBlue),
                const AdminCopy('Requested scope is not assigned access.'),
              ],
            ),
          if (_feedback.isNotEmpty)
            Semantics(liveRegion: true, child: ManagementNotice(_feedback)),
          Column(
            key: _proposalKey,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: spaced([
              if (!admin)
                SuperPanel(
                  children: [
                    const AdminHeading('Proposed Decision'),
                    const AdminCopy(
                      'Choose a decision for this local preview. No application is processed.',
                    ),
                    for (final decision in ['approve', 'reject'])
                      ManagementChoice(
                        decision == 'approve'
                            ? 'Approve access'
                            : 'Reject request',
                        compact: true,
                        key: Key('access-decision-$decision'),
                        selected: fields.decision == decision,
                        onChanged: () =>
                            _update(fields.copyWith(decision: decision)),
                      ),
                    if (_errors['decision'] != null)
                      managementError(_errors['decision']!),
                  ],
                ),
              if (admin || fields.decision == 'approve') ...[
                SuperPanel(
                  children: [
                    const AdminHeading('Proposed Geographic Scope'),
                    const AdminCopy(
                      'Only selected pilot locations are available. Requested scope is never assumed.',
                    ),
                    const ManagementValues({
                      'Division (read-only)': 'Sylhet Division',
                    }),
                    _scopeField(
                      'District',
                      'access-district',
                      fields.district,
                      examples.pilotAreas.keys.toList(),
                      (v) => _update(fields.changeDistrict(v, examples)),
                      error: _errors['district'],
                    ),
                    _scopeField(
                      'Upazila',
                      'access-upazila',
                      fields.upazila,
                      examples.pilotAreas[fields.district] ?? [],
                      (v) => _update(fields.copyWith(upazila: v)),
                      error: _errors['upazila'],
                    ),
                    const AdminCopy(
                      'Changing district clears an incompatible upazila.',
                    ),
                  ],
                ),
                SuperPanel(
                  children: [
                    const AdminHeading('Proposed Permissions'),
                    for (final (i, permission) in examples.permissions.indexed)
                      ManagementChoice(
                        permission,
                        key: Key('access-permission-$i'),
                        compact: true,
                        checkbox: true,
                        selected: fields.permissions.contains(permission),
                        onChanged: () {
                          final selected = fields.permissions.toSet();
                          if (!selected.add(permission)) {
                            selected.remove(permission);
                          }
                          _update(
                            fields.copyWith(permissions: selected.toList()),
                          );
                        },
                      ),
                    const AdminCopy(
                      'These are illustrative permission choices, not a connected authorization policy. No permissions are automatically enabled.',
                    ),
                  ],
                ),
              ],
              if (admin)
                SuperPanel(
                  children: [
                    const AdminHeading('Proposed Access Status'),
                    managementActions([
                      for (final access in ['Active', 'Suspended'])
                        ManagementChoice(
                          access,
                          compact: true,
                          key: Key('access-status-$access'),
                          selected: fields.access == access,
                          onChanged: () =>
                              _update(fields.copyWith(access: access)),
                        ),
                    ]),
                    const AdminCopy(
                      'Suspending this preview does not affect a real account.',
                    ),
                  ],
                ),
              SuperPanel(
                children: [
                  AdminHeading(admin ? 'Change Notes' : 'Review Notes'),
                  ManagementField(
                    admin
                        ? 'Change Notes (optional)'
                        : 'Review Notes (optional)',
                    controller: _notes,
                    id: 'access-notes',
                    lines: 4,
                  ),
                ],
              ),
            ], 20),
          ),
        ],
      );
    },
  );
  Widget _actions(
    AccessExample entry,
    AccessFields fields,
    AdminExamples examples,
    bool admin,
  ) => managementActions([
    RecordButton(
      admin ? 'Cancel Changes' : 'Cancel Preview',
      key: const Key('access-cancel'),
      onPressed: () => setState(() {
        _fields = admin ? AccessFields.baseline(entry) : AccessFields();
        _notes.clear();
        _errors = {};
        _feedback = 'Preview cancelled. No access or permissions were changed.';
      }),
    ),
    RecordButton(
      admin ? 'Preview Changes' : 'Preview Decision',
      key: const Key('access-preview'),
      primary: true,
      onPressed: () {
        FocusManager.instance.primaryFocus?.unfocus();
        final proposal = fields.copyWith(notes: _notes.text);
        final errors = proposal.errors(examples, administrator: admin);
        setState(() {
          _errors = errors;
          _feedback = '';
        });
        if (errors.isNotEmpty) {
          managementReveal(_proposalKey);
          return;
        }
        if (admin && proposal.changes(entry, examples).isEmpty) {
          setState(() => _feedback = 'No changes to preview.');
          return;
        }
        managementSheet<void>(
          context,
          AccessSummarySheet(preview: AccessPreview(entry, proposal, examples)),
        );
      },
    ),
  ]);

  Widget _scopeField(
    String label,
    String id,
    String value,
    List<String> choices,
    ValueChanged<String> onChanged, {
    String? error,
  }) => Column(
    key: Key(id),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AdminCopy(label, bold: true),
      const SizedBox(height: 4),
      DropdownButtonFormField<String>(
        key: ValueKey('$id-$value-${choices.join()}'),
        initialValue: choices.contains(value) ? value : '',
        isExpanded: true,
        items: [
          DropdownMenuItem(
            value: '',
            child: HeritageText(
              label == 'District' ? 'Choose a district' : 'Choose an upazila',
            ),
          ),
          for (final choice in choices)
            DropdownMenuItem(value: choice, child: HeritageText(choice)),
        ],
        onChanged: choices.isEmpty ? null : (v) => onChanged(v ?? ''),
        style: TextStyle(
          fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
          fontFamilyFallback: const ['NotoSerifBengali'],
          fontSize: 14,
          color: context.heritage.ink,
        ),
        decoration: InputDecoration(
          filled: true,
          fillColor: adminBlue,
          contentPadding: const EdgeInsets.all(12),
          errorText: error == null ? null : localize(context, error),
          errorMaxLines: 4,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          constraints: const BoxConstraints(minHeight: 48),
        ),
      ),
    ],
  );
}

class AccessSummarySheet extends StatefulWidget {
  const AccessSummarySheet({required this.preview, super.key});
  final AccessPreview preview;
  @override
  State<AccessSummarySheet> createState() => _AccessSummarySheetState();
}

class _AccessSummarySheetState extends State<AccessSummarySheet> {
  bool _completed = false;
  @override
  Widget build(BuildContext context) {
    final p = widget.preview;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: spaced([
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: AdminHeading(
                _completed
                    ? 'Local preview completed.'
                    : p.entry.administrator
                    ? 'Changes Preview Summary'
                    : 'Decision Preview Summary',
              ),
            ),
            IconButton(
              key: const Key('access-sheet-close'),
              tooltip: localize(context, 'Close access preview'),
              onPressed: () => Navigator.of(context).pop(),
              icon: const ReferenceIcon('x'),
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            ),
          ],
        ),
        const ManagementNotice(
          'Local preview only. Nothing is sent to a server or saved as an access assignment.',
        ),
        AdminCopy(p.entry.name, bold: true),
        if (p.entry.administrator) ...[
          ManagementChanges(p.changes),
          if (p.changes.any((c) => c.field == 'Permissions'))
            ManagementValues({
              'Added': p.added.isEmpty ? 'None' : p.added.join('\n'),
              'Removed': p.removed.isEmpty ? 'None' : p.removed.join('\n'),
            }),
        ] else
          ManagementValues({
            'Proposed decision': p.fields.decision == 'approve'
                ? 'Approve access'
                : 'Reject request',
            if (p.fields.decision == 'approve')
              'Proposed scope': scopeLabel(p.fields.district, p.fields.upazila),
            if (p.fields.decision == 'approve')
              'Proposed permissions': p.fields.permissions.isEmpty
                  ? 'None selected'
                  : p.fields.permissions.join('\n'),
          }),
        ManagementValues(
          {
            p.entry.administrator ? 'Change Notes' : 'Review Notes':
                p.fields.notes.isEmpty ? 'No notes provided.' : p.fields.notes,
          },
          literalKeys: p.fields.notes.isEmpty
              ? {}
              : {p.entry.administrator ? 'Change Notes' : 'Review Notes'},
        ),
        if (_completed)
          Semantics(
            liveRegion: true,
            child: ManagementNotice(
              p.entry.administrator
                  ? 'No administrator scope, permissions or access status was changed.'
                  : 'No request was processed and no administrator access was granted or removed.',
              color: const Color(0xFFC1ECD4),
            ),
          ),
        managementActions([
          RecordButton(
            'Edit Preview',
            key: const Key('access-sheet-edit'),
            onPressed: () => Navigator.of(context).pop(),
          ),
          RecordButton(
            _completed ? 'Close Preview' : 'Confirm Local Preview',
            key: const Key('access-confirm'),
            green: true,
            onPressed: () {
              if (_completed) {
                Navigator.of(context).pop();
              } else {
                setState(() => _completed = true);
              }
            },
          ),
        ]),
      ], 16),
    );
  }
}
