import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/heritage_theme.dart';
import '../../data/home_upazila_repository.dart';
import '../../l10n/generated/app_localizations.dart';
import 'home_area_picker.dart';
import 'workspace_widgets.dart';

/// Re-created on entry, keyed by signed-in owner. Never caches one person's
/// private profile for another account or substitutes null for a read failure.
class ProfileHomeArea extends ConsumerStatefulWidget {
  const ProfileHomeArea({required this.owner, super.key});
  final String owner;
  @override
  ConsumerState<ProfileHomeArea> createState() => _ProfileHomeAreaState();
}

class _ProfileHomeAreaState extends ConsumerState<ProfileHomeArea> {
  final _form = GlobalKey<FormState>();
  late Future<HomeUpazila?> _loaded;
  String? _selection;
  bool _editing = false, _saving = false, _saved = false, _failed = false;
  HomeUpazilaRepository get _repository =>
      ref.read(homeUpazilaRepositoryProvider(widget.owner));
  @override
  void initState() {
    super.initState();
    _loaded = _repository.read();
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _saved = false;
      _failed = false;
    });
    try {
      final result = await _repository.update(_selection!);
      if (!mounted) return;
      setState(() {
        _loaded = Future.value(result);
        _editing = false;
        _saved = true;
      });
    } on Object {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = AppLocalizations.of(context);
    return WorkspaceCard(
      title: m.homeUpazila,
      leading: const WorkspaceEmblem('location', size: 48),
      description: m.homeAreaOnlyProfile,
      backgroundColor: const Color(0xFFF5F8F5),
      children: [
        FutureBuilder<HomeUpazila?>(
          future: _loaded,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return Text(m.homeAreaLoading);
            }
            if (snapshot.hasError) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(m.homeAreaReadError),
                  WorkspaceButton(
                    m.homeAreaRetry,
                    onPressed: () => setState(() {
                      _loaded = _repository.read();
                    }),
                  ),
                ],
              );
            }
            final home = snapshot.data;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: context.heritage.heritageSoft),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      Text(
                        home == null
                            ? m.homeAreaUnset
                            : Localizations.localeOf(context).languageCode ==
                                  'bn'
                            ? home.location.nameBn
                            : home.location.nameEn,
                        key: const Key('profile-home-value'),
                        style: context.serif.copyWith(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (home?.location.district case final district?)
                        Text(
                          Localizations.localeOf(context).languageCode == 'bn'
                              ? district.nameBn
                              : district.nameEn,
                        ),
                      if (home != null && !home.selectable)
                        Text(m.homeAreaDisabled),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                if (_editing)
                  Form(
                    key: _form,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        HomeAreaPicker(
                          value: _selection,
                          enabled: !_saving,
                          onChanged: (value) =>
                              setState(() => _selection = value),
                        ),
                        const SizedBox(height: 16),
                        WorkspaceButton(
                          _saving ? m.homeAreaSaving : m.homeAreaSave,
                          buttonKey: const Key('profile-home-save'),
                          primary: true,
                          onPressed: _saving ? null : _save,
                        ),
                        WorkspaceButton(
                          m.homeAreaCancel,
                          onPressed: _saving
                              ? null
                              : () => setState(() {
                                  _editing = false;
                                  _failed = false;
                                }),
                        ),
                      ],
                    ),
                  )
                else
                  WorkspaceButton(
                    home == null ? 'Choose area' : 'Change area',
                    icon: 'edit',
                    buttonKey: const Key('profile-home-edit'),
                    onPressed: () => setState(() {
                      _selection = home?.selectable == true
                          ? home!.location.id
                          : null;
                      _editing = true;
                      _saved = false;
                    }),
                  ),
              ],
            );
          },
        ),
        if (_saved)
          Semantics(
            liveRegion: true,
            child: Text(m.homeAreaSaved, key: const Key('profile-home-saved')),
          ),
        if (_failed)
          Semantics(liveRegion: true, child: Text(m.homeAreaSaveError)),
      ],
    );
  }
}
