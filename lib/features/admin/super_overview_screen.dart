import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/account_repository.dart';
import '../../data/approval_certificate_repository.dart';
import '../../data/pilot_location_repository.dart';
import '../../data/super_admin_repository.dart';
import '../../l10n/heritage_localizations.dart';
import '../workspace/home_area_picker.dart';
import 'admin_widgets.dart';
import 'staff_approval_certificates.dart';
import 'super_admin_access.dart';

class SuperOverviewScreen extends StatelessWidget {
  const SuperOverviewScreen({super.key});
  @override
  Widget build(BuildContext context) => SuperAdminAccess(
    active: 'Overview',
    builder: (actor) => _Overview(actor: actor),
  );
}

class _Overview extends ConsumerStatefulWidget {
  const _Overview({required this.actor});
  final AccountIdentity actor;
  @override
  ConsumerState<_Overview> createState() => _OverviewState();
}

class _OverviewState extends ConsumerState<_Overview> {
  String? _area;
  Future<SuperOverview>? _totals;
  bool _defaultAreaSet = false;

  @override
  void initState() {
    super.initState();
    ref.listenManual(enabledPilotLocationsProvider, (_, next) {
      final locations = next.asData?.value;
      if (_defaultAreaSet || locations == null || locations.isEmpty) return;
      _defaultAreaSet = true;
      final location = locations.firstWhere(
        (location) => location.district?.nameEn == 'Sylhet',
        orElse: () => locations.first,
      );
      _load(location.geography['districtId']);
    }, fireImmediately: true);
  }

  void _load(String? id) => setState(() {
    _area = id;
    _totals = id == null
        ? null
        : ref.read(superAdminRepositoryProvider(widget.actor)).overview(id);
    _totals?.ignore(); // Keep the original error for the next-frame builder.
  });
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (ref.watch(approvalCertificateRepositoryProvider) != null) ...[
        StaffApprovalCertificatesButton(actor: widget.actor),
        const SizedBox(height: 16),
      ],
      AdminPanel(
        children: [
          const AdminCopy('Select a district or Upazila to load totals.'),
          const SizedBox(height: 12),
          HomeAreaPicker(
            value: _area,
            allowDistrictSelection: true,
            onChanged: _load,
          ),
          if (_area != null) ...[
            const SizedBox(height: 12),
            AdminButton('Refresh totals', onPressed: () => _load(_area)),
          ],
        ],
      ),
      const SizedBox(height: 16),
      if (_totals != null)
        FutureBuilder<SuperOverview>(
          future: _totals,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const AdminFeedback('Loading area totals…');
            }
            if (snapshot.hasError) {
              return AdminFeedback(superFeedback(snapshot.error!));
            }
            return SuperAreaChart(totals: snapshot.data!);
          },
        ),
      const SizedBox(height: 16),
      const AdminNotice(
        'Pilot area totals',
        'Registered records include unpublished candidates. Pending totals include all submitted and under-review contributions, including your own. Self-review remains forbidden in the Review Queue.',
      ),
    ],
  );
}

/// Code-native paired horizontal bars. Exact labels, including a successful
/// zero, remain readable by screen readers without relying on color/length.
class SuperAreaChart extends StatelessWidget {
  const SuperAreaChart({required this.totals, super.key});
  final SuperOverview totals;
  @override
  Widget build(BuildContext context) {
    final bn = Localizations.localeOf(context).languageCode == 'bn';
    final max = totals.rows.fold<int>(
      0,
      (n, r) => [n, r.registered, r.pending].reduce((a, b) => a > b ? a : b),
    );
    return AdminPanel(
      title: 'Registered heritage records and pending submissions',
      children: [
        const AdminCopy('Exact totals for the selected area', bold: true),
        const SizedBox(height: 12),
        const HeritageText('Registered heritage records'),
        Text(
          superNumber(context, totals.registered),
          key: const Key('super-registered-total'),
        ),
        const HeritageText('Pending submissions'),
        Text(
          superNumber(context, totals.pending),
          key: const Key('super-pending-total'),
        ),
        for (final row in totals.rows) ...[
          const SizedBox(height: 24),
          Text(
            bn ? row.nameBn : row.nameEn,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          _bar(
            context,
            row,
            'Registered heritage records',
            row.registered,
            max,
            adminDeep,
            'registered',
          ),
          const SizedBox(height: 12),
          _bar(
            context,
            row,
            'Pending submissions',
            row.pending,
            max,
            adminCoral,
            'pending',
          ),
        ],
      ],
    );
  }

  Widget _bar(
    BuildContext context,
    UpazilaTotals area,
    String label,
    int value,
    int max,
    Color color,
    String kind,
  ) => Semantics(
    label:
        '${Localizations.localeOf(context).languageCode == 'bn' ? area.nameBn : area.nameEn}, ${localize(context, label)}, ${superNumber(context, value)}',
    child: ExcludeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 12,
            runSpacing: 4,
            children: [
              HeritageText(label),
              Text(
                superNumber(context, value),
                key: Key('super-bar-$kind-${area.id}'),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Container(
            height: 18,
            decoration: BoxDecoration(
              color: const Color(0xFFEAEFEB),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: max == 0 ? 0 : value / max,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
