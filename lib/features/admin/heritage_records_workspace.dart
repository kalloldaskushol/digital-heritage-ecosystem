import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/contribution_repository.dart';
import '../../data/admin_records.dart';
import '../../data/providers.dart';
import '../shared/app_chrome.dart';
import 'admin_routes.dart';
import 'admin_widgets.dart';
import 'connected_record_widgets.dart';
import 'connected_records_screen.dart';
import 'edit_heritage_record_screen.dart';
import 'heritage_records_screen.dart';
import 'records_widgets.dart';

/// One route for the live workspace and an explicitly separated sample source.
class HeritageRecordsWorkspace extends ConsumerWidget {
  const HeritageRecordsWorkspace({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uri = GoRouterState.of(context).uri;
    if (ref.watch(contributionGatewayProvider) != null &&
        uri.queryParameters['source'] != 'demo') {
      return const ConnectedRecordsScreen();
    }
    // Loading/error scaffolds must stay outside the unbounded embedded panels.
    return AdminRecordsGate(
      builder: (context, records) => CatalogGate(
        builder: (context, heritage) =>
            _DemoRecordsWorkspace(selection: RecordSelection.fromUri(uri)),
      ),
    );
  }
}

class _DemoRecordsWorkspace extends ConsumerStatefulWidget {
  const _DemoRecordsWorkspace({required this.selection});
  final RecordSelection selection;
  @override
  ConsumerState<_DemoRecordsWorkspace> createState() =>
      _DemoRecordsWorkspaceState();
}

class _DemoRecordsWorkspaceState extends ConsumerState<_DemoRecordsWorkspace> {
  final _scroll = ScrollController();
  Widget? _actions;
  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant _DemoRecordsWorkspace oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selection.id != widget.selection.id ||
        oldWidget.selection.editing != widget.selection.editing) {
      _actions = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _scroll.hasClients) _scroll.jumpTo(0);
      });
    }
  }

  void _directory() =>
      context.go(recordsDirectoryPath(GoRouterState.of(context).uri));
  @override
  Widget build(BuildContext context) {
    final selected = widget.selection;
    return PopScope(
      canPop: selected.id == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _directory();
      },
      child: AdminScaffold(
        active: 'Heritage Records',
        scrollController: _scroll,
        bottomActions: _actions == null
            ? null
            : Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.viewInsetsOf(context).bottom,
                ),
                child: _actions,
              ),
        footer: const RecordsFooter(),
        footerNotice: const RecordsFooterNotice(),
        onDeferred: (_) {},
        children: [
          if (ref.watch(contributionGatewayProvider) != null)
            const RecordSourceNavigation(account: false),
          Offstage(
            offstage: selected.id != null,
            child: const HeritageRecordsScreen(embedded: true),
          ),
          if (selected.id != null) ...[
            if (selected.rawVersion != null)
              const AdminNotice(
                'Sample revision history is not connected.',
                'Changes stay in this screen only. No record will be updated or published.',
              ),
            if (selected.editing)
              EditHeritageRecordScreen(
                key: ValueKey(selected.id),
                recordId: selected.id!,
                embedded: true,
                scrollController: _scroll,
                onActionsChanged: (actions) {
                  if (mounted) setState(() => _actions = actions);
                },
              )
            else
              _DemoRecordDetail(id: selected.id!),
          ],
        ],
      ),
    );
  }
}

class _DemoRecordDetail extends ConsumerWidget {
  const _DemoRecordDetail({required this.id});
  final String id;
  @override
  Widget build(BuildContext context, WidgetRef ref) => AdminRecordsGate(
    builder: (context, records) {
      final record = records.find(id);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RecordButton(
            'Back to Heritage Records',
            icon: 'arrow-left',
            onPressed: () =>
                context.go(recordsDirectoryPath(GoRouterState.of(context).uri)),
          ),
          const SizedBox(height: 16),
          if (record == null)
            const AdminPanel(
              title: 'Heritage record not available',
              children: [],
            )
          else ...[
            SizedBox(
              height: 240,
              child: HeritageAssetImage(
                image: ref
                    .watch(catalogProvider)
                    .requireValue
                    .images[record.imageId]!,
                fit: record.imageFit == 'contain'
                    ? BoxFit.contain
                    : BoxFit.cover,
              ),
            ),
            const SizedBox(height: 16),
            AdminPanel(
              title: record.fields[RecordField.title],
              children: [
                RecordPillarBadge(record.pillar),
                const SizedBox(height: 12),
                AdminCopy(record.location),
                const SizedBox(height: 12),
                RecordStatusBadge(record.status),
                for (final field in RecordField.values) ...[
                  const SizedBox(height: 16),
                  AdminCopy(field.label, bold: true),
                  Text(record.fields[field]),
                ],
              ],
            ),
            const SizedBox(height: 16),
            const AdminNotice(
              'Sample revision history is not connected.',
              'Changes stay in this screen only. No record will be updated or published.',
            ),
            RecordButton(
              'Edit Preview',
              icon: 'edit',
              onPressed: () => context.go(
                recordWorkspacePath(id, demo: true, editing: true),
              ),
            ),
          ],
        ],
      );
    },
  );
}
