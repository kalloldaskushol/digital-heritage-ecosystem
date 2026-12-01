import '../../l10n/heritage_localizations.dart';
import 'dart:async';

import 'dart:typed_data';
import '../../data/evidence_picker.dart';
import '../../data/contribution_repository.dart';
import '../../data/account_repository.dart';
import 'account_contribution_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/heritage_theme.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../shared/app_chrome.dart';
import '../shared/reference_icon.dart';
import '../workspace/workspace_widgets.dart';

class AddScreen extends ConsumerStatefulWidget {
  const AddScreen({this.reportMode = false, this.submissionId, super.key});
  final bool reportMode;
  final String? submissionId;

  @override
  ConsumerState<AddScreen> createState() => _AddScreenState();
}

class _AddScreenState extends ConsumerState<AddScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _landmark = TextEditingController();
  final _description = TextEditingController();
  final _bearer = TextEditingController();
  ContributionDraft? _draft;
  List<FieldAttachment> _attachments = [...initialFieldAttachments];
  Timer? _autosave;
  late final _store = ref.read(draftStoreProvider);
  bool _loading = true;
  bool _saving = false;
  bool _submitted = false;
  bool _loadStarted = false;
  bool _autosaveEnabled = true;
  String _storageNotice = '';
  String _draftStatus = 'Not saved yet';
  String _placeType = 'HERITAGE';
  bool _accountLocked = false;
  String? _remoteOwner;
  bool get _connected => ref.read(contributionGatewayProvider) != null;
  Widget _editable(Widget child) => !_connected
      ? child
      : AbsorbPointer(
          absorbing: _accountLocked,
          child: Opacity(opacity: _accountLocked ? .65 : 1, child: child),
        );

  @override
  void initState() {
    super.initState();
    if (_connected) _attachments = [];
    if (widget.submissionId != null) {
      _accountLocked = true;
      _autosaveEnabled = false;
    }
    for (final controller in <TextEditingController>[
      _title,
      _landmark,
      _description,
      _bearer,
    ]) {
      controller.addListener(_onTextChanged);
    }
  }

  @override
  void dispose() {
    // Flush pending route/native-back edits without replacing a corrupt draft.
    if (_autosave?.isActive == true && _autosaveEnabled && _draft != null) {
      unawaited(_store.save(_currentDraft()));
    }
    _autosave?.cancel();
    for (final controller in <TextEditingController>[
      _title,
      _landmark,
      _description,
      _bearer,
    ]) {
      controller.removeListener(_onTextChanged);
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _load(ContributionDraft fallback) async {
    final result = await _store.load();
    if (!mounted) return;
    if (_connected && result.draft == null) {
      fallback = fallback.copyWith(
        title: '',
        landmark: '',
        description: '',
        traditionBearer: '',
        hasTraditionBearer: false,
      );
    }
    final loaded =
        result.draft ??
        fallback.copyWith(
          title: localize(context, fallback.title),
          landmark: localize(context, fallback.landmark),
          description: localize(context, fallback.description),
          traditionBearer: localize(context, fallback.traditionBearer),
        );
    _applyDraft(loaded);
    setState(() {
      _draft = loaded;
      _loading = false;
      _draftStatus = result.draft == null
          ? 'Not saved yet'
          : 'Saved on this device';
      _autosaveEnabled =
          widget.submissionId == null &&
          !result.invalid &&
          result.storageAvailable;
      _storageNotice = result.invalid
          ? 'The saved draft could not be read. Existing data was left untouched. Use Save Offline Draft to replace it with the form below.'
          : !result.storageAvailable
          ? 'Draft storage is unavailable. Your edits remain on this page only.'
          : '';
    });
  }

  void _applyDraft(ContributionDraft draft) {
    _title.text = draft.title;
    _landmark.text = draft.landmark;
    _description.text = draft.description;
    _bearer.text = draft.traditionBearer;
  }

  void _onTextChanged() {
    if (_loading || _draft == null) return;
    _draft = _currentDraft();
    _scheduleSave();
  }

  ContributionDraft _currentDraft() => _draft!.copyWith(
    title: _title.text,
    landmark: _landmark.text,
    description: _description.text,
    traditionBearer: _bearer.text,
  );

  void _updateDraft(ContributionDraft next) {
    setState(() {
      _draft = next;
      _submitted = false;
    });
    _scheduleSave();
  }

  void _scheduleSave() {
    _autosave?.cancel();
    if (!_autosaveEnabled) return;
    _autosave = Timer(
      Duration(milliseconds: 700),
      () => _save(showFeedback: false),
    );
  }

  Future<void> _save({required bool showFeedback}) async {
    if (_draft == null || _remoteOwner != null) return;
    setState(() => _saving = true);
    final saved = await _store.save(
      _currentDraft(),
      replaceInvalid: showFeedback,
    );
    if (!mounted) return;
    setState(() {
      _saving = false;
      _draftStatus = saved
          ? (showFeedback ? 'Saved just now' : 'Auto-saved just now')
          : 'Not saved';
      if (saved) {
        _autosaveEnabled = true;
        _storageNotice = '';
      } else {
        _storageNotice =
            'Draft storage is unavailable. Your edits remain on this page only.';
      }
    });
    if (showFeedback) {
      showAppMessage(
        context,
        saved ? 'Draft saved on this device.' : _storageNotice,
      );
    }
  }

  Future<void> _pick(String kind) async {
    if (_accountLocked) return;
    if (_attachments.length >= 3) {
      showAppMessage(context, 'You can attach a maximum of three files.');
      return;
    }
    try {
      final files = await ref.read(evidencePickerProvider)(kind);
      if (files.isEmpty || !mounted) return;
      if (_connected) {
        for (final file in files) {
          final length = await file.length();
          final mime = evidenceMimeForName(file.name);
          if (length < 1 ||
              length > evidenceByteLimit ||
              (kind == 'image' && !mime.startsWith('image/')) ||
              (kind == 'audio' && !mime.startsWith('audio/')) ||
              (kind == 'video' && !mime.startsWith('video/'))) {
            if (mounted) {
              showAppMessage(
                context,
                'Choose a supported photo, audio or video file, up to 5 MiB, and complete its description and consent.',
              );
            }
            return;
          }
        }
      }
      if (!mounted) return;
      setState(
        () => _attachments = <FieldAttachment>[
          ..._attachments,
          ...files
              .take(3 - _attachments.length)
              .map(
                (file) => FieldAttachment.file(
                  file,
                  audio: kind == 'audio',
                  video: kind == 'video',
                ),
              ),
        ],
      );
    } on Object {
      if (mounted) {
        showAppMessage(
          context,
          'File selection is not available on this device.',
        );
      }
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    await _save(showFeedback: false);
    if (!mounted) return;
    setState(() => _submitted = true);
    showAppMessage(
      context,
      'Prototype submitted for curation. Nothing was sent to a server.',
    );
  }

  @override
  Widget build(BuildContext context) => CatalogGate(
    builder: (context, catalog) {
      if (_loading) {
        if (!_loadStarted) {
          _loadStarted = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (_loading) _load(catalog.contribution.defaultDraft);
          });
        }
        return Scaffold(
          body: Center(child: CircularProgressIndicator.adaptive()),
        );
      }
      final draft = _draft!;
      if (_remoteOwner != null &&
          ref.watch(accountIdentityProvider).asData?.value?.id !=
              _remoteOwner) {
        return CitizenScaffold(
          title: 'Add Heritage',
          activePath: '/add',
          children: [
            const WorkspaceNotice(
              'Account changed',
              'Account contribution content is hidden. Sign in to the original account or reopen Add Heritage.',
            ),
            WorkspaceButton(
              'Sign In / Register',
              primary: true,
              onPressed: () => context.push('/auth'),
            ),
            WorkspaceButton(
              'My Submissions',
              onPressed: () => context.go('/my-submissions'),
            ),
          ],
        );
      }
      return Scaffold(
        appBar: _AddHeader(
          reportMode: widget.reportMode,
          onBack: () => context.canPop() ? context.pop() : context.go('/'),
        ),
        body: SafeArea(
          top: false,
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: EdgeInsets.only(bottom: 28),
              child: WithMediaFooter(
                child: ContentWidth(
                  maxWidth: 980,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      MediaQuery.sizeOf(context).width >= smBreakpoint
                          ? 20
                          : 20,
                      14,
                      MediaQuery.sizeOf(context).width >= smBreakpoint
                          ? 20
                          : 20,
                      0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        WorkspaceNotice(
                          'Contributions & evidence',
                          'Offline drafts and selected files stay on this device. Example text and attachments are illustrative. Replace them with your own contribution before review.',
                        ),
                        const SizedBox(height: 16),
                        _DraftStatus(saving: _saving, status: _draftStatus),
                        if (_storageNotice.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: Semantics(
                              liveRegion: true,
                              child: HeritageText(_storageNotice),
                            ),
                          ),
                        SizedBox(height: 16),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            onPressed: () async {
                              _autosave?.cancel();
                              if (_autosaveEnabled) {
                                await _save(showFeedback: false);
                              }
                              if (!context.mounted) return;
                              ref.invalidate(savedDraftProvider);
                              context.push('/my-submissions');
                            },
                            icon: const ReferenceIcon('archive', size: 16),
                            label: const HeritageText(
                              'My Submissions',
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                        ),
                        SizedBox(height: 16),
                        _SectionLabel(
                          title: '1. Select Heritage Pillar',
                          bangla: 'ধাপ ১: স্তম্ভ নির্বাচন',
                        ),
                        SizedBox(height: 8),
                        _editable(
                          Row(
                            children: catalog.contribution.pillars.map((
                              pillar,
                            ) {
                              final index = catalog.contribution.pillars
                                  .indexOf(pillar);
                              return Expanded(
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    right:
                                        index ==
                                            catalog
                                                    .contribution
                                                    .pillars
                                                    .length -
                                                1
                                        ? 0
                                        : 8,
                                  ),
                                  child: _PillarChoice(
                                    pillar: pillar,
                                    selected: draft.pillar == pillar.id,
                                    onTap: () => _updateDraft(
                                      draft.copyWith(pillar: pillar.id),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        SizedBox(height: 16),
                        _editable(
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final wide = constraints.maxWidth >= 820;
                              final details = _DetailsCard(
                                connected: _connected,
                                placeType: _placeType,
                                onPlaceType: (value) =>
                                    setState(() => _placeType = value),
                                draft: draft,
                                fixtures: catalog.contribution,
                                titleController: _title,
                                landmarkController: _landmark,
                                descriptionController: _description,
                                onLocation: (value) => _updateDraft(
                                  draft.copyWith(location: value),
                                ),
                                onGps: () => showAppMessage(
                                  context,
                                  'Prototype GPS location re-detected. No device location was collected.',
                                ),
                              );
                              final evidence = _EvidenceCard(
                                attachments: _attachments,
                                previewImage:
                                    catalog.images['jaintapurMegaliths']!,
                                onPickImage: () => _pick('image'),
                                onPickAudio: () => _pick('audio'),
                                onPickVideo: () => _pick('video'),
                                onRemove: (index) => setState(
                                  () => _attachments = <FieldAttachment>[
                                    ..._attachments,
                                  ]..removeAt(index),
                                ),
                              );
                              if (!wide) {
                                return Column(
                                  children: <Widget>[
                                    details,
                                    SizedBox(height: 16),
                                    evidence,
                                  ],
                                );
                              }
                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Expanded(child: details),
                                  SizedBox(width: 16),
                                  Expanded(child: evidence),
                                ],
                              );
                            },
                          ),
                        ),
                        SizedBox(height: 16),
                        _editable(
                          _TraditionCard(
                            draft: draft,
                            controller: _bearer,
                            onChanged: (value) => _updateDraft(
                              draft.copyWith(hasTraditionBearer: value),
                            ),
                          ),
                        ),
                        SizedBox(height: 16),
                        if (_connected)
                          const WorkspaceNotice(
                            'Verification Transparency Note',
                            'Community contributions remain unverified. Saving, submitting or Admin approval does not automatically verify or publish a heritage record.',
                          )
                        else
                          const _TransparencyNote(),
                        SizedBox(height: 16),
                        if (_connected)
                          AccountContributionPanel(
                            submissionId: widget.submissionId,
                            draft: _currentDraft,
                            placeType: () => _placeType,
                            attachments: _attachments,
                            onLock: (value) {
                              if (mounted) {
                                setState(() => _accountLocked = value);
                              }
                            },
                            onUploaded: (file) {
                              if (mounted) {
                                setState(
                                  () => _attachments.removeWhere(
                                    (v) => v.file == file,
                                  ),
                                );
                              }
                            },
                            onLoad: (item, owner) {
                              _autosave?.cancel();
                              _autosaveEnabled = false;
                              final content = item.content;
                              final loaded = ContributionDraft(
                                pillar: switch (content.category) {
                                  'FOOD' => 'food',
                                  'CULTURE' => 'culture',
                                  _ => 'places',
                                },
                                title: content.title,
                                location: 'other',
                                landmark: content.localArea,
                                description: content.description,
                                hasTraditionBearer: content.hasTraditionBearer,
                                traditionBearer: content.traditionBearer,
                              );
                              _applyDraft(loaded);
                              setState(() {
                                _draft = loaded;
                                _remoteOwner = owner;
                                _placeType = content.placeType ?? 'HERITAGE';
                                _attachments = [];
                                _draftStatus = 'Account draft';
                                _accountLocked = !item.revision.state.editable;
                              });
                            },
                          ),
                        if (!_connected)
                          FilledButton(
                            onPressed: _submitted ? null : _submit,
                            style: FilledButton.styleFrom(
                              backgroundColor: _submitted
                                  ? Color(0xFF141B2B)
                                  : Color(0xFFFD6443),
                              disabledBackgroundColor: Color(0xFF141B2B),
                              minimumSize: Size.fromHeight(56),
                              shape: StadiumBorder(),
                              elevation: 4,
                              shadowColor: Color(0x59EB5737),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                if (_submitted)
                                  ReferenceIcon(
                                    'check',
                                    size: 20,
                                    color: Colors.white,
                                  ),
                                if (_submitted) SizedBox(width: 8),
                                Flexible(
                                  child: HeritageText(
                                    _submitted
                                        ? 'Submitted for Curation!'
                                        : 'Review & Submit Asset',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                if (!_submitted) SizedBox(width: 8),
                                if (!_submitted)
                                  ReferenceIcon(
                                    'arrow-right',
                                    size: 20,
                                    color: Colors.white,
                                  ),
                              ],
                            ),
                          ),
                        SizedBox(height: 8),
                        if (_remoteOwner == null)
                          OutlinedButton(
                            onPressed: () => _save(showFeedback: true),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: Color(0xFF191C1E),
                              side: BorderSide.none,
                              minimumSize: Size.fromHeight(48),
                              shape: StadiumBorder(),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                ReferenceIcon(
                                  'save',
                                  size: 18,
                                  color: Color(0xFF61636A),
                                ),
                                SizedBox(width: 8),
                                Flexible(
                                  child: HeritageText(
                                    'Save Offline Draft (খসড়া রাখুন)',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        SizedBox(height: 4),
                        TextButton(
                          onPressed: _remoteOwner != null || _accountLocked
                              ? null
                              : () async {
                                  await ref.read(draftStoreProvider).clear();
                                  if (!context.mounted) return;
                                  _applyDraft(
                                    catalog.contribution.defaultDraft,
                                  );
                                  setState(() {
                                    _draft = catalog.contribution.defaultDraft;
                                    _attachments = <FieldAttachment>[];
                                    _submitted = false;
                                  });
                                  showAppMessage(context, 'Draft reset.');
                                },
                          child: HeritageText('Reset draft'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _AddHeader extends StatelessWidget implements PreferredSizeWidget {
  const _AddHeader({required this.reportMode, required this.onBack});
  final bool reportMode;
  final VoidCallback onBack;
  @override
  Size get preferredSize => Size.fromHeight(92);
  @override
  Widget build(BuildContext context) => Material(
    color: Color(0xFFF8F9FB).withValues(alpha: .96),
    elevation: 1,
    child: SafeArea(
      bottom: false,
      child: Column(
        children: <Widget>[
          SizedBox(
            height: 72,
            child: ContentWidth(
              maxWidth: 980,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: <Widget>[
                    Material(
                      color: Color(0xFFF0F2F5),
                      shape: CircleBorder(),
                      child: InkWell(
                        customBorder: CircleBorder(),
                        onTap: onBack,
                        child: SizedBox(
                          width: 44,
                          height: 44,
                          child: Center(
                            child: ReferenceIcon('arrow-left', size: 20),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 8),
                    Image.asset(
                      'assets/images/heritage-logo.png',
                      width: 32,
                      height: 32,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          HeritageText(
                            'DIGITAL HERITAGE ECOSYSTEM',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Color(0xFFB12E11),
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              letterSpacing: .3,
                            ),
                          ),
                          HeritageText(
                            reportMode
                                ? 'Report Heritage / প্রতিবেদন'
                                : 'Contribute Heritage / অবদান রাখুন',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 17,
                              height: 1.25,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Material(
                      color: Colors.black,
                      shape: CircleBorder(),
                      child: InkWell(
                        customBorder: CircleBorder(),
                        onTap: () => context.push('/profile'),
                        child: SizedBox(
                          width: 44,
                          height: 44,
                          child: Center(
                            child: ReferenceIcon(
                              'user',
                              size: 18,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          ContentWidth(
            maxWidth: 980,
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Container(
                      height: 6,
                      decoration: BoxDecoration(
                        color: Color(0xFFB12E11),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  SizedBox(width: 6),
                  for (var i = 0; i < 3; i++) ...<Widget>[
                    Expanded(
                      child: Container(
                        height: 6,
                        decoration: BoxDecoration(
                          color: Color(0xFFE1E2E4),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    if (i < 2) SizedBox(width: 6),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _DraftStatus extends StatelessWidget {
  const _DraftStatus({required this.saving, required this.status});
  final bool saving;
  final String status;
  @override
  Widget build(BuildContext context) => Container(
    constraints: BoxConstraints(minHeight: 48),
    padding: EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: <BoxShadow>[
        BoxShadow(
          color: Color(0x0A111827),
          blurRadius: 20,
          offset: Offset(0, 4),
        ),
      ],
    ),
    child: MediaQuery.textScalerOf(context).scale(10) > 13
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const HeritageText(
                'Unverified Draft • খসড়া',
                style: TextStyle(fontSize: 10, color: Color(0xFF3D0600)),
              ),
              const SizedBox(height: 8),
              HeritageText(
                saving ? 'Saving…' : status,
                style: const TextStyle(fontSize: 10, color: Color(0xFF61636A)),
              ),
            ],
          )
        : Row(
            children: <Widget>[
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                    decoration: BoxDecoration(
                      color: Color(0xFFFFDAD3),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        CircleAvatar(
                          radius: 3,
                          backgroundColor: Color(0xFFB12E11),
                        ),
                        SizedBox(width: 5),
                        Flexible(
                          child: HeritageText(
                            'Unverified Draft • খসড়া',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF3D0600),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(width: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Color(0xFFB12E11)),
                    ),
                    child: Center(
                      child: ReferenceIcon(
                        'check',
                        size: 10,
                        color: Color(0xFFB12E11),
                      ),
                    ),
                  ),
                  SizedBox(width: 5),
                  HeritageText(
                    saving ? 'Saving…' : status,
                    style: TextStyle(fontSize: 10, color: Color(0xFF61636A)),
                  ),
                ],
              ),
            ],
          ),
  );
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.title, required this.bangla});
  final String title;
  final String bangla;
  @override
  Widget build(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(10) > 13
      ? Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HeritageText(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            HeritageText(
              bangla,
              style: context.bangla.copyWith(
                fontSize: 10,
                color: const Color(0xFF5F6167),
              ),
            ),
          ],
        )
      : Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            Expanded(
              child: HeritageText(
                title,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
            ),
            HeritageText(
              bangla,
              style: context.bangla.copyWith(
                fontSize: 10,
                color: Color(0xFF5F6167),
              ),
            ),
          ],
        );
}

class _PillarChoice extends StatelessWidget {
  const _PillarChoice({
    required this.pillar,
    required this.selected,
    required this.onTap,
  });
  final ContributionPillar pillar;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
    color: selected ? Colors.white : Color(0xFFF0F2F5),
    borderRadius: BorderRadius.circular(16),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        constraints: BoxConstraints(minHeight: 100),
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: selected
              ? <BoxShadow>[
                  BoxShadow(
                    color: Color(0x33EB5737),
                    blurRadius: 24,
                    offset: Offset(0, 8),
                  ),
                ]
              : null,
        ),
        child: Stack(
          children: <Widget>[
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: selected ? Color(0xFFB12E11) : Color(0xFFE1E2E4),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: ReferenceIcon(
                        pillar.icon,
                        size: 22,
                        color: selected ? Colors.white : Color(0xFF24272A),
                      ),
                    ),
                  ),
                  SizedBox(height: 4),
                  HeritageText(
                    pillar.label,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  HeritageText(
                    pillar.labelBangla,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.bangla.copyWith(
                      fontSize: 10,
                      color: selected ? Color(0xFFB12E11) : Color(0xFF61636A),
                    ),
                  ),
                ],
              ),
            ),
            if (selected)
              Positioned(
                right: 0,
                top: 0,
                child: CircleAvatar(
                  radius: 8,
                  backgroundColor: Color(0xFFB12E11),
                  child: ReferenceIcon('check', size: 10, color: Colors.white),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class _DetailsCard extends StatelessWidget {
  const _DetailsCard({
    required this.draft,
    required this.fixtures,
    required this.titleController,
    required this.landmarkController,
    required this.descriptionController,
    required this.onLocation,
    required this.onGps,
    required this.placeType,
    required this.onPlaceType,
    this.connected = false,
  });
  final ContributionDraft draft;
  final ContributionFixtures fixtures;
  final TextEditingController titleController;
  final TextEditingController landmarkController;
  final TextEditingController descriptionController;
  final ValueChanged<String> onLocation;
  final VoidCallback onGps;
  final String placeType;
  final ValueChanged<String> onPlaceType;
  final bool connected;
  @override
  Widget build(BuildContext context) => _FormCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const _CardTitle(
          title: '2. Heritage Details',
          bangla: 'বিবরণ ও অবস্থান',
        ),
        SizedBox(height: 14),
        if (draft.pillar == 'places') ...[
          const _FieldLabel('Place type'),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            key: const Key('contribution-place-type'),
            initialValue: placeType,
            isExpanded: true,
            decoration: const InputDecoration(
              contentPadding: EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
            ),
            items: const ['HERITAGE', 'TOURISM']
                .map(
                  (value) => DropdownMenuItem(
                    value: value,
                    child: HeritageText(
                      value == 'HERITAGE' ? 'Heritage' : 'Tourism',
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) onPlaceType(value);
            },
          ),
          const SizedBox(height: 16),
        ],
        const _FieldLabel('Asset Title / ঐতিহ্যবাহী নাম', required: true),
        SizedBox(height: 6),
        Semantics(
          label: localize(context, 'Asset Title / ঐতিহ্যবাহী নাম'),
          child: TextFormField(
            controller: titleController,
            validator: (value) => value == null || value.trim().isEmpty
                ? localize(context, 'Add an asset title before continuing.')
                : null,
          ),
        ),
        SizedBox(height: 5),
        HeritageText(
          '文 Can be entered in English or বাংলা',
          style: TextStyle(fontSize: 10, color: Color(0xFF61636A)),
        ),
        SizedBox(height: 14),
        _FieldLabel('Location Context / ভৌগোলিক পরিচয়', required: true),
        SizedBox(height: 6),
        DropdownButtonFormField<String>(
          isExpanded: true,
          // Display the old spelling without rewriting the stored draft.
          initialValue: draft.location == 'jaintiapur'
              ? 'jaintapur'
              : draft.location,
          items: fixtures.locations
              .map(
                (location) => DropdownMenuItem(
                  value: location.id,
                  child: HeritageText(
                    location.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              )
              .toList(),
          onChanged: (value) {
            if (value != null) onLocation(value);
          },
        ),
        SizedBox(height: 8),
        Semantics(
          label: localize(context, 'Village, Mauza or Local Landmark'),
          child: TextFormField(
            controller: landmarkController,
            validator: (value) => value == null || value.trim().isEmpty
                ? localize(
                    context,
                    'Add a village, mauza, or local landmark before continuing.',
                  )
                : null,
            decoration: InputDecoration(
              hintText: localize(context, 'Village, Mauza or Local Landmark'),
            ),
          ),
        ),
        SizedBox(height: 8),
        Material(
          color: Color(0xFFF0F2F5),
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            onTap: onGps,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: EdgeInsets.all(8),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: Color(0xFFFFDAD3),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: ReferenceIcon(
                        'gps',
                        size: 16,
                        color: Color(0xFF8C1800),
                      ),
                    ),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        HeritageText(
                          connected
                              ? 'GPS is not enabled'
                              : '25.1328° N, 92.1189° E',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        HeritageText(
                          connected
                              ? 'Choose an account pilot location below'
                              : 'GPS Matched • High Precision',
                          style: TextStyle(
                            fontSize: 9,
                            color: Color(0xFFB12E11),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.textScalerOf(context).scale(10) > 13
                          ? 104
                          : double.infinity,
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Color(0xFFE7E8EA),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: HeritageText(
                      'Re-detect',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SizedBox(height: 14),
        _FieldLabel('Description & Cultural Lore / বিবরণ ও মৌখিক ইতিহাস'),
        SizedBox(height: 6),
        Semantics(
          label: localize(
            context,
            'Description & Cultural Lore / বিবরণ ও মৌখিক ইতিহাস',
          ),
          child: TextFormField(
            controller: descriptionController,
            style: const TextStyle(fontSize: 14, height: 1.7),
            minLines: 4,
            maxLines: 5,
          ),
        ),
      ],
    ),
  );
}

class _EvidenceCard extends StatelessWidget {
  const _EvidenceCard({
    required this.attachments,
    required this.previewImage,
    required this.onPickImage,
    required this.onPickAudio,
    required this.onPickVideo,
    required this.onRemove,
  });
  final List<FieldAttachment> attachments;
  final HeritageImage previewImage;
  final VoidCallback onPickImage;
  final VoidCallback onPickAudio;
  final VoidCallback onPickVideo;
  final ValueChanged<int> onRemove;

  @override
  Widget build(BuildContext context) => _FormCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  HeritageText(
                    '3. Field Evidence',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  HeritageText(
                    'Photo, audio and video attachments',
                    style: TextStyle(fontSize: 10, color: Color(0xFF61636A)),
                  ),
                ],
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: Color(0xFFEDEEF0),
                borderRadius: BorderRadius.circular(20),
              ),
              child: HeritageText(
                '${attachments.length} / 3 added',
                style: TextStyle(fontSize: 10, color: Color(0xFF61636A)),
              ),
            ),
          ],
        ),
        SizedBox(height: 12),
        Material(
          color: Color(0xFFF0F2F5),
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            onTap: onPickImage,
            borderRadius: BorderRadius.circular(16),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: 124),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: Color(0xFFE1E2E4),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: ReferenceIcon(
                          'photo-add',
                          size: 24,
                          color: Color(0xFFB12E11),
                        ),
                      ),
                    ),
                    SizedBox(height: 8),
                    HeritageText(
                      'Attach a photo, audio or video',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 3),
                    HeritageText(
                      'Stored locally on your device only • Max 3 items',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 10, color: Color(0xFF61636A)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, constraints) {
            final stacked = MediaQuery.textScalerOf(context).scale(11) > 15;
            final width = stacked
                ? constraints.maxWidth
                : (constraints.maxWidth - 16) / 3;
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final option in [
                  ('Photo', 'photo-add', onPickImage),
                  ('Audio', 'microphone', onPickAudio),
                  ('Video', 'video', onPickVideo),
                ])
                  SizedBox(
                    width: width,
                    child: OutlinedButton.icon(
                      onPressed: option.$3,
                      icon: ReferenceIcon(option.$2, size: 17),
                      label: HeritageText(
                        option.$1,
                        style: TextStyle(fontSize: 11),
                      ),
                      style: OutlinedButton.styleFrom(
                        minimumSize: Size.fromHeight(48),
                        padding: EdgeInsets.symmetric(horizontal: 6),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        if (attachments.isNotEmpty) ...<Widget>[
          SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List<Widget>.generate(attachments.length, (index) {
              final file = attachments[index];
              final audio = file.audio;
              return SizedBox(
                width: 150,
                height: 146,
                child: Container(
                  decoration: BoxDecoration(
                    color: Color(0xFFEDEEF0),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    children: <Widget>[
                      Positioned.fill(
                        child: audio || file.video
                            ? Center(
                                child: ReferenceIcon(
                                  file.video ? 'video' : 'audio-wave',
                                  size: 42,
                                  color: context.heritage.terracotta,
                                ),
                              )
                            : file.assetPath != null
                            ? RegisteredAssetPreview(file.assetPath!)
                            : FutureBuilder<Uint8List>(
                                future: file.bytes,
                                builder: (context, snapshot) => snapshot.hasData
                                    ? Image.memory(
                                        snapshot.data!,
                                        fit: BoxFit.cover,
                                        semanticLabel: localize(
                                          context,
                                          'Local field photograph',
                                        ),
                                        errorBuilder: (context, error, stack) =>
                                            const ReferenceIcon('camera'),
                                      )
                                    : const Center(
                                        child: ReferenceIcon('camera'),
                                      ),
                              ),
                      ),
                      Positioned(
                        right: 6,
                        top: 6,
                        child: Material(
                          color: Colors.white.withValues(alpha: .92),
                          shape: CircleBorder(),
                          child: InkWell(
                            customBorder: CircleBorder(),
                            onTap: () => onRemove(index),
                            child: SizedBox(
                              width: 28,
                              height: 28,
                              child: Center(
                                child: ReferenceIcon(
                                  'x',
                                  size: 14,
                                  color: Colors.red,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 8,
                        right: 8,
                        bottom: 8,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: file.isFixture
                              ? HeritageText(
                                  file.name,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                  ),
                                )
                              : Text(
                                  file.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 9,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ],
      ],
    ),
  );
}

class _TraditionCard extends StatelessWidget {
  const _TraditionCard({
    required this.draft,
    required this.controller,
    required this.onChanged,
  });
  final ContributionDraft draft;
  final TextEditingController controller;
  final ValueChanged<bool> onChanged;
  @override
  Widget build(BuildContext context) => _FormCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  HeritageText(
                    '4. Tradition Bearer',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  HeritageText(
                    'প্রবীণ ও জ্ঞান-ধারকের স্বীকৃতি',
                    style: TextStyle(fontSize: 10, color: Color(0xFF61636A)),
                  ),
                ],
              ),
            ),
            SizedBox(width: 12),
            Semantics(
              label: localize(context, 'Tradition Bearer'),
              child: Switch(
                value: draft.hasTraditionBearer,
                activeThumbColor: Colors.white,
                activeTrackColor: Color(0xFFB12E11),
                inactiveThumbColor: Colors.white,
                inactiveTrackColor: Color(0xFFE1E2E4),
                onChanged: onChanged,
              ),
            ),
          ],
        ),
        SizedBox(height: 8),
        HeritageText(
          'Did a local village elder or master artisan share this lore with you? Record their name to preserve community custodianship.',
          style: TextStyle(
            fontSize: 12,
            height: 1.55,
            color: Color(0xFF61636A),
          ),
        ),
        if (draft.hasTraditionBearer) ...<Widget>[
          SizedBox(height: 10),
          Semantics(
            label: localize(context, 'Tradition Bearer'),
            child: TextFormField(
              controller: controller,
              decoration: InputDecoration(
                prefixIcon: Padding(
                  padding: EdgeInsets.all(13),
                  child: ReferenceIcon(
                    'user',
                    size: 18,
                    color: Color(0xFFB12E11),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    ),
  );
}

class _FormCard extends StatelessWidget {
  const _FormCard({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      boxShadow: <BoxShadow>[
        BoxShadow(
          color: Color(0x0A111827),
          blurRadius: 20,
          offset: Offset(0, 4),
        ),
      ],
    ),
    child: child,
  );
}

class _CardTitle extends StatelessWidget {
  const _CardTitle({required this.title, required this.bangla});
  final String title;
  final String bangla;
  @override
  Widget build(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(10) > 13
      ? Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HeritageText(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            HeritageText(
              bangla,
              style: context.bangla.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: const Color(0xFFB12E11),
              ),
            ),
          ],
        )
      : Row(
          children: <Widget>[
            Expanded(
              child: HeritageText(
                title,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
            ),
            HeritageText(
              bangla,
              style: context.bangla.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Color(0xFFB12E11),
              ),
            ),
          ],
        );
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.label, {this.required = false});
  final String label;
  final bool required;
  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: <InlineSpan>[
        TextSpan(text: localize(context, label)),
        if (required)
          TextSpan(
            text: ' *',
            style: TextStyle(color: Color(0xFFB12E11)),
          ),
      ],
    ),
    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
  );
}

class _TransparencyNote extends StatelessWidget {
  const _TransparencyNote();
  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Color(0x8CFFDAD3),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: Color(0xFFFFDAD3),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: ReferenceIcon('shield', size: 18, color: Color(0xFF5E1B0D)),
          ),
        ),
        SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              HeritageText(
                'Verification Transparency Note',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF5E1B0D),
                ),
              ),
              SizedBox(height: 3),
              HeritageText(
                'Submissions are marked as Unverified Community Asset immediately. Archival reviews by regional historians or Department of Archaeology (DoA) curators will upgrade status to Verified Archive.',
                style: TextStyle(
                  fontSize: 10,
                  height: 1.65,
                  color: Color(0xFF5E1B0D),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
