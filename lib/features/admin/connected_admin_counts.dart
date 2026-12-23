import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_route_observer.dart';
import '../../data/account_repository.dart';
import '../../data/admin_dashboard_repository.dart';
import '../../l10n/heritage_localizations.dart';
import 'admin_widgets.dart';

class ConnectedAdminCounts extends ConsumerStatefulWidget {
  const ConnectedAdminCounts({required this.actor, super.key});
  final AccountIdentity actor;
  @override
  ConsumerState<ConnectedAdminCounts> createState() =>
      _ConnectedAdminCountsState();
}

class _ConnectedAdminCountsState extends ConsumerState<ConnectedAdminCounts>
    with RouteAware {
  PageRoute<dynamic>? _route;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute<dynamic> && route != _route) {
      appRouteObserver.unsubscribe(this);
      _route = route;
      appRouteObserver.subscribe(this, route);
    }
  }

  @override
  void didPopNext() => _refresh();

  void _refresh() => ref.invalidate(adminDashboardCountsProvider(widget.actor));

  @override
  void dispose() {
    appRouteObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final totals = ref.watch(adminDashboardCountsProvider(widget.actor));
    return AdminPanel(
      children: [
        Row(
          children: [
            const Expanded(child: AdminHeading('Live dashboard totals')),
            IconButton(
              key: const Key('refresh-admin-totals'),
              tooltip: localize(context, 'Refresh totals'),
              icon: const Icon(Icons.refresh),
              onPressed: totals.isLoading ? null : _refresh,
            ),
          ],
        ),
        const SizedBox(height: 12),
        const AdminCopy(
          'Totals cover your authorized areas, not just the current queue page. Registered records include unpublished candidates.',
        ),
        const SizedBox(height: 16),
        totals.when(
          skipLoadingOnRefresh: false,
          skipLoadingOnReload: false,
          loading: () => const AdminFeedback('Loading dashboard totals…'),
          error: (_, _) => const AdminFeedback(
            'Dashboard totals could not be confirmed. Refresh totals or check account access. No zero has been assumed.',
          ),
          data: (counts) => IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                Expanded(
                  child: _Count(
                    label: 'Registered heritage records',
                    value: counts.registeredHeritageRecords,
                    valueKey: 'registered-heritage-total',
                  ),
                ),
                Expanded(
                  child: _Count(
                    label: 'Pending submissions',
                    value: counts.pendingSubmissions,
                    valueKey: 'pending-submissions-total',
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Count extends StatelessWidget {
  const _Count({
    required this.label,
    required this.value,
    required this.valueKey,
  });
  final String label, valueKey;
  final int? value;
  @override
  Widget build(BuildContext context) => AdminPanel(
    key: Key('$valueKey-card'),
    radius: 12,
    color: adminBlue,
    children: [
      AdminCopy(label, bold: true),
      const SizedBox(height: 8),
      const Spacer(),
      if (value == null)
        const AdminCopy('No permission assigned for this total.')
      else
        Semantics(
          liveRegion: true,
          child: Text(
            // Locale changes presentation only, never the count or its keys.
            Localizations.localeOf(context).languageCode == 'bn'
                ? value.toString().replaceAllMapped(
                    RegExp('[0-9]'),
                    (m) => '০১২৩৪৫৬৭৮৯'[int.parse(m[0]!)],
                  )
                : '$value',
            key: Key(valueKey),
            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
          ),
        ),
    ],
  );
}
