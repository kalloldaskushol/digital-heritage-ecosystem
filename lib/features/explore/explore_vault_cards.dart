import 'package:flutter/material.dart';

import '../../core/heritage_theme.dart';
import '../../data/models.dart';
import '../../l10n/heritage_localizations.dart';
import '../shared/app_chrome.dart';
import '../shared/reference_icon.dart';

class ExploreVaultCards extends StatelessWidget {
  const ExploreVaultCards({
    required this.onOpen,
    this.previewPillars,
    super.key,
  });

  final ValueChanged<String> onOpen;
  final List<HeritagePillar>? previewPillars;

  static const _vaults = [
    (id: 'places', label: 'Places', icon: 'building'),
    (id: 'food', label: 'Food', icon: 'bowl'),
    (id: 'culture', label: 'Culture', icon: 'community'),
  ];

  @override
  Widget build(BuildContext context) {
    final previewById = {
      for (final pillar in previewPillars ?? <HeritagePillar>[])
        pillar.id: pillar,
    };
    final wide = MediaQuery.sizeOf(context).width >= smBreakpoint;
    final medallionSize = wide ? 64.0 : 54.0;
    return Row(
      spacing: 10,
      children: [
        for (final vault in _vaults)
          Expanded(
            child: InkWell(
              key: ValueKey('explore-vault-${vault.id}'),
              onTap: () => onOpen('/${vault.id}'),
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 10,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: medallionSize,
                      height: medallionSize,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFFFFF7EF),
                        border: Border.all(color: const Color(0xFFDAB6A3)),
                      ),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFFF9E4D8),
                          border: Border.all(color: const Color(0xFFE8C7B5)),
                        ),
                        child: Center(
                          child: ReferenceIcon(
                            vault.icon,
                            size: wide ? 25 : 23,
                            color: const Color(0xFF9D361D),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    HeritageText(
                      vault.label,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: context.heritage.heritageDeep,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (previewById[vault.id] case final pillar?) ...[
                      const SizedBox(height: 3),
                      HeritageText(
                        '${pillar.count} ${localize(context, pillar.countLabel)}',
                        maxLines: 1,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          color: context.heritage.terracotta,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
