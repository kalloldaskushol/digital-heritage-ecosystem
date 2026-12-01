import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/pilot_location_repository.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/heritage_localizations.dart';

/// Division -> District -> Upazila choices, including before sign-in.
/// Selection is caller-owned so locale changes never reset the chosen IDs.
class HomeAreaPicker extends ConsumerStatefulWidget {
  const HomeAreaPicker({
    required this.value,
    required this.onChanged,
    this.enabled = true,
    this.fieldKey,
    this.allowDistrictSelection = false,
    this.requiredMessage,
    this.previewLocations,
    super.key,
  });
  final String? value;
  final ValueChanged<String?> onChanged;
  final bool enabled;
  final GlobalKey<FormFieldState<String>>? fieldKey;

  /// Overview and Admin assignments can select a district; citizen home areas
  /// remain Upazila-only and keep the existing required-field validation.
  final bool allowDistrictSelection;
  final String? requiredMessage;
  final List<PilotLocation>? previewLocations;
  @override
  ConsumerState<HomeAreaPicker> createState() => _HomeAreaPickerState();
}

class _HomeAreaPickerState extends ConsumerState<HomeAreaPicker> {
  String? _division, _district;

  @override
  Widget build(BuildContext context) {
    final messages = AppLocalizations.of(context);
    final preview = widget.previewLocations;
    final locations = preview == null
        ? ref.watch(enabledPilotLocationsProvider)
        : AsyncData(preview);
    final all = locations.asData?.value ?? <PilotLocation>[];
    final selected = all
        .where(
          (value) =>
              value.id == widget.value ||
              (widget.allowDistrictSelection &&
                  value.geography['districtId'] == widget.value),
        )
        .firstOrNull;
    final divisionId = _division ?? selected?.geography['divisionId'];
    final districtId = _district ?? selected?.geography['districtId'];
    final bn = Localizations.localeOf(context).languageCode == 'bn';
    return FormField<String>(
      key: widget.fieldKey,
      initialValue: widget.value,
      validator: (_) =>
          widget.value == null ||
              !all.any(
                (value) =>
                    value.id == widget.value ||
                    (widget.allowDistrictSelection &&
                        value.geography['districtId'] == widget.value),
              )
          ? widget.requiredMessage ?? messages.homeAreaRequired
          : null,
      builder: (field) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (locations.isLoading)
            Semantics(
              liveRegion: true,
              child: Text(messages.homeLocationsLoading),
            )
          else if (locations.hasError || all.isEmpty) ...[
            Semantics(
              liveRegion: true,
              child: Text(
                messages.homeLocationsError,
                key: const Key('home-locations-error'),
              ),
            ),
            TextButton(
              key: const Key('home-locations-retry'),
              onPressed: widget.enabled
                  ? () => ref.invalidate(enabledPilotLocationsProvider)
                  : null,
              child: Text(messages.homeLocationsRetry),
            ),
          ] else ...[
            _level(
              'division',
              localize(context, 'Division'),
              divisionId,
              {
                for (final value in all)
                  value.division!.id: bn
                      ? value.division!.nameBn
                      : value.division!.nameEn,
              },
              (value) {
                setState(() {
                  _division = value;
                  _district = null;
                });
                field.didChange(null);
                widget.onChanged(null);
              },
            ),
            const SizedBox(height: 12),
            _level(
              'district',
              localize(context, 'District'),
              districtId,
              {
                for (final value in all.where(
                  (v) => v.geography['divisionId'] == divisionId,
                ))
                  value.district!.id: bn
                      ? value.district!.nameBn
                      : value.district!.nameEn,
              },
              (value) {
                setState(() => _district = value);
                final selected = widget.allowDistrictSelection ? value : null;
                field.didChange(selected);
                widget.onChanged(selected);
              },
            ),
            const SizedBox(height: 12),
            _level(
              'upazila',
              localize(context, 'Upazila'),
              widget.value,
              {
                if (widget.allowDistrictSelection && districtId != null)
                  districtId: localize(context, 'All Upazilas'),
                for (final value in all.where(
                  (v) => v.geography['districtId'] == districtId,
                ))
                  value.id: bn ? value.nameBn : value.nameEn,
              },
              (value) {
                field.didChange(value);
                widget.onChanged(value);
              },
            ),
          ],
          if (field.hasError)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  field.errorText!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _level(
    String id,
    String label,
    String? selected,
    Map<String, String> items,
    ValueChanged<String?> onChanged,
  ) => DropdownButtonFormField<String>(
    key: ValueKey('home-$id-${items.keys.join('-')}'),
    initialValue: items.containsKey(selected) ? selected : null,
    isExpanded: true,
    isDense: false,
    itemHeight: null,
    selectedItemBuilder: (_) => [
      for (final label in items.values) Text(label, softWrap: true),
    ],
    decoration: InputDecoration(
      labelText: label,
      contentPadding: const EdgeInsets.all(14),
    ),
    items: [
      for (final entry in items.entries)
        DropdownMenuItem(
          value: entry.key,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(entry.value, softWrap: true),
          ),
        ),
    ],
    onChanged: widget.enabled && items.isNotEmpty ? onChanged : null,
  );
}
