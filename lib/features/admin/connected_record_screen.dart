import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/account_repository.dart';
import '../../data/connected_record_repository.dart';
import '../../data/contribution_repository.dart';
import '../../l10n/heritage_localizations.dart';
import 'admin_widgets.dart';
import 'connected_record_widgets.dart';
import 'connected_review_widgets.dart' show ReviewLiteral;

class ConnectedRecordScreen extends StatelessWidget {
  const ConnectedRecordScreen({
    required this.id,
    this.editing = false,
    this.version,
    this.invalidVersion = false,
    this.embedded = false,
    this.onSaved,
    this.onClose,
    this.onNavigationLockChanged,
    this.onActionsChanged,
    super.key,
  });
  final String id;
  final bool editing, invalidVersion;
  final bool embedded;
  final VoidCallback? onSaved, onClose;
  final ValueChanged<bool>? onNavigationLockChanged;
  final ValueChanged<Widget?>? onActionsChanged;
  final int? version;
  @override
  Widget build(BuildContext context) => AccountRecordAccess(
    next: GoRouterState.of(context).uri.toString(),
    fallbackFrame: (child) => ConnectedRecordLayout(
      editing: editing,
      embedded: embedded,
      children: [child],
    ),
    builder: (actor) => _RecordBody(
      key: ValueKey('$id:$editing:$version:$invalidVersion'),
      actor: actor,
      id: id,
      editing: editing,
      version: version,
      invalidVersion: invalidVersion,
      embedded: embedded,
      onSaved: onSaved,
      onClose: onClose,
      onNavigationLockChanged: onNavigationLockChanged,
      onActionsChanged: onActionsChanged,
    ),
  );
}

class _RecordBody extends ConsumerStatefulWidget {
  const _RecordBody({
    required this.actor,
    required this.id,
    required this.editing,
    required this.version,
    required this.invalidVersion,
    required this.embedded,
    this.onSaved,
    this.onClose,
    this.onNavigationLockChanged,
    this.onActionsChanged,
    super.key,
  });
  final AccountIdentity actor;
  final String id;
  final bool editing, invalidVersion;
  final bool embedded;
  final VoidCallback? onSaved, onClose;
  final ValueChanged<bool>? onNavigationLockChanged;
  final ValueChanged<Widget?>? onActionsChanged;
  final int? version;
  @override
  ConsumerState<_RecordBody> createState() => _RecordBodyState();
}

class _RecordBodyState extends ConsumerState<_RecordBody> {
  late final _repository = ref.read(
    connectedRecordRepositoryProvider(widget.actor),
  );
  late final _mutation = RecordSaveMutation(_repository);
  final _controllers = {
    for (final f in AccountRecordField.values) f: TextEditingController(),
  };
  final _note = TextEditingController();
  final _fieldFocus = {
    for (final f in AccountRecordField.values) f: FocusNode(),
  };
  final _noteFocus = FocusNode();
  bool _showValidation = false;
  bool _navigationLocked = false;
  String? _lastActionsState;
  AccountHeritageRecord? _record;
  bool _loading = true,
      _busy = false,
      _conflict = false,
      _compare = false,
      _dialogOpen = false;
  String? _error, _feedback;
  ModalRoute<dynamic>? _dialogRoute;
  bool get _frozen => _loading || _busy || _mutation.uncertain;
  AccountRecordFields get _fields => AccountRecordFields({
    for (final f in AccountRecordField.values) f: _controllers[f]!.text,
  });
  @override
  void initState() {
    super.initState();
    _load(resetProposal: true);
  }

  @override
  void dispose() {
    final dialog = _dialogRoute;
    if (dialog != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (dialog.isActive && dialog.navigator != null) {
          dialog.navigator!.removeRoute(dialog);
        }
      });
    }
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    _note.dispose();
    for (final focus in _fieldFocus.values) {
      focus.dispose();
    }
    _noteFocus.dispose();
    super.dispose();
  }

  Future<void> _load({bool resetProposal = false}) async {
    if (_busy || _mutation.uncertain) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      if (widget.invalidVersion) throw const ContributionFailure('NOT_FOUND');
      final record = await _repository.read(
        widget.id,
        version: widget.editing ? null : widget.version,
      );
      if (!mounted) return;
      setState(() {
        final initial = _record == null;
        _record = record;
        if (resetProposal || initial) {
          for (final f in AccountRecordField.values) {
            _controllers[f]!.text = record.fields[f];
          }
        } else if (widget.editing) {
          _compare = true;
          _feedback =
              'Latest record loaded. Your proposed fields and change note are retained. Compare them before saving.';
        }
        _conflict = false;
      });
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _error = recordFeedback(error);
          // Do not render a stale private form after lost access. Literal edits
          // remain in controllers for transient failures, never local storage.
          if (error is ContributionFailure &&
              [
                'NOT_FOUND',
                'SESSION_REQUIRED',
                'ACCOUNT_UNAVAILABLE',
                'RECORD_ACCESS_REQUIRED',
              ].contains(error.code)) {
            _record = null;
          }
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _confirm() async {
    if (_frozen || _conflict || _dialogOpen || _record == null) return;
    final baseline = _record!;
    final command = RecordSaveCommand(baseline.revision, _fields, _note.text);
    final changes = baseline.fields.differences(command.fields);
    try {
      command.validate();
      if (changes.isEmpty) throw const ContributionFailure('INVALID_INPUT');
    } on Object catch (error) {
      setState(() {
        _feedback = recordFeedback(error);
        _showValidation = true;
      });
      final invalid = AccountRecordField.values
          .where(
            (f) =>
                (f.required && command.fields[f].trim().isEmpty) ||
                command.fields[f].runes.length > f.limit,
          )
          .firstOrNull;
      (invalid == null ? _noteFocus : _fieldFocus[invalid]!).requestFocus();
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    _dialogOpen = true;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        _dialogRoute = ModalRoute.of(context);
        return Consumer(
          builder: (context, ref, _) {
            final actor = ref.watch(accountIdentityProvider).asData?.value;
            if (actor?.id != widget.actor.id ||
                actor?.role != widget.actor.role ||
                ref.read(contributionGatewayProvider)?.userId !=
                    widget.actor.id) {
              return const SizedBox.shrink();
            }
            return AlertDialog(
              // Keep the title and actions scrollable too at 200% text with a
              // phone keyboard open; fixed AlertDialog actions can overflow.
              content: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const AdminHeading('Confirm Record Changes'),
                    const SizedBox(height: 16),
                    const AdminCopy(
                      'This saves a private prototype revision and audit entry. It does not publish or verify the record.',
                    ),
                    const SizedBox(height: 12),
                    for (final f in changes) ...[
                      AdminCopy(f.label, bold: true),
                      const AdminCopy('Previously saved:'),
                      ReviewLiteral(baseline.fields[f]),
                      const AdminCopy('Proposed:'),
                      ReviewLiteral(command.fields[f]),
                      const SizedBox(height: 12),
                    ],
                    const AdminCopy('Change note:', bold: true),
                    ReviewLiteral(command.note),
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
                          onPressed: () => Navigator.pop(context, true),
                          child: const HeritageText('Confirm Record Save'),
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
    _dialogOpen = false;
    _dialogRoute = null;
    if (confirmed == true && mounted) await _save(command);
  }

  Future<void> _save([RecordSaveCommand? command]) async {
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
      _note.clear();
      _showValidation = false;
      setState(() {
        _feedback = recordFeedback(const ContributionFailure('SAVED'));
        _busy = false;
        _conflict =
            true; // Block another save until the confirmed revision reloads.
        _compare = false;
      });
      await _load(resetProposal: true);
      widget.onSaved?.call();
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _feedback = recordFeedback(error);
          if (error is ContributionFailure) {
            if (error.code == 'VERSION_CONFLICT') _conflict = true;
            if ([
              'NOT_FOUND',
              'SESSION_REQUIRED',
              'ACCOUNT_UNAVAILABLE',
              'RECORD_ACCESS_REQUIRED',
            ].contains(error.code)) {
              _record = null;
              _error = _feedback;
            }
          }
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _displayFields(AccountRecordFields fields) => AdminPanel(
    radius: 12,
    children: [
      for (final f in AccountRecordField.values) ...[
        AdminCopy(f.label, bold: true),
        const SizedBox(height: 6),
        ReviewLiteral(fields[f].isEmpty ? '—' : fields[f]),
        const SizedBox(height: 16),
      ],
    ],
  );
  Widget _editor(AccountHeritageRecord record) => adminStack([
    const AdminNotice(
      'Private record editing',
      'Category, geographic scope, evidence, verification and publication status cannot be changed here. Entered text is never automatically translated.',
    ),
    if (_conflict || _compare)
      AdminPanel(
        title: 'Compare with the latest revision',
        children: [
          const AdminCopy(
            'Reloading updates the saved baseline only; it does not clear your proposed text.',
          ),
          AdminButton(
            'Reload latest record',
            onPressed: _frozen ? null : () => _load(),
          ),
          for (final f in record.fields.differences(_fields)) ...[
            AdminCopy(f.label, bold: true),
            const AdminCopy('Latest saved text:'),
            ReviewLiteral(record.fields[f]),
            const AdminCopy('Your proposed text:'),
            ReviewLiteral(_fields[f]),
            const SizedBox(height: 12),
          ],
        ],
      ),
    AdminPanel(
      radius: 12,
      title: 'Editable record fields',
      children: [
        for (final f in AccountRecordField.values) ...[
          TextField(
            key: Key('account-record-${f.name}'),
            controller: _controllers[f],
            focusNode: _fieldFocus[f],
            enabled: !_frozen,
            minLines:
                f == AccountRecordField.title ||
                    f == AccountRecordField.titleBangla
                ? 1
                : 3,
            maxLines:
                f == AccountRecordField.title ||
                    f == AccountRecordField.titleBangla
                ? 3
                : 8,
            maxLength: f.limit,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: localize(context, f.label),
              helperText: localize(
                context,
                f.required ? 'Required' : 'Optional',
              ),
              errorText:
                  _showValidation &&
                      f.required &&
                      _controllers[f]!.text.trim().isEmpty
                  ? localize(context, 'Required')
                  : null,
              filled: true,
              fillColor: adminBlue,
            ),
          ),
          const SizedBox(height: 16),
        ],
        const AdminCopy(
          'Required. Explain the correction and its evidence; do not include private contact details.',
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('account-record-note'),
          controller: _note,
          focusNode: _noteFocus,
          onChanged: (_) => setState(() {}),
          enabled: !_frozen,
          minLines: 3,
          maxLines: 6,
          maxLength: 4000,
          decoration: InputDecoration(
            labelText: localize(context, 'Change note'),
            errorText: _showValidation && _note.text.trim().isEmpty
                ? localize(context, 'Required')
                : null,
            filled: true,
            fillColor: adminBlue,
          ),
        ),
      ],
    ),
  ]);
  @override
  Widget build(BuildContext context) {
    final locked = _busy || _mutation.uncertain || _dialogOpen;
    if (locked != _navigationLocked) {
      _navigationLocked = locked;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onNavigationLockChanged?.call(locked);
      });
    }
    final record = _record;
    final actions =
        widget.editing && record != null && !_loading && _error == null
        ? Material(
            color: Colors.white,
            shape: const Border(top: BorderSide(color: Color(0xFFE5E8EE))),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    AdminButton(
                      'Review and Save Changes',
                      primary: true,
                      buttonKey: const Key('account-record-save'),
                      onPressed:
                          _frozen ||
                              _conflict ||
                              record.fields.differences(_fields).isEmpty
                          ? null
                          : _confirm,
                    ),
                    AdminButton(
                      'Reload latest record',
                      onPressed: _frozen ? null : () => _load(),
                    ),
                  ],
                ),
              ),
            ),
          )
        : null;
    final actionState =
        '${widget.editing}:${record != null}:$_loading:$_error:$_frozen:$_conflict:${record?.fields.differences(_fields).isEmpty}:${Localizations.localeOf(context)}';
    if (widget.embedded && actionState != _lastActionsState) {
      _lastActionsState = actionState;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onActionsChanged?.call(actions);
      });
    }
    return ConnectedRecordLayout(
      editing: widget.editing,
      embedded: widget.embedded,
      bottomActions: widget.embedded ? null : actions,
      children: [
        if (!widget.embedded)
          AdminButton(
            'Back to Account Records',
            onPressed: _busy || _mutation.uncertain
                ? null
                : widget.onClose ?? () => context.go(accountRecordsPath),
          ),
        if (_feedback != null) AdminFeedback(_feedback!),
        if (_mutation.uncertain)
          AdminPanel(
            children: [
              AdminCopy(recordFeedback(const ContributionFailure('UNCERTAIN'))),
              AdminButton(
                'Retry same record save',
                primary: true,
                onPressed: _busy ? null : () => _save(),
              ),
            ],
          ),
        if (_loading)
          const AdminPanel(children: [AdminCopy('Loading account record…')])
        else if (_error != null)
          AdminPanel(
            children: [
              AdminFeedback(_error!),
              AdminButton(
                'Try again',
                onPressed: _frozen ? null : () => _load(),
              ),
            ],
          )
        else if (record != null) ...[
          AdminPanel(
            radius: 12,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  AdminBadge('Under Review', coral: true),
                  AdminBadge('Source Review Pending'),
                  AdminBadge(
                    record.publication == 'PUBLISHED'
                        ? 'Published'
                        : 'Not Published',
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ReviewLiteral(record.content.title, heading: true),
              const SizedBox(height: 8),
              ReviewLiteral(record.revision.id),
              const SizedBox(height: 8),
              Text(
                '${localize(context, 'Revision')} ${record.revision.version}',
              ),
              const SizedBox(height: 12),
              AdminButton(
                widget.editing ? 'View saved record' : 'Edit Account Record',
                onPressed: _frozen
                    ? null
                    : () => context.go(
                        accountRecordPath(widget.id, editing: !widget.editing),
                      ),
              ),
              if (!widget.editing &&
                  record.revision.version != record.currentVersion)
                AdminButton(
                  'Open latest revision',
                  onPressed: () => context.go(accountRecordPath(widget.id)),
                ),
            ],
          ),
          if (widget.editing)
            _editor(record)
          else ...[
            _displayFields(record.fields),
            if (record.changeNote.isNotEmpty)
              AdminPanel(
                title: 'Change note',
                children: [ReviewLiteral(record.changeNote)],
              ),
            AdminPanel(
              radius: 12,
              children: [
                Material(
                  color: Colors.transparent,
                  child: ExpansionTile(
                    title: HeritageText(
                      record.originatingSubmissionId == null
                          ? 'Original catalog entry'
                          : 'Original approved submission snapshot',
                    ),
                    children: [
                      if (record.originatingSubmissionId
                          case final sourceId?) ...[
                        const AdminCopy(
                          'Record edits do not change the citizen’s submitted evidence or the original approval.',
                        ),
                        ReviewLiteral(sourceId),
                      ],
                      ReviewLiteral(record.sourceContent.title),
                      ReviewLiteral(record.sourceContent.description),
                      ReviewLiteral(record.sourceContent.history),
                    ],
                  ),
                ),
              ],
            ),
          ],
          _RecordHistory(
            key: ValueKey('${record.revision.id}:${record.currentVersion}'),
            actor: widget.actor,
            id: widget.id,
            enabled: !_frozen,
          ),
        ],
      ],
    );
  }
}

class _RecordHistory extends ConsumerStatefulWidget {
  const _RecordHistory({
    required this.actor,
    required this.id,
    required this.enabled,
    super.key,
  });
  final AccountIdentity actor;
  final String id;
  final bool enabled;
  @override
  ConsumerState<_RecordHistory> createState() => _RecordHistoryState();
}

class _RecordHistoryState extends ConsumerState<_RecordHistory> {
  int? _before;
  late Future<AccountRecordHistoryPage> _page;
  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() => _page = ref
      .read(connectedRecordRepositoryProvider(widget.actor))
      .history(widget.id, before: _before);
  @override
  Widget build(BuildContext context) => AdminPanel(
    radius: 12,
    title: 'Record revision history',
    children: [
      const AdminCopy(
        'Every saved correction creates an immutable revision and an audit entry. Earlier versions remain available.',
      ),
      const SizedBox(height: 12),
      FutureBuilder<AccountRecordHistoryPage>(
        future: _page,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const AdminCopy('Loading revision history…');
          }
          if (snapshot.hasError) {
            return Column(
              children: [
                AdminFeedback(recordFeedback(snapshot.error!)),
                AdminButton('Try again', onPressed: () => setState(_load)),
              ],
            );
          }
          final page = snapshot.data!;
          return adminStack([
            for (final item in page.items)
              AdminPanel(
                radius: 8,
                color: adminBlue,
                children: [
                  Text('${localize(context, 'Revision')} ${item.version}'),
                  AdminCopy(switch (item.action) {
                    'CANDIDATE_CREATED' => 'Candidate created',
                    'CATALOG_IMPORTED' => 'Registered in the app',
                    _ => 'Record updated',
                  }),
                  ReviewLiteral(item.createdAt),
                  AdminButton(
                    '${localize(context, 'View revision')} ${item.version}',
                    buttonKey: Key('view-record-revision-${item.version}'),
                    onPressed: !widget.enabled
                        ? null
                        : () => context.go(
                            accountRecordPath(widget.id, version: item.version),
                          ),
                  ),
                ],
              ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (_before != null)
                  AdminButton(
                    'Latest revisions',
                    onPressed: () => setState(() {
                      _before = null;
                      _load();
                    }),
                  ),
                if (page.cursor != null)
                  AdminButton(
                    'Earlier revisions',
                    onPressed: () => setState(() {
                      _before = page.cursor;
                      _load();
                    }),
                  ),
              ],
            ),
          ]);
        },
      ),
    ],
  );
}
