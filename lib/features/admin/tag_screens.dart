import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/heritage_theme.dart';
import '../../data/administration.dart';
import '../../data/admin_records.dart';
import '../../l10n/heritage_localizations.dart';
import 'admin_widgets.dart';
import 'management_widgets.dart';
import 'media_widgets.dart';
import 'records_widgets.dart';

class TagsManagerScreen extends StatefulWidget {
  const TagsManagerScreen({super.key});
  @override
  State<TagsManagerScreen> createState() => _TagsManagerScreenState();
}

class _TagsManagerScreenState extends State<TagsManagerScreen> {
  final _search = TextEditingController();
  RecordPillar? _pillar;
  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ManagementGate(
    builder: (context, catalog) {
      final tags = catalog.examples.filterTags(_search.text, _pillar);
      return ManagementFrame(
        active: 'Tags Manager',
        children: [
          const ManagementTitle(
            'Tags Manager',
            inlineBangla: true,
            'ট্যাগ ব্যবস্থাপনা',
            copy:
                'Explore example tags for organizing Food, Places and Culture.',
          ),
          const ManagementNotice(
            'Tags and record associations shown here are illustrative examples.',
            heading: 'Tag management not connected.',
            color: adminBlue,
            icon: 'shield',
          ),
          MediaPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: spaced([
                ManagementSearch(
                  'Search example tags',
                  fill: adminBlue,
                  controller: _search,
                  id: 'tag-search',
                  onChanged: (_) => setState(() {}),
                ),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final pillar in [null, ...RecordPillar.values])
                      ManagementChip(
                        pillar?.label ?? 'All Pillars',
                        key: Key('tag-filter-${pillar?.name ?? 'all'}'),
                        selected: _pillar == pillar,
                        onPressed: () => setState(() => _pillar = pillar),
                      ),
                  ],
                ),
                RecordButton(
                  'Clear Filters',
                  key: const Key('tag-clear'),
                  plain: true,
                  onPressed: () => setState(() {
                    _search.clear();
                    _pillar = null;
                  }),
                ),
              ], 12),
            ),
          ),
          ManagementSection(
            'Example Tags',
            trailing: Semantics(
              liveRegion: true,
              child: RecordMeta(
                '${tags.length} of ${catalog.examples.tags.length} local tag examples',
              ),
            ),
            children: [
              const AdminCopy(
                'Example labels, not an official taxonomy or saved assignments.',
              ),
              if (tags.isEmpty)
                const ManagementNotice(
                  'Try another search or clear the filters.',
                  heading: 'No matching example tags.',
                  color: Colors.white,
                ),
              for (final tag in tags)
                MediaPanel(
                  key: Key('tag-card-${tag.id}'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: spaced([
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          RecordPillarBadge(tag.pillar),
                          const AdminBadge('Illustrative'),
                        ],
                      ),
                      AdminHeading(tag.fields.name),
                      HeritageText(
                        tag.fields.description,
                        style: const TextStyle(fontSize: 14, height: 2),
                      ),
                      MediaAction(
                        'Open Tag Preview',
                        key: Key('tag-open-${tag.id}'),
                        icon: 'eye',
                        background: context.heritage.heritage,
                        foreground: Colors.white,
                        center: true,
                        semanticLabel: 'Open Tag Preview: ${tag.fields.name}',
                        onPressed: () => context.push('/admin/tags/${tag.id}'),
                      ),
                    ], 12),
                  ),
                ),
            ],
          ),
          MediaAction(
            'Preview New Tag',
            key: const Key('tag-new'),
            icon: 'plus',
            background: adminCoral,
            foreground: Colors.white,
            center: true,
            onPressed: () => managementSheet<void>(context, const TagEditor()),
          ),
        ],
      );
    },
  );
}

class TagDetailScreen extends StatelessWidget {
  const TagDetailScreen({required this.tagId, super.key});
  final String tagId;
  @override
  Widget build(BuildContext context) => ManagementGate(
    builder: (context, catalog) {
      final tag = catalog.examples.tags.where((t) => t.id == tagId).firstOrNull;
      if (tag == null) {
        return ManagementFrame(
          active: 'Tags Manager',
          children: [
            const AdminHeading('Example tag not available'),
            const AdminCopy(
              'This tag is not part of the local interface examples. Tag management is not connected.',
            ),
            managementBack(context, 'Back to Tags Manager', '/admin/tags'),
          ],
        );
      }
      final record = catalog.records.find(tag.recordId)!;
      return ManagementFrame(
        active: 'Tags Manager',
        title: 'Tag Detail Preview',
        children: [
          managementBack(context, 'Back to Tags Manager', '/admin/tags'),
          const ManagementTitle('Tag Detail Preview', 'ট্যাগ বিবরণ প্রিভিউ'),
          const ManagementNotice(
            'Illustrative tag — not an assigned record classification.',
            color: adminBlue,
          ),
          MediaPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: spaced([
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    RecordPillarBadge(tag.pillar),
                    const AdminBadge('Illustrative'),
                  ],
                ),
                AdminHeading(tag.fields.name),
                ManagementNotice(
                  tag.fields.description,
                  heading: 'Existing Example Description',
                  color: adminBlue,
                ),
              ], 12),
            ),
          ),
          ManagementSection(
            'Illustrative Associated Record',
            children: [
              ManagementRecordCard(
                record,
                catalog,
                publication: true,
                showStatus: false,
                workflowMetadata: false,
                badgeAfterLocation: true,
                bodyNote:
                    'This association is an example, not a saved tag assignment.',
                action: 'Open Heritage Record',
                actionIcon: 'book-open',
                route: record.href!,
              ),
            ],
          ),
          TagEditor(key: ValueKey(tag.id), tag: tag),
        ],
      );
    },
  );
}

class TagEditor extends StatefulWidget {
  const TagEditor({this.tag, super.key});
  final TagExample? tag;
  @override
  State<TagEditor> createState() => _TagEditorState();
}

class _TagEditorState extends State<TagEditor> {
  late final _name = TextEditingController(text: widget.tag?.fields.name ?? '');
  late final _bangla = TextEditingController(
    text: widget.tag?.fields.banglaName ?? '',
  );
  late final _description = TextEditingController(
    text: widget.tag?.fields.description ?? '',
  );
  final _nameFocus = FocusNode();
  final _formKey = GlobalKey(), _summaryKey = GlobalKey();
  RecordPillar? _pillar;
  String _nameError = '', _pillarError = '', _feedback = '';
  TagFields? _snapshot;
  List<ValueChange> _changes = const [];
  bool _completed = false;
  bool get isNew => widget.tag == null;
  @override
  void dispose() {
    _name.dispose();
    _bangla.dispose();
    _description.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  void _open() {
    FocusManager.instance.primaryFocus?.unfocus();
    final fields = TagFields(
      name: _name.text,
      banglaName: _bangla.text,
      description: _description.text,
    );
    setState(() {
      _nameError = fields.error;
      _pillarError = isNew && _pillar == null
          ? 'Choose a pillar for this preview.'
          : '';
      _feedback = '';
    });
    if (_nameError.isNotEmpty || _pillarError.isNotEmpty) {
      managementReveal(
        _formKey,
        focus: _nameError.isNotEmpty ? _nameFocus : null,
      );
      return;
    }
    final changes = widget.tag?.fields.changes(fields) ?? const <ValueChange>[];
    if (!isNew && changes.isEmpty) {
      setState(() => _feedback = 'No changes to preview.');
      return;
    }
    setState(() {
      _snapshot = fields;
      _changes = List.unmodifiable(changes);
      _completed = false;
    });
    managementReveal(_summaryKey);
  }

  void _cancel() {
    if (isNew) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _name.text = widget.tag!.fields.name;
      _bangla.text = widget.tag!.fields.banglaName;
      _description.text = widget.tag!.fields.description;
      _snapshot = null;
      _nameError = '';
      _pillarError = '';
      _feedback = 'Changes discarded. No tag or record assignment was changed.';
    });
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: spaced([
      if (isNew)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Expanded(child: AdminHeading('Preview New Tag')),
            IconButton(
              key: const Key('tag-sheet-close'),
              tooltip: localize(context, 'Close new tag preview'),
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close),
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            ),
          ],
        ),
      if (isNew)
        const AdminCopy(
          'Local preview only. No tag will be created or assigned.',
        ),
      if (_snapshot == null)
        ManagementSection(
          isNew ? 'New tag fields' : 'Preview Tag Changes',
          panel: !isNew,
          key: _formKey,
          children: [
            if (!isNew)
              const AdminCopy(
                'Preview changes to this example label. No actual tag or record assignment is edited.',
              ),
            ManagementField(
              isNew ? 'Tag name' : 'Proposed Tag Name',
              controller: _name,
              id: 'tag-name',
              focusNode: _nameFocus,
              error: _nameError,
              onChanged: (_) => setState(() => _nameError = ''),
            ),
            const AdminCopy('Required'),
            ManagementField(
              isNew ? 'Bangla name (optional)' : 'Proposed Bangla Name',
              controller: _bangla,
              id: 'tag-bangla',
            ),
            const AdminCopy('Optional'),
            if (isNew) ...[
              const AdminCopy('Pillar', bold: true),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final pillar in RecordPillar.values)
                    ManagementChip(
                      pillar.label,
                      key: Key('new-tag-pillar-${pillar.name}'),
                      selected: _pillar == pillar,
                      onPressed: () => setState(() {
                        _pillar = pillar;
                        _pillarError = '';
                      }),
                    ),
                ],
              ),
              if (_pillarError.isNotEmpty) managementError(_pillarError),
            ] else
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const AdminCopy('Pillar (Read-only)', bold: true),
                  const SizedBox(height: 4),
                  ManagementNotice(widget.tag!.pillar.label),
                  AdminCopy(
                    '${localize(context, 'Pillar is fixed to')} ${localize(context, widget.tag!.pillar.label)}${localize(context, '; this preview does not reclassify records.')}',
                  ),
                ],
              ),
            ManagementField(
              isNew ? 'Description (optional)' : 'Proposed Description',
              controller: _description,
              id: 'tag-description',
              lines: 3,
            ),
            const AdminCopy('Optional'),
            if (_feedback.isNotEmpty)
              Semantics(liveRegion: true, child: ManagementNotice(_feedback)),
            managementActions([
              RecordButton(
                isNew ? 'Cancel' : 'Cancel Changes',
                key: const Key('tag-cancel'),
                onPressed: _cancel,
              ),
              RecordButton(
                isNew ? 'Preview New Tag' : 'Preview Tag Changes',
                key: const Key('tag-preview'),
                primary: true,
                onPressed: _open,
              ),
            ]),
          ],
        )
      else
        MediaPanel(
          key: _summaryKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: spaced([
              AdminHeading(
                _completed
                    ? 'Local preview completed.'
                    : isNew
                    ? 'New Tag Preview'
                    : 'Tag Change Preview',
              ),
              ManagementNotice(
                isNew
                    ? 'Local tag preview — nothing has been created or assigned.'
                    : 'Local preview only — no tag changes have been saved.',
              ),
              RecordPillarBadge(isNew ? _pillar! : widget.tag!.pillar),
              if (isNew)
                ManagementValues(
                  {
                    'Tag Name': _snapshot!.name,
                    'Bangla Name': _snapshot!.banglaName,
                    'Description': _snapshot!.description,
                  },
                  literalKeys: const {'Tag Name', 'Bangla Name', 'Description'},
                )
              else
                ManagementChanges(_changes, literalProposals: true),
              if (_completed)
                Semantics(
                  liveRegion: true,
                  child: ManagementNotice(
                    isNew
                        ? 'No tag was created or assigned to a heritage record.'
                        : 'No tag, record association or heritage classification was changed.',
                    color: const Color(0xFFC1ECD4),
                  ),
                ),
              managementActions([
                RecordButton(
                  'Edit Preview',
                  key: const Key('tag-edit'),
                  onPressed: () {
                    setState(() {
                      _snapshot = null;
                      _completed = false;
                    });
                    managementReveal(_formKey, focus: _nameFocus);
                  },
                ),
                if (!_completed)
                  RecordButton(
                    'Confirm Local Preview',
                    key: const Key('tag-confirm'),
                    green: true,
                    onPressed: () => setState(() => _completed = true),
                  )
                else
                  RecordButton(
                    isNew ? 'Close Preview' : 'Return to Tags Manager',
                    green: true,
                    onPressed: () => isNew
                        ? Navigator.of(context).pop()
                        : context.go('/admin/tags'),
                  ),
              ]),
            ], 16),
          ),
        ),
    ], 16),
  );
}
