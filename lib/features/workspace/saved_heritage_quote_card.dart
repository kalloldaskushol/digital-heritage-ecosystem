import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/heritage_theme.dart';
import '../../l10n/generated/app_localizations.dart';
import '../shared/app_chrome.dart';
import 'workspace_widgets.dart';

class SavedHeritageQuoteCard extends StatelessWidget {
  const SavedHeritageQuoteCard({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return ContentWidth(
      maxWidth: 560,
      child: SizedBox(
        width: double.infinity,
        child: WorkspaceCard(
          backgroundColor: const Color(0xFFFAF5EA),
          title: strings.registryEmptyHeading,
          center: true,
          leading: const WorkspaceEmblem('bookmark', size: 48),
          children: [
            Text(
              strings.registryEmptyQuote,
              textAlign: TextAlign.center,
              style: context.serif.copyWith(
                color: context.heritage.heritage,
                fontSize: 18,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 16),
            WorkspaceCopy(strings.registryEmptyHint, center: true),
            const SizedBox(height: 20),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 280),
              child: WorkspaceButton(
                'Explore Heritage',
                icon: 'arrow-right',
                primary: true,
                onPressed: () => context.go('/'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
