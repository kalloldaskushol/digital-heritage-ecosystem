import 'package:crypto/crypto.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/contribution_repository.dart';
import '../../data/evidence_picker.dart';
import '../../data/models.dart';
import '../../l10n/heritage_localizations.dart';
import '../workspace/account_contributions.dart';
import '../workspace/workspace_widgets.dart';

class AccountContributionPanel extends ConsumerWidget {
  const AccountContributionPanel({
    required this.draft,
    required this.placeType,
    required this.attachments,
    required this.onLoad,
    required this.onLock,
    required this.onUploaded,
    this.submissionId,
    super.key,
  });
  final ContributionDraft Function() draft;
  final String Function() placeType;
  final List<FieldAttachment> attachments;
  final void Function(OwnSubmission item, String owner) onLoad;
  final ValueChanged<bool> onLock;
  final ValueChanged<XFile> onUploaded;
  final String? submissionId;
  @override
  Widget build(BuildContext context, WidgetRef ref) => ContributionAccountGate(
    next: submissionId == null ? '/add' : '/add?submission=$submissionId',
    builder: (owner) => _AccountEditor(
      key: ValueKey('$owner:$submissionId'),
      owner: owner,
      submissionId: submissionId,
      draft: draft,
      placeType: placeType,
      attachments: attachments,
      onLoad: onLoad,
      onLock: onLock,
      onUploaded: onUploaded,
    ),
  );
}

class _AccountEditor extends ConsumerStatefulWidget {
  const _AccountEditor({
    required this.owner,
    required this.draft,
    required this.placeType,
    required this.attachments,
    required this.onLoad,
    required this.onLock,
    required this.onUploaded,
    this.submissionId,
    super.key,
  });
  final String owner;
  final String? submissionId;
  final ContributionDraft Function() draft;
  final String Function() placeType;
  final List<FieldAttachment> attachments;
  final void Function(OwnSubmission, String) onLoad;
  final ValueChanged<bool> onLock;
  final ValueChanged<XFile> onUploaded;
  @override
  ConsumerState<_AccountEditor> createState() => _AccountEditorState();
}

class _AccountEditorState extends ConsumerState<_AccountEditor> {
  late final _repository = ref.read(
    contributionRepositoryProvider(widget.owner),
  );
  late final _mutation = ContributionMutation(_repository);
  final _history = TextEditingController();
  OwnSubmission? _own;
  List<PilotLocation> _locations = [];
  String? _locationId, _loadError, _feedback;
  bool _loading = true, _busy = false, _conflict = false;
  Future<void> Function()? _retry;
  bool get _locked =>
      _busy || _retry != null || _own?.revision.state.editable == false;
  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _history.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final locations = await _repository.locations();
      final own = widget.submissionId == null
          ? null
          : await _repository.read(widget.submissionId!);
      if (!mounted) return;
      setState(() {
        _locations = locations;
        _own = own;
        _locationId = own?.content.geography?['upazilaId'];
        _history.text = own?.content.history ?? '';
      });
      if (own != null) widget.onLoad(own, widget.owner);
    } on Object catch (e) {
      if (mounted) setState(() => _loadError = contributionFeedback(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  ContributionContent _content({bool complete = false}) {
    final draft = widget.draft();
    final location = _locations.where((v) => v.id == _locationId).firstOrNull;
    final content = ContributionContent(
      category: switch (draft.pillar) {
        'food' => 'FOOD',
        'culture' => 'CULTURE',
        _ => 'PLACE',
      },
      placeType: draft.pillar == 'places' ? widget.placeType() : null,
      title: draft.title,
      description: draft.description,
      geography: location?.geography,
      localArea: draft.landmark,
      history: _history.text,
      hasTraditionBearer: draft.hasTraditionBearer,
      traditionBearer: draft.traditionBearer,
      mediaIds: _own?.content.mediaIds ?? [],
    );
    content.validate(complete: complete);
    return content;
  }

  Future<void> _saveContent(ContributionContent content, String locale) async {
    final old = _own;
    final result = await _mutation.send(
      old == null ? 'create_submission_draft' : 'update_submission_draft',
      {
        if (old == null) 'p_locale': locale,
        if (old != null) ...{
          'p_id': old.revision.id,
          'p_version': old.revision.version,
        },
        'p_content': content.toJson(),
      },
      SubmissionVersion.fromJson,
    );
    if (!mounted) return;
    setState(
      () => _own = OwnSubmission(
        result,
        content,
        old?.citizenMessages ?? const [],
      ),
    );
  }

  Future<void> _run(
    Future<void> Function() action, {
    bool retryOnError = false,
  }) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _feedback = null;
    });
    widget.onLock(true);
    try {
      await action();
      if (mounted) setState(() => _retry = null);
    } on Object catch (e) {
      if (mounted) {
        setState(() {
          _feedback = contributionFeedback(e);
          if (_mutation.uncertain || retryOnError) {
            _retry = action;
          }
          if (e is ContributionFailure && e.code == 'VERSION_CONFLICT') {
            _conflict = true;
          }
        });
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        widget.onLock(_retry != null || _own?.revision.state.editable == false);
      }
    }
  }

  Future<void> _save({bool submit = false}) async {
    if (_locked || _conflict) return;
    ContributionContent content;
    try {
      content = _content(complete: submit);
    } on Object catch (e) {
      setState(() => _feedback = contributionFeedback(e));
      return;
    }
    if (submit) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const HeritageText('Submit contribution for review?'),
          content: const HeritageText(
            'Only the saved text and explicitly uploaded private evidence will be sent for review. This does not verify or publish a heritage record.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const HeritageText('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const HeritageText('Submit for Review'),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
    }
    if (!mounted) return;
    final locale = ref.read(localeProvider)?.languageCode ?? 'en';
    var saved = false;
    await _run(() async {
      if (!saved) {
        await _saveContent(content, locale);
        saved = true;
      }
      if (!mounted) return;
      if (submit) {
        final current = _own!;
        final result = await _mutation.send('transition_submission', {
          'p_id': current.revision.id,
          'p_version': current.revision.version,
          'p_next': 'SUBMITTED',
          'p_citizen_message': '',
          'p_internal_note': '',
        }, SubmissionVersion.fromJson);
        if (!mounted) return;
        setState(
          () => _own = OwnSubmission(
            result,
            current.content,
            current.citizenMessages,
          ),
        );
      }
      setState(
        () => _feedback = submit
            ? 'Contribution submitted for review with its explicitly uploaded private evidence, if any. It is not verified or published.'
            : 'Text draft saved to your account. Your offline draft and attachments were not removed.',
      );
    });
  }

  Future<void> _remove(PrivateEvidence media) => _run(() async {
    final old = _own!;
    final result = await _mutation.send('abandon_evidence_upload', {
      'p_id': media.id,
      'p_version': media.version,
      'p_submission_version': old.revision.version,
    }, EvidenceResult.fromJson);
    if (!mounted) return;
    final data = old.content.toJson();
    data['mediaIds'] = old.content.mediaIds
        .where((id) => id != media.id)
        .toList();
    setState(
      () => _own = OwnSubmission(
        result.submission,
        ContributionContent.fromJson(data),
        old.citizenMessages,
      ),
    );
  });

  Future<void> _upload(XFile file) async {
    if (_locked || _own == null || _conflict) return;
    if (_own!.content.mediaIds.length >= 3) {
      setState(
        () => _feedback = contributionFeedback(
          const ContributionFailure('MEDIA_LIMIT'),
        ),
      );
      return;
    }
    final metadata = await showDialog<_UploadDetails>(
      context: context,
      builder: (_) => const _EvidenceDetailsDialog(),
    );
    if (metadata == null || !mounted) return;
    try {
      final length = await file.length();
      if (length < 1 ||
          length > evidenceByteLimit ||
          file.name.runes.length > 200 ||
          RegExp(r'[/\\\x00-\x1f\x7f]').hasMatch(file.name)) {
        throw const ContributionFailure('INVALID_FILE');
      }
      final bytes = await file.readAsBytes();
      final mime = evidenceMimeForName(file.name),
          checksum = sha256.convert(bytes).toString();
      checkEvidenceBytes(bytes, mime, length, checksum);
      if (!mounted) return;
      final old = _own!;
      PrivateEvidence? reservation;
      var uploaded = false;
      await _run(() async {
        reservation ??= await _mutation.send('reserve_evidence_upload', {
          'p_submission_id': old.revision.id,
          'p_version': old.revision.version,
          'p_metadata': {
            'name': file.name,
            'mimeType': mime,
            'bytes': bytes.length,
            'sha256': checksum,
            'description': metadata.description,
            'creator': metadata.creator,
            'privateConsent': true,
          },
        }, PrivateEvidence.fromJson);
        if (!mounted) return;
        if (!uploaded) {
          await _repository.upload(reservation!, bytes);
          uploaded = true;
        }
        if (!mounted) return;
        final result = await _mutation.send('complete_evidence_upload', {
          'p_id': reservation!.id,
          'p_version': reservation!.submissionVersion,
        }, EvidenceResult.fromJson);
        if (!mounted) return;
        final content = old.content.toJson();
        content['mediaIds'] = [...old.content.mediaIds, result.media.id];
        setState(() {
          _own = OwnSubmission(
            result.submission,
            ContributionContent.fromJson(content),
            old.citizenMessages,
          );
          _feedback =
              'Private evidence saved to this account draft. It is unverified and not published.';
        });
        widget.onUploaded(file);
      }, retryOnError: true);
    } on Object catch (e) {
      if (mounted) setState(() => _feedback = contributionFeedback(e));
    }
  }

  @override
  Widget build(BuildContext context) => WorkspaceCard(
    title: 'Account Contributions',
    children: [
      const WorkspaceCopy(
        'Your offline draft stays on this device. Signing in does not upload it.',
      ),
      if (_loading)
        const WorkspaceCopy('Loading contribution…')
      else if (_loadError != null) ...[
        WorkspaceCopy(_loadError!),
        WorkspaceButton('Retry account connection', onPressed: _load),
      ] else ...[
        if (_own != null) ...[
          HeritageText(
            _own!.revision.state.label,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          LiteralContributionText(_own!.revision.id),
        ],
        if (_own?.revision.state.editable != false) ...[
          const HeritageText('Account pilot location'),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            key: ValueKey(_locationId),
            isExpanded: true,
            initialValue: _locations.any((v) => v.id == _locationId)
                ? _locationId
                : null,
            hint: const HeritageText('Choose an enabled pilot location'),
            items: [
              for (final location in _locations)
                DropdownMenuItem(
                  value: location.id,
                  child: Text(
                    ref.watch(localeProvider)?.languageCode == 'bn'
                        ? location.nameBn
                        : location.nameEn,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: _locked
                ? null
                : (value) => setState(() => _locationId = value),
          ),
          const SizedBox(height: 12),
          const HeritageText('Historical context (optional)'),
          TextField(
            controller: _history,
            enabled: !_locked,
            minLines: 2,
            maxLines: 5,
            maxLength: 20000,
            decoration: InputDecoration(
              labelText: localize(context, 'Historical context (optional)'),
            ),
          ),
          WorkspaceButton(
            'Save account draft',
            primary: true,
            onPressed: _locked || _conflict ? null : () => _save(),
          ),
          if (_own != null) ...[
            const WorkspaceCopy('Upload selected file privately'),
            const WorkspaceCopy(
              'JPEG, PNG, WebP, MP3, WAV, OGG, M4A, MP4 or WebM · Maximum 5 MiB. Basic file checks are not malware scanning or heritage verification.',
            ),
            for (final item in widget.attachments.where((v) => v.file != null))
              OutlinedButton(
                onPressed: _locked || _conflict
                    ? null
                    : () => _upload(item.file!),
                child: Text(
                  '${localize(context, 'Upload privately')}: ${item.name}',
                  softWrap: true,
                ),
              ),
            AccountEvidenceList(
              key: ValueKey('${_own!.revision.id}:${_own!.revision.version}'),
              owner: widget.owner,
              submissionId: _own!.revision.id,
              attachedIds: _own!.content.mediaIds,
              onRemove: _locked || _conflict ? null : _remove,
            ),
          ],
          WorkspaceButton(
            _own?.revision.state == ContributionState.changesRequested
                ? 'Resubmit for Review'
                : 'Submit for Review',
            primary: true,
            onPressed: _locked || _conflict ? null : () => _save(submit: true),
          ),
        ],
        if (_busy) const WorkspaceCopy('Please wait…'),
        if (_feedback != null)
          Semantics(liveRegion: true, child: WorkspaceCopy(_feedback!)),
        if (_retry != null)
          WorkspaceButton(
            'Retry pending request',
            primary: true,
            onPressed: _busy ? null : () => _run(_retry!, retryOnError: true),
          ),
        if (_own != null)
          WorkspaceButton(
            'View Submission Status',
            onPressed: () =>
                context.push('/submission-status?id=${_own!.revision.id}'),
          ),
        WorkspaceButton(
          'My Submissions',
          onPressed: () => context.push('/my-submissions'),
        ),
      ],
    ],
  );
}

class _UploadDetails {
  const _UploadDetails(this.description, this.creator);
  final String description, creator;
}

class _EvidenceDetailsDialog extends StatefulWidget {
  const _EvidenceDetailsDialog();
  @override
  State<_EvidenceDetailsDialog> createState() => _EvidenceDetailsDialogState();
}

class _EvidenceDetailsDialogState extends State<_EvidenceDetailsDialog> {
  final _description = TextEditingController(),
      _creator = TextEditingController();
  bool _consent = false;
  @override
  void dispose() {
    _description.dispose();
    _creator.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: const HeritageText('Upload selected file privately'),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          controller: _description,
          maxLength: 1000,
          minLines: 2,
          maxLines: 4,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: localize(context, 'Evidence description'),
          ),
        ),
        TextField(
          controller: _creator,
          maxLength: 200,
          decoration: InputDecoration(
            labelText: localize(context, 'Photographer or recorder (optional)'),
          ),
        ),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          value: _consent,
          onChanged: (v) => setState(() => _consent = v ?? false),
          title: const HeritageText(
            'I have permission to share this file privately with the pilot and its assigned Admins. This is not public publication or a verified license.',
          ),
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const HeritageText('Cancel'),
      ),
      FilledButton(
        onPressed: !_consent || _description.text.trim().isEmpty
            ? null
            : () => Navigator.pop(
                context,
                _UploadDetails(_description.text, _creator.text),
              ),
        child: const HeritageText('Upload privately'),
      ),
    ],
  );
}
