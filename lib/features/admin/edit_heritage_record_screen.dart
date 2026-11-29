import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/heritage_theme.dart';
import '../../data/admin_records.dart';
import '../../data/models.dart';
import '../../l10n/heritage_localizations.dart';
import '../shared/app_chrome.dart';
import '../shared/reference_icon.dart';
import 'admin_widgets.dart';
import 'records_widgets.dart';
import 'admin_routes.dart';

const heritageRecordsPath = '/admin/heritage-records';

class EditHeritageRecordScreen extends StatefulWidget {
  const EditHeritageRecordScreen({
    required this.recordId,
    this.embedded = false,
    this.scrollController,
    this.onActionsChanged,
    super.key,
  });
  final String recordId;
  final bool embedded;
  final ScrollController? scrollController;
  final ValueChanged<Widget?>? onActionsChanged;
  @override
  State<EditHeritageRecordScreen> createState() =>
      _EditHeritageRecordScreenState();
}

class _EditHeritageRecordScreenState extends State<EditHeritageRecordScreen> {
  final _controllers = {
    for (final field in RecordField.values) field: TextEditingController(),
  };
  final _focus = {for (final field in RecordField.values) field: FocusNode()};
  final _fieldKeys = {
    for (final field in RecordField.values) field: GlobalKey(),
  };
  final _note = TextEditingController();
  late final _scroll = widget.scrollController ?? ScrollController();
  final _resultFocus = FocusNode(), _previewFocus = FocusNode();
  final _titleKey = GlobalKey();
  bool _initialized = false;
  Map<RecordField, String> _errors = const {};
  String _feedback = '';
  RecordChangesPreview? _result;
  String? _actionsState;
  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    for (final focus in _focus.values) {
      focus.dispose();
    }
    _note.dispose();
    if (widget.scrollController == null) _scroll.dispose();
    _resultFocus.dispose();
    _previewFocus.dispose();
    super.dispose();
  }

  void _top() {
    FocusManager.instance.primaryFocus?.unfocus();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_scroll.hasClients) _scroll.jumpTo(0);
      _resultFocus.requestFocus();
    });
  }

  void _notice(String message) {
    setState(() => _feedback = message);
    _top();
  }

  EditableRecordFields get _fields => EditableRecordFields({
    for (final field in RecordField.values) field: _controllers[field]!.text,
  });

  Future<void> _preview(AdminHeritageRecord record) async {
    // Commit blur before restoring validation focus. On Flutter web's semantic
    // text-input bridge, re-requesting an already-focused field in the same
    // frame can leave its DOM editor detached from the text-input client.
    FocusManager.instance.primaryFocus?.unfocus();
    final errors = recordPreviewErrors(_fields);
    setState(() {
      _errors = errors;
      _feedback = '';
    });
    if (errors.isNotEmpty) {
      final field = errors.keys.first;
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return;
      _focus[field]!.requestFocus();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final fieldContext = _fieldKeys[field]!.currentContext;
        if (mounted && fieldContext != null) {
          Scrollable.ensureVisible(fieldContext, alignment: .15);
        }
      });
      return;
    }
    final changes = proposedRecordChanges(record.fields, _fields);
    if (changes.isEmpty) {
      _notice('No field changes to preview. Edit a record field first.');
      return;
    }
    final snapshot = RecordChangesPreview(changes: changes, note: _note.text);
    FocusManager.instance.primaryFocus?.unfocus();
    final confirmed = await showDialog<bool>(
      context: context,
      useSafeArea: true,
      builder: (context) =>
          _RecordConfirmation(record: record, preview: snapshot),
    );
    if (!mounted) return;
    if (confirmed == true) {
      setState(() {
        _result = snapshot;
        _feedback = '';
      });
      _top();
    } else {
      _previewFocus.requestFocus();
    }
  }

  void _editAgain() {
    setState(() => _result = null);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _focus[RecordField.title]!.requestFocus();
      final fieldContext = _fieldKeys[RecordField.title]!.currentContext;
      if (fieldContext != null) {
        Scrollable.ensureVisible(fieldContext, alignment: .1);
      }
    });
  }

  @override
  Widget build(BuildContext context) => AdminRecordsGate(
    builder: (context, records) {
      final record = records.find(widget.recordId);
      if (record == null) {
        return AdminScaffold(
          embedded: widget.embedded,
          footer: const RecordsFooter(),
          footerNotice: const RecordsFooterNotice(),
          active: 'Heritage Records',
          scrollController: _scroll,
          onDeferred: (label) => _notice(adminDeferredMessage(label)),
          children: [
            if (_feedback.isNotEmpty) AdminFeedback(_feedback),
            const AdminPanel(
              radius: 12,
              title: 'Heritage record not available',
              children: [
                AdminCopy(
                  'This preview only supports the existing local pilot records. No record was found or changed.',
                ),
              ],
            ),
            RecordButton(
              'Back to Heritage Records',
              icon: 'arrow-left',
              onPressed: () => context.go(
                recordsDirectoryPath(GoRouterState.of(context).uri),
              ),
            ),
          ],
        );
      }
      if (!_initialized) {
        for (final field in RecordField.values) {
          _controllers[field]!.text = record.fields[field];
        }
        _initialized = true;
      }
      return CatalogGate(
        builder: (context, heritage) => _screen(context, record, heritage),
      );
    },
  );

  Widget _screen(
    BuildContext context,
    AdminHeritageRecord record,
    HeritageCatalog heritage,
  ) {
    final result = _result;
    final desktop = MediaQuery.sizeOf(context).width >= 1024;
    final summary = _summary(context, record);
    final content = result == null
        ? _form(context, record, heritage)
        : _resultPanel(context, result);
    final actions = !desktop && result == null ? _stickyActions(record) : null;
    final actionsState =
        '$desktop|${result != null}|${Localizations.localeOf(context)}|${MediaQuery.viewInsetsOf(context).bottom}';
    if (widget.embedded && _actionsState != actionsState) {
      _actionsState = actionsState;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onActionsChanged?.call(actions);
      });
    }
    return AdminScaffold(
      embedded: widget.embedded,
      footer: RecordsFooter(editing: !desktop && result == null),
      footerNotice: const RecordsFooterNotice(),
      active: 'Heritage Records',
      scrollController: _scroll,
      onDeferred: (label) => _notice(adminDeferredMessage(label)),
      bottomActions: widget.embedded ? null : actions,
      children: [
        if (_feedback.isNotEmpty) AdminFeedback(_feedback),
        Align(
          alignment: Alignment.centerLeft,
          child: RecordButton(
            'Back to Heritage Records',
            link: true,
            icon: 'arrow-left',
            onPressed: () =>
                context.go(recordsDirectoryPath(GoRouterState.of(context).uri)),
          ),
        ),
        RecordTitlePanel(
          inlineBangla: false,
          key: _titleKey,
          focusNode: _resultFocus,
          title: result == null
              ? 'Edit Heritage Record Preview'
              : 'Changes Previewed',
          bangla: result == null
              ? 'ঐতিহ্য রেকর্ড সম্পাদনা'
              : 'পরিবর্তনের পূর্বরূপ',
          notice: result == null
              ? 'Changes stay in this screen only. No record will be updated or published.'
              : 'No record was updated or published.',
        ),
        if (desktop)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 2, child: content),
              const SizedBox(width: 20),
              Expanded(child: summary),
            ],
          )
        else
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [summary, const SizedBox(height: 16), content],
          ),
      ],
    );
  }

  Widget _summary(
    BuildContext context,
    AdminHeritageRecord record,
  ) => AdminPanel(
    radius: 12,
    accentTop: true,
    accentColor: adminDeep,
    children: [
      const RecordMeta('Current prototype record'),
      const SizedBox(height: 12),
      AdminHeading(record.fields[RecordField.title]),
      if (record.fields[RecordField.titleBangla].isNotEmpty) ...[
        const SizedBox(height: 12),
        Text(
          record.fields[RecordField.titleBangla],
          style: context.bangla.copyWith(
            fontSize: 14,
            height: 24 / 14,
            color: adminCoral,
          ),
        ),
      ],
      const SizedBox(height: 12),
      RecordPillarBadge(record.pillar),
      const SizedBox(height: 12),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: ReferenceIcon('location', size: 16, color: adminCoral),
          ),
          const SizedBox(width: 6),
          Expanded(child: AdminCopy(record.location)),
        ],
      ),
      const SizedBox(height: 12),
      RecordStatusBadge(record.status),
      const SizedBox(height: 12),
      const AdminCopy(
        'Pillar, location and record status are read-only. Editing does not change verification or publication status.',
      ),
    ],
  );

  Widget _form(
    BuildContext context,
    AdminHeritageRecord record,
    HeritageCatalog heritage,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _section(1, 'Record Identity', [
        recordColumns(context, [
          _field(context, RecordField.title),
          _field(context, RecordField.titleBangla),
        ]),
        const AdminCopy('Pillar Classification', bold: true),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: adminBlueStrong,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              RecordPillarBadge(record.pillar),
              const RecordMeta('Read-only'),
            ],
          ),
        ),
      ]),
      _section(2, 'Location Data', [
        recordColumns(
          context,
          [
            for (final (label, value) in [
              ('District', record.district),
              ('Upazila', record.upazila),
              ('Locality', record.locality),
            ])
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AdminCopy(label, bold: true),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: adminBlueStrong,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: AdminCopy(value.isEmpty ? 'Not supplied' : value),
                  ),
                ],
              ),
          ],
          columns: 3,
          gap: 12,
        ),
        const AdminCopy(
          'Existing location values only, displayed read-only; no GPS or map.',
        ),
      ]),
      _section(3, 'Archival Description', [
        _field(context, RecordField.description),
        _field(context, RecordField.historicalContext),
        const AdminCopy(
          'Existing prototype information; no definitive chronology is implied. Unprovided information starts blank.',
        ),
      ]),
      _section(4, 'Visitor Guidance', [
        recordColumns(context, [
          _field(context, RecordField.visitingHours),
          _field(context, RecordField.conditions),
        ]),
        _field(context, RecordField.etiquette),
        const AdminCopy(
          'Retain permission and privacy guidance. Unconfirmed hours or conditions are not supplied automatically.',
        ),
      ]),
      _section(5, 'Existing Media', [
        _media(context, record, heritage),
        _field(context, RecordField.alt),
      ]),
      _section(6, 'Change Note', [
        const AdminCopy('Describe your proposed changes', bold: true),
        Semantics(
          label: localize(context, 'Describe your proposed changes'),
          child: TextField(
            key: const Key('record-change-note'),
            controller: _note,
            minLines: 3,
            maxLines: null,
            style: TextStyle(
              fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
              fontFamilyFallback: const ['NotoSerifBengali'],
              fontSize: 14,
              height: 24 / 14,
            ),
            decoration: _inputDecoration(),
          ),
        ),
        const AdminCopy(
          'Optional. This note is included in the local preview only.',
        ),
      ]),
      if (MediaQuery.sizeOf(context).width >= 1024)
        AdminPanel(radius: 12, children: [_actions(record)]),
    ],
  );

  Widget _section(int number, String title, List<Widget> children) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: AdminPanel(
      radius: 12,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: adminDeep,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                '$number',
                style: const TextStyle(
                  fontFamily: 'JetBrainsMono',
                  fontSize: 10,
                  height: 2,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(child: AdminHeading(title)),
          ],
        ),
        for (final child in children) ...[const SizedBox(height: 16), child],
      ],
    ),
  );

  Widget _field(BuildContext context, RecordField field) => Column(
    key: _fieldKeys[field],
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      HeritageText(
        '${localize(context, field.label)}${field.required ? ' *' : ''}',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          height: 2,
          color: context.heritage.heritage,
        ),
      ),
      const SizedBox(height: 6),
      Semantics(
        label: localize(context, field.label),
        child: TextField(
          key: ValueKey('record-field-${field.name}'),
          controller: _controllers[field],
          focusNode: _focus[field],
          minLines: field.multiline
              ? field == RecordField.historicalContext
                    ? 5
                    : 3
              : 1,
          maxLines: field.multiline ? null : 1,
          style: TextStyle(
            fontFamily: field == RecordField.titleBangla
                ? 'NotoSerifBengali'
                : Theme.of(context).textTheme.bodyMedium?.fontFamily,
            fontFamilyFallback: const ['NotoSerifBengali'],
            fontSize: 14,
            height: 24 / 14,
            color: const Color(0xFF172019),
          ),
          onChanged: (_) => setState(() {
            _errors = {..._errors}..remove(field);
            _feedback = '';
          }),
          decoration: _inputDecoration(
            error: _errors[field] == null
                ? null
                : localize(context, _errors[field]!),
          ),
        ),
      ),
    ],
  );

  InputDecoration _inputDecoration({String? error}) => InputDecoration(
    filled: true,
    fillColor: adminBlue,
    contentPadding: const EdgeInsets.all(12),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide.none,
    ),
    errorText: error,
    errorMaxLines: 5,
  );

  Widget _media(
    BuildContext context,
    AdminHeritageRecord record,
    HeritageCatalog heritage,
  ) {
    final image = heritage.images[record.imageId]!;
    final photograph = ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: AspectRatio(
        aspectRatio: 4 / 3,
        child: ColoredBox(
          color: adminBlueStrong,
          child: PhotoAttributionOverlay(
            image: image,
            child: Image.asset(
              image.assetPath,
              fit: record.imageFit == 'contain' ? BoxFit.contain : BoxFit.cover,
              semanticLabel: localize(context, record.fields[RecordField.alt]),
              key: ValueKey('record-photo-${record.id}'),
            ),
          ),
        ),
      ),
    );
    final notice = Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: adminNoticeBlue,
        borderRadius: BorderRadius.circular(8),
      ),
      child: const AdminCopy(
        'Existing photograph retained. Media replacement is not included in this step. Alt-text edits are previewed only and do not change the media register.',
      ),
    );
    return MediaQuery.sizeOf(context).width >= 640 &&
            MediaQuery.textScalerOf(context).scale(1) <= 1.3
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 144, child: photograph),
              const SizedBox(width: 12),
              Expanded(child: notice),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [photograph, const SizedBox(height: 12), notice],
          );
  }

  Widget _actions(AdminHeritageRecord record) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        child: RecordButton(
          'Cancel',
          key: const Key('record-cancel'),
          onPressed: () => context.go(heritageRecordsPath),
        ),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: RecordButton(
          'Preview Changes',
          focusNode: _previewFocus,
          key: const Key('record-preview'),
          icon: MediaQuery.sizeOf(context).width >= 640 ? 'eye' : null,
          primary: true,
          onPressed: () => _preview(record),
        ),
      ),
    ],
  );
  Widget _stickyActions(AdminHeritageRecord record) => Padding(
    padding: EdgeInsets.only(
      bottom: widget.embedded ? 0 : MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: context.heritage.parchment,
        border: const Border(top: BorderSide(color: Color(0xFFE5E8EE))),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Align(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 672),
              child: _actions(record),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _resultPanel(
    BuildContext context,
    RecordChangesPreview preview,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Semantics(
        liveRegion: true,
        child: AdminPanel(
          radius: 12,
          title: 'Proposed Changes',
          children: [
            AdminCopy(
              '${preview.changes.length} field${preview.changes.length == 1 ? '' : 's'} previewed in memory only. Reloading or leaving this screen discards the preview.',
            ),
            const SizedBox(height: 16),
            RecordChangesList(preview.changes),
            _NotePanel(preview.note),
            const SizedBox(height: 16),
            const AdminCopy(
              'No published record, media credit, saved draft, queue status or permission was changed.',
              color: adminCoral,
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      recordColumns(context, [
        RecordButton(
          'Back to Editing',
          key: const Key('record-edit-again'),
          onPressed: _editAgain,
        ),
        RecordButton(
          'Return to Heritage Records',
          green: true,
          onPressed: () => context.go(heritageRecordsPath),
        ),
      ], gap: 8),
    ],
  );
}

class _NotePanel extends StatelessWidget {
  const _NotePanel(this.note, {this.color = adminBlue});
  final String note;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const RecordMeta('Your Change Note'),
        const SizedBox(height: 8),
        if (note.trim().isEmpty)
          const AdminCopy('No change note entered.')
        else
          Text(
            note,
            style: const TextStyle(
              fontSize: 12,
              height: 2,
              color: Color(0xFF414844),
            ),
          ),
      ],
    ),
  );
}

class _RecordConfirmation extends StatelessWidget {
  const _RecordConfirmation({required this.record, required this.preview});
  final AdminHeritageRecord record;
  final RecordChangesPreview preview;
  @override
  Widget build(BuildContext context) => Dialog(
    insetPadding: const EdgeInsets.all(16),
    backgroundColor: context.heritage.parchment,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: 672,
        maxHeight:
            (MediaQuery.sizeOf(context).height * .9 -
                    MediaQuery.viewInsetsOf(context).bottom)
                .clamp(96, double.infinity),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(
                MediaQuery.sizeOf(context).width >= 640 ? 20 : 16,
              ),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: Color(0xFFE5E8EE))),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RecordMeta('Local preview only'),
                        SizedBox(height: 4),
                        AdminHeading('Preview Proposed Changes'),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  IconButton(
                    autofocus: true,
                    key: const Key('record-confirm-close'),
                    tooltip: localize(context, 'Close changes preview'),
                    onPressed: () => Navigator.pop(context, false),
                    style: IconButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      backgroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    icon: const ReferenceIcon('x', size: 20),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.all(
                MediaQuery.sizeOf(context).width >= 640 ? 20 : 16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: adminNoticeBlue,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const AdminCopy(
                      'Nothing will be sent to a server. Confirming only displays these proposed changes in memory.',
                    ),
                  ),
                  const SizedBox(height: 16),
                  AdminCopy(record.fields[RecordField.title], bold: true),
                  const SizedBox(height: 16),
                  RecordChangesList(preview.changes),
                  _NotePanel(preview.note, color: Colors.white),
                  const SizedBox(height: 16),
                  recordColumns(context, [
                    RecordButton(
                      'Back to Editing',
                      key: const Key('record-confirm-back'),
                      onPressed: () => Navigator.pop(context, false),
                    ),
                    RecordButton(
                      'Confirm Local Preview',
                      key: const Key('record-confirm'),
                      green: true,
                      onPressed: () => Navigator.pop(context, true),
                    ),
                  ], gap: 8),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
