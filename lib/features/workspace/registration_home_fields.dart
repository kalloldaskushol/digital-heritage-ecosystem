import 'package:flutter/material.dart';

import '../../data/pilot_location_repository.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/heritage_localizations.dart';
import 'home_area_picker.dart';

class RegistrationHomeFields extends StatelessWidget {
  const RegistrationHomeFields({
    required this.isBangladeshi,
    required this.onNationalityChanged,
    required this.homeUpazilaId,
    required this.onHomeUpazilaChanged,
    this.enabled = true,
    this.preview = false,
    super.key,
  });

  final bool? isBangladeshi;
  final ValueChanged<bool?> onNationalityChanged;
  final String? homeUpazilaId;
  final ValueChanged<String?> onHomeUpazilaChanged;
  final bool enabled, preview;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      DropdownButtonFormField<bool>(
        key: const Key('registration-nationality'),
        initialValue: isBangladeshi,
        isExpanded: true,
        isDense: false,
        itemHeight: null,
        decoration: InputDecoration(
          labelText: localize(context, 'Are you Bangladeshi?'),
        ),
        items: const [
          DropdownMenuItem(value: true, child: HeritageText('Yes')),
          DropdownMenuItem(value: false, child: HeritageText('No')),
        ],
        validator: (value) =>
            value == null ? localize(context, 'Select Yes or No.') : null,
        onChanged: enabled ? onNationalityChanged : null,
      ),
      if (isBangladeshi == true) ...[
        const SizedBox(height: 16),
        Text(
          AppLocalizations.of(context).homeUpazila,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        HomeAreaPicker(
          value: homeUpazilaId,
          enabled: enabled,
          onChanged: onHomeUpazilaChanged,
          previewLocations: preview ? _previewLocations : null,
        ),
      ],
    ],
  );
}

// Preview forms use sample IDs and never submit to an account repository.
const _division = PilotLocationName(
  'preview-division',
  'Sylhet Division',
  'সিলেট বিভাগ',
);
const _sylhet = PilotLocationName('preview-sylhet', 'Sylhet', 'সিলেট');
const _moulvibazar = PilotLocationName(
  'preview-moulvibazar',
  'Moulvibazar',
  'মৌলভীবাজার',
);

final _previewLocations = List<PilotLocation>.unmodifiable([
  for (final (code, english, bangla, district) in const [
    ('jaintiapur', 'Jaintiapur', 'জৈন্তাপুর', _sylhet),
    ('gowainghat', 'Gowainghat', 'গোয়াইনঘাট', _sylhet),
    ('sylhet-sadar', 'Sylhet Sadar', 'সিলেট সদর', _sylhet),
    ('sreemangal', 'Sreemangal', 'শ্রীমঙ্গল', _moulvibazar),
    ('kulaura', 'Kulaura', 'কুলাউড়া', _moulvibazar),
  ])
    PilotLocation(
      id: 'preview-$code',
      code: code,
      nameEn: english,
      nameBn: bangla,
      division: _division,
      district: district,
      geography: {
        'divisionId': _division.id,
        'districtId': district.id,
        'upazilaId': 'preview-$code',
      },
    ),
]);
