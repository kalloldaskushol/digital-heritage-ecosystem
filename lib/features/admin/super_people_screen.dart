import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/account_repository.dart';
import '../../data/contribution_repository.dart';
import '../../data/pilot_location_repository.dart';
import '../../data/super_admin_repository.dart';
import '../../l10n/heritage_localizations.dart';
import '../../l10n/generated/app_localizations.dart';
import '../workspace/home_area_picker.dart';
import 'admin_widgets.dart';
import 'super_admin_access.dart';
import 'super_admin_routes.dart';

class SuperPeopleScreen extends ConsumerStatefulWidget {
  const SuperPeopleScreen({super.key});
  @override
  ConsumerState<SuperPeopleScreen> createState() => _SuperPeopleScreenState();
}

class _SuperPeopleScreenState extends ConsumerState<SuperPeopleScreen> {
  bool _locked = false;
  String? _actor;
  @override
  Widget build(BuildContext context) {
    final actor = ref.watch(accountIdentityProvider).asData?.value;
    final actorKey = actor == null ? null : '${actor.id}:${actor.role}';
    if (_actor != actorKey) {
      _actor = actorKey;
      _locked = false;
    }
    final selected = GoRouterState.of(context).uri.queryParameters['person'];
    return SuperAdminAccess(
      active: 'People & Admin Access',
      selection: selected,
      navigationEnabled: !_locked,
      builder: (actor) => _People(
        actor: actor,
        selected: selected,
        onLock: (value) {
          if (mounted && _locked != value) setState(() => _locked = value);
        },
      ),
    );
  }
}

class _People extends ConsumerStatefulWidget {
  const _People({
    required this.actor,
    required this.selected,
    required this.onLock,
  });
  final AccountIdentity actor;
  final String? selected;
  final ValueChanged<bool> onLock;
  @override
  ConsumerState<_People> createState() => _PeopleState();
}

class _PeopleState extends ConsumerState<_People> {
  late final _repository = ref.read(superAdminRepositoryProvider(widget.actor));
  final _search = TextEditingController();
  final _cursors = <String?>[null];
  Future<SuperPeoplePage>? _page;
  String _homeMode = 'any';
  String _appliedSearch = '';
  String? _home;
  bool _locked = false;
  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _load() {
    _page = _homeMode == 'area' && _home == null
        ? null
        : _repository.people(
            search: _appliedSearch,
            home: _homeMode == 'area' ? _home : null,
            areaNotSet: _homeMode == 'unset',
            after: _cursors.last,
          );
    // A fast denied RPC can finish before the next frame attaches its builder.
    // Observe it now; the original future still reports the error in the UI.
    _page?.ignore();
  }

  void _apply() => setState(() {
    _appliedSearch = _search.text.trim();
    _cursors
      ..clear()
      ..add(null);
    _load();
  });
  void _directory() => context.go('/super-admin/people');
  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_locked && widget.selected == null,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop && !_locked) _directory();
    },
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Offstage(
          offstage: widget.selected != null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AdminPanel(
                children: [
                  TextField(
                    key: const Key('super-people-search'),
                    controller: _search,
                    maxLength: 200,
                    decoration: InputDecoration(
                      labelText: localize(context, 'Search by name or email'),
                    ),
                    onSubmitted: (_) => _apply(),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    key: const Key('super-home-filter'),
                    initialValue: _homeMode,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: localize(context, 'Home-area filter'),
                    ),
                    items: [
                      for (final option in [
                        ('any', 'All home areas'),
                        ('unset', 'Area not set'),
                        ('area', 'Choose home Upazila'),
                      ])
                        DropdownMenuItem(
                          value: option.$1,
                          child: HeritageText(option.$2),
                        ),
                    ],
                    onChanged: (value) {
                      setState(() => _homeMode = value!);
                      _apply();
                    },
                  ),
                  if (_homeMode == 'area')
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: HomeAreaPicker(
                        value: _home,
                        onChanged: (id) {
                          _home = id;
                          _apply();
                        },
                      ),
                    ),
                  const SizedBox(height: 12),
                  AdminButton(
                    'Search people',
                    buttonKey: const Key('super-search-apply'),
                    primary: true,
                    onPressed: _apply,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (_page == null)
                const AdminFeedback(
                  'Choose a home Upazila to apply this filter.',
                )
              else
                FutureBuilder<SuperPeoplePage>(
                  future: _page,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState != ConnectionState.done) {
                      return const AdminFeedback('Loading registered people…');
                    }
                    if (snapshot.hasError) {
                      return AdminPanel(
                        children: [
                          AdminFeedback(superFeedback(snapshot.error!)),
                          AdminButton(
                            'Try again',
                            onPressed: () => setState(_load),
                          ),
                        ],
                      );
                    }
                    final page = snapshot.data!;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (page.people.isEmpty)
                          const AdminPanel(
                            children: [
                              AdminCopy(
                                'No registered people match these filters.',
                              ),
                            ],
                          ),
                        for (final person in page.people) ...[
                          AdminPanel(
                            children: [
                              Text(
                                person.name.isEmpty
                                    ? person.email
                                    : person.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(person.email),
                              const SizedBox(height: 8),
                              Text(
                                person.role == 'ADMIN'
                                    ? AppLocalizations.of(
                                        context,
                                      ).superAdminRole
                                    : AppLocalizations.of(
                                        context,
                                      ).superCitizenRole,
                              ),
                              const AdminCopy('Home Upazila', bold: true),
                              _homeLabel(context, person),
                              const AdminCopy(
                                'Assigned Admin areas',
                                bold: true,
                              ),
                              if (person.grants.isEmpty)
                                const HeritageText('No Admin areas assigned'),
                              for (final grant in person.grants)
                                Text(
                                  _areaName(
                                    context,
                                    person.assignedLocations.firstWhere(
                                      (a) => a.id == grant.locationId,
                                    ),
                                  ),
                                ),
                              const SizedBox(height: 12),
                              AdminButton(
                                'Select person',
                                primary: true,
                                buttonKey: Key('super-select-${person.id}'),
                                onPressed: () =>
                                    context.go(superPersonPath(person.id)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                        ],
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            AdminButton(
                              'Previous',
                              buttonKey: const Key('super-people-previous'),
                              onPressed: _cursors.length == 1
                                  ? null
                                  : () => setState(() {
                                      _cursors.removeLast();
                                      _load();
                                    }),
                            ),
                            AdminButton(
                              'Next',
                              buttonKey: const Key('super-people-next'),
                              onPressed: page.nextCursor == null
                                  ? null
                                  : () => setState(() {
                                      _cursors.add(page.nextCursor);
                                      _load();
                                    }),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
            ],
          ),
        ),
        if (widget.selected != null)
          _PersonEditor(
            key: ValueKey(widget.selected),
            id: widget.selected!,
            actor: widget.actor,
            onClose: _directory,
            onSaved: () => setState(_load),
            onLock: (value) {
              _locked = value;
              widget.onLock(value);
            },
          ),
      ],
    ),
  );
}

String _areaName(BuildContext context, SuperArea area) =>
    Localizations.localeOf(context).languageCode == 'bn'
    ? area.nameBn
    : area.nameEn;
Widget _homeLabel(BuildContext context, SuperPerson person) =>
    person.home == null
    ? const HeritageText('Area not set')
    : Text(
        Localizations.localeOf(context).languageCode == 'bn'
            ? person.home!.location.nameBn
            : person.home!.location.nameEn,
      );
String _permissionLabel(String value) => switch (value) {
  'contributions.review' => 'Review submissions',
  'records.maintain' => 'Maintain heritage records',
  _ => value,
};

class _PersonEditor extends ConsumerStatefulWidget {
  const _PersonEditor({
    required this.id,
    required this.actor,
    required this.onClose,
    required this.onSaved,
    required this.onLock,
    super.key,
  });
  final String id;
  final AccountIdentity actor;
  final VoidCallback onClose, onSaved;
  final ValueChanged<bool> onLock;
  @override
  ConsumerState<_PersonEditor> createState() => _PersonEditorState();
}

class _PersonEditorState extends ConsumerState<_PersonEditor> {
  late final _repository = ref.read(superAdminRepositoryProvider(widget.actor));
  late final _mutation = AdminAssignmentMutation(_repository);
  final _reason = TextEditingController();
  final _areaField = GlobalKey<FormFieldState<String>>();
  final _permissions = <String>{};
  SuperPerson? _person;
  String? _area, _error, _feedback;
  String _status = 'ACTIVE';
  bool _loading = true,
      _busy = false,
      _validation = false,
      _conflict = false,
      _dialogOpen = false,
      _lastLock = false;
  int _request = 0;
  ModalRoute<dynamic>? _dialogRoute;
  bool get _frozen => _busy || _mutation.uncertain || _dialogOpen;
  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _reason.dispose();
    final route = _dialogRoute;
    if (route != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (route.isActive) route.navigator?.removeRoute(route);
      });
    }
    super.dispose();
  }

  Future<void> _load() async {
    final ticket = ++_request;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final person = await _repository.person(widget.id);
      if (mounted && ticket == _request) {
        setState(() {
          _person = person;
          _conflict = false;
        });
      }
    } on Object catch (error) {
      if (mounted && ticket == _request) {
        setState(() => _error = superFeedback(error));
      }
    } finally {
      if (mounted && ticket == _request) setState(() => _loading = false);
    }
  }

  String _selectedAreaName() {
    final enabled =
        ref.read(enabledPilotLocationsProvider).asData?.value ??
        <PilotLocation>[];
    final bn = Localizations.localeOf(context).languageCode == 'bn';
    for (final row in enabled) {
      if (row.id == _area) return bn ? row.nameBn : row.nameEn;
      if (row.district?.id == _area) {
        return bn ? row.district!.nameBn : row.district!.nameEn;
      }
    }
    final saved = _person!.assignedLocations
        .where((a) => a.id == _area)
        .firstOrNull;
    return saved == null ? _area ?? '' : _areaName(context, saved);
  }

  Future<void> _confirm() async {
    if (_frozen || _conflict || _person == null || !_person!.eligible) return;
    final command = AdminAssignment(
      target: widget.id,
      location: _area ?? '',
      permissions: _permissions.toList()..sort(),
      status: _status,
      version: _person!.version,
      reason: _reason.text.trim(),
    );
    final existing = _person!.grants
        .where((g) => g.locationId == _area)
        .firstOrNull;
    try {
      if (_areaField.currentState?.validate() != true) {
        throw const ContributionFailure('INVALID_INPUT');
      }
      command.validate();
      if (_status == 'SUSPENDED' && existing == null) {
        throw const ContributionFailure('INVALID_INPUT');
      }
      if (existing != null && !existing.supported) {
        throw const ContributionFailure('INVALID_TRANSITION');
      }
    } on Object catch (error) {
      setState(() {
        _validation = true;
        _feedback = superFeedback(error);
      });
      _areaField.currentState?.validate();
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _dialogOpen = true);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        _dialogRoute = ModalRoute.of(context);
        return Consumer(
          builder: (context, ref, _) {
            final actor = ref.watch(accountIdentityProvider).asData?.value;
            if (actor?.id != widget.actor.id ||
                actor?.role != 'SUPER_ADMIN' ||
                ref.read(contributionGatewayProvider)?.userId !=
                    widget.actor.id) {
              return const SizedBox.shrink();
            }
            return AlertDialog(
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const AdminHeading('Confirm Admin access change'),
                    const SizedBox(height: 16),
                    Text(_person!.name),
                    Text(_person!.email),
                    const SizedBox(height: 12),
                    const AdminCopy('Assigned Admin area', bold: true),
                    Text(_selectedAreaName()),
                    for (final permission in command.permissions)
                      HeritageText(_permissionLabel(permission)),
                    HeritageText(
                      command.status == 'ACTIVE' ? 'Active' : 'Suspended',
                    ),
                    const AdminCopy('Reason', bold: true),
                    Text(command.reason),
                    const SizedBox(height: 12),
                    const AdminCopy(
                      'Home area will not change. This changes Admin access and creates an audit entry.',
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const HeritageText('Keep editing'),
                        ),
                        FilledButton(
                          key: const Key('super-confirm-access'),
                          onPressed: () => Navigator.pop(context, true),
                          child: const HeritageText('Confirm access change'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
    if (!mounted) return;
    setState(() => _dialogOpen = false);
    _dialogRoute = null;
    if (confirmed == true) await _save(command);
  }

  Future<void> _save([AdminAssignment? command]) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _feedback = null;
    });
    try {
      if (command == null) {
        await _mutation.retry();
      } else {
        await _mutation.send(command);
      }
      if (!mounted) return;
      _reason.clear();
      _validation = false;
      setState(() => _feedback = 'Admin access change saved and audited.');
      await _load();
      if (mounted) widget.onSaved();
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _feedback = superFeedback(error);
          if (error is ContributionFailure &&
              error.code == 'VERSION_CONFLICT') {
            _conflict = true;
          }
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_lastLock != _frozen) {
      _lastLock = _frozen;
      final locked = _frozen;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onLock(locked);
      });
    }
    final person = _person;
    final existing = person?.grants
        .where((g) => g.locationId == _area)
        .firstOrNull;
    final unsupported = existing != null && !existing.supported;
    final editable = !_frozen && person?.eligible == true;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AdminButton(
          'Back to People',
          buttonKey: const Key('super-people-back'),
          onPressed: _frozen ? null : widget.onClose,
        ),
        const SizedBox(height: 16),
        if (_feedback != null) AdminFeedback(_feedback!),
        if (_mutation.uncertain)
          AdminButton(
            'Retry same access change',
            onPressed: _busy ? null : () => _save(),
          ),
        if (_loading)
          const AdminFeedback('Loading selected person…')
        else if (_error != null)
          AdminPanel(
            children: [
              AdminFeedback(_error!),
              AdminButton('Try again', onPressed: _frozen ? null : _load),
            ],
          )
        else if (person != null) ...[
          AdminPanel(
            children: [
              Text(
                person.name,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              Text(person.email),
              Text(
                person.role == 'ADMIN'
                    ? AppLocalizations.of(context).superAdminRole
                    : AppLocalizations.of(context).superCitizenRole,
              ),
              const SizedBox(height: 12),
              const AdminCopy('Home Upazila', bold: true),
              _homeLabel(context, person),
              const AdminCopy(
                'Home areas and Admin assignments are independent.',
              ),
              if (!person.eligible)
                const AdminFeedback(
                  'This account is not eligible for Admin assignment.',
                ),
              const SizedBox(height: 12),
              const AdminCopy('Assigned Admin areas', bold: true),
              if (person.grants.isEmpty)
                const HeritageText('No Admin areas assigned'),
              for (final grant in person.grants) ...[
                const SizedBox(height: 12),
                Text(
                  _areaName(
                    context,
                    person.assignedLocations.firstWhere(
                      (a) => a.id == grant.locationId,
                    ),
                  ),
                ),
                HeritageText(grant.status == 'ACTIVE' ? 'Active' : 'Suspended'),
                for (final permission in grant.permissions)
                  HeritageText(_permissionLabel(permission)),
                AdminButton(
                  'Edit this assignment',
                  buttonKey: Key('super-edit-grant-${grant.id}'),
                  onPressed: !editable
                      ? null
                      : () => setState(() {
                          _area = grant.locationId;
                          _permissions
                            ..clear()
                            ..addAll(
                              grant.permissions.where(
                                assignablePermissions.contains,
                              ),
                            );
                          _status = grant.status;
                        }),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),
          AdminPanel(
            title: 'Choose Admin access explicitly',
            children: [
              const AdminCopy(
                'Choose an assignment area and permissions. A home Upazila never grants Admin access.',
              ),
              const SizedBox(height: 16),
              HomeAreaPicker(
                value: _area,
                allowDistrictSelection: true,
                fieldKey: _areaField,
                enabled: editable,
                requiredMessage: localize(
                  context,
                  'Choose an assignment area.',
                ),
                onChanged: (id) => setState(() => _area = id),
              ),
              for (final permission in assignablePermissions)
                Material(
                  color: Colors.transparent,
                  child: CheckboxListTile(
                    key: Key('super-permission-$permission'),
                    contentPadding: EdgeInsets.zero,
                    title: HeritageText(_permissionLabel(permission)),
                    value: _permissions.contains(permission),
                    onChanged: !editable
                        ? null
                        : (value) => setState(() {
                            if (value == true) {
                              _permissions.add(permission);
                            } else {
                              _permissions.remove(permission);
                            }
                          }),
                  ),
                ),
              if (_validation && _permissions.isEmpty)
                const AdminFeedback('Choose at least one permission.'),
              DropdownButtonFormField<String>(
                key: ValueKey('super-grant-status-$_area-$_status'),
                initialValue: _status,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: localize(context, 'Assignment status'),
                ),
                items: [
                  for (final status in [
                    ('ACTIVE', 'Active'),
                    ('SUSPENDED', 'Suspended'),
                  ])
                    DropdownMenuItem(
                      value: status.$1,
                      child: HeritageText(status.$2),
                    ),
                ],
                onChanged: !editable
                    ? null
                    : (value) => setState(() => _status = value!),
              ),
              const SizedBox(height: 16),
              TextField(
                key: const Key('super-assignment-reason'),
                controller: _reason,
                enabled: editable,
                minLines: 3,
                maxLines: 6,
                maxLength: 2000,
                decoration: InputDecoration(
                  labelText: localize(context, 'Reason'),
                  errorText: _validation && _reason.text.trim().isEmpty
                      ? localize(context, 'Required')
                      : null,
                ),
              ),
              if (unsupported)
                const AdminFeedback(
                  'This assignment has unsupported existing permissions. They will not be silently removed.',
                ),
              if (_conflict)
                const AdminFeedback(
                  'Access changed elsewhere. Reload the person and review your choices again. Your proposed choices are retained.',
                ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  AdminButton(
                    'Reload person',
                    onPressed: _frozen ? null : _load,
                  ),
                  AdminButton(
                    'Review access change',
                    buttonKey: const Key('super-review-access'),
                    primary: true,
                    onPressed: !editable || unsupported || _conflict
                        ? null
                        : _confirm,
                  ),
                ],
              ),
            ],
          ),
        ],
      ],
    );
  }
}
