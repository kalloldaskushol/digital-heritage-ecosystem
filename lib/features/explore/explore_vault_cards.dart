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
    (
      id: 'places',
      label: 'Places',
      icon: 'building',
      background: Color(0xFFE8F7EF),
      foreground: Color(0xFF0B8A4B),
    ),
    (
      id: 'food',
      label: 'Food',
      icon: 'bowl',
      background: Color(0xFFFFF0EC),
      foreground: Color(0xFFE85B3C),
    ),
    (
      id: 'culture',
      label: 'Culture',
      icon: 'community',
      background: Color(0xFFEEF4FF),
      foreground: Color(0xFF2F6FD3),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final previewById = {
      for (final pillar in previewPillars ?? <HeritagePillar>[])
        pillar.id: pillar,
    };
    final minHeight = MediaQuery.sizeOf(context).width >= smBreakpoint
        ? 120.0
        : 100.0;
    return Row(
      spacing: 10,
      children: [
        for (final vault in _vaults)
          Expanded(
            child: SurfaceCard(
              radius: 16,
              child: InkWell(
                key: ValueKey('explore-vault-${vault.id}'),
                onTap: () => onOpen('/${vault.id}'),
                borderRadius: BorderRadius.circular(16),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: minHeight),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 12,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: vault.background,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: ReferenceIcon(
                              vault.icon,
                              size: 20,
                              color: vault.foreground,
                            ),
                          ),
                        ),
                        const SizedBox(height: 7),
                        HeritageText(
                          vault.label,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (previewById[vault.id] case final pillar?) ...[
                          const SizedBox(height: 3),
                          HeritageText(
                            '${pillar.count} ${localize(context, pillar.countLabel)}',
                            maxLines: 1,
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
            ),
          ),
      ],
    );
  }
}
