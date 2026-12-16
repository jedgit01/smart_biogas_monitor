import 'package:material_ui/material_ui.dart';

import '../../models/sensor_alert.dart';
import '../../services/alert_repository.dart';
import '../../theme/app_colors.dart';
import '../../widgets/alert_badge.dart';
import 'alert_details_screen.dart';

class AlertsScreen extends StatefulWidget {
  final AlertRepository? repository;

  const AlertsScreen({super.key, this.repository});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  late final AlertRepository _repository;
  late AlertCounts _counts;
  AlertFilter _selectedFilter = AlertFilter.all;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? LocalMockAlertRepository.instance;
    _counts = _repository.getCounts();
  }

  List<SensorAlert> get _visibleAlerts =>
      _repository.getAlerts(filter: _selectedFilter);

  void _refreshAlerts() {
    if (!mounted) return;
    setState(() => _counts = _repository.getCounts());
  }

  Future<void> _markAsRead(SensorAlert alert) async {
    try {
      await _repository.markAsRead(alert.id);
      _refreshAlerts();
    } on Exception {
      _showMessage('Unable to update this alert. Please try again.');
    }
  }

  Future<void> _openDetails(SensorAlert alert) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => AlertDetailsScreen(
          alert: alert,
          repository: _repository,
          onAlertChanged: _refreshAlerts,
        ),
      ),
    );
    _refreshAlerts();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final alerts = _visibleAlerts;
    return Scaffold(
      appBar: AppBar(title: const Text('Alerts')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Safety Notifications',
              style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 14),
            const _MockDataNotice(),
            const SizedBox(height: 18),
            _buildSummary(context),
            const SizedBox(height: 22),
            const Text(
              'Notification History',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            _buildFilters(),
            const SizedBox(height: 14),
            if (alerts.isEmpty)
              _EmptyAlertsState(filter: _selectedFilter)
            else
              for (final alert in alerts) ...[
                _AlertCard(
                  alert: alert,
                  onTap: () => _openDetails(alert),
                  onMarkAsRead: () => _markAsRead(alert),
                ),
                const SizedBox(height: 12),
              ],
          ],
        ),
      ),
    );
  }

  Widget _buildSummary(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 660 ? 4 : 2;
        return GridView.count(
          crossAxisCount: columns,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: columns == 4 ? 1.65 : 1.55,
          children: [
            _SummaryCard(
              key: const ValueKey('alert-summary-total'),
              title: 'Total Alerts',
              count: _counts.total,
              icon: Icons.notifications_none_rounded,
              color: AppColors.primary,
            ),
            _SummaryCard(
              key: const ValueKey('alert-summary-active'),
              title: 'Active Alerts',
              count: _counts.active,
              icon: Icons.notifications_active_outlined,
              color: AppColors.info,
            ),
            _SummaryCard(
              key: const ValueKey('alert-summary-warnings'),
              title: 'Warnings',
              count: _counts.warnings,
              icon: Icons.warning_amber_rounded,
              color: AppColors.warning,
            ),
            _SummaryCard(
              key: const ValueKey('alert-summary-critical'),
              title: 'Critical',
              count: _counts.critical,
              icon: Icons.error_outline_rounded,
              color: AppColors.danger,
            ),
          ],
        );
      },
    );
  }

  Widget _buildFilters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final filter in AlertFilter.values)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(filter.label),
                selected: _selectedFilter == filter,
                showCheckmark: false,
                selectedColor: AppColors.primary,
                backgroundColor: AppColors.surface,
                side: BorderSide(
                  color: _selectedFilter == filter
                      ? AppColors.primary
                      : AppColors.border,
                ),
                labelStyle: TextStyle(
                  color: _selectedFilter == filter
                      ? Colors.white
                      : AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
                onSelected: (_) => setState(() => _selectedFilter = filter),
              ),
            ),
        ],
      ),
    );
  }
}

class _MockDataNotice extends StatelessWidget {
  const _MockDataNotice();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, color: AppColors.primary, size: 20),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Illustrative local mock alerts only. No live sensors, safety '
              'thresholds, or push notification delivery are connected.',
              style: TextStyle(
                fontSize: 12,
                height: 1.4,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final int count;
  final IconData icon;
  final Color color;

  const _SummaryCard({
    super.key,
    required this.title,
    required this.count,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 19),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$count',
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AlertCard extends StatelessWidget {
  final SensorAlert alert;
  final VoidCallback onTap;
  final VoidCallback onMarkAsRead;

  const _AlertCard({
    required this.alert,
    required this.onTap,
    required this.onMarkAsRead,
  });

  Color get _severityColor => switch (alert.severity) {
    AlertSeverity.normal => AppColors.success,
    AlertSeverity.warning => const Color(0xFFB45309),
    AlertSeverity.critical => AppColors.danger,
  };

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: alert.status == AlertStatus.active
              ? _severityColor.withValues(alpha: 0.55)
              : AppColors.border,
        ),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: onTap,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(15, 15, 15, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: _severityColor.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          alert.sensor.icon,
                          color: _severityColor,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              alert.sensor.name,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              alert.sensor.type,
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      AlertSeverityBadge(severity: alert.severity),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${formatAlertReading(alert)} ${alert.sensor.unit}',
                    key: ValueKey('alert-reading-${alert.id}'),
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: _severityColor,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    alert.description,
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.4,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 9),
                  Text(
                    'Illustrative mock data',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary.withValues(alpha: 0.9),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(15, 0, 8, 6),
            child: Wrap(
              spacing: 6,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  formatAlertDateTime(alert.occurredAt),
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
                AlertStatusBadge(status: alert.status),
                if (!alert.isRead)
                  TextButton(
                    onPressed: onMarkAsRead,
                    child: const Text('Mark as read'),
                  )
                else
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      'Read',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyAlertsState extends StatelessWidget {
  final AlertFilter filter;

  const _EmptyAlertsState({required this.filter});

  @override
  Widget build(BuildContext context) {
    final message = switch (filter) {
      AlertFilter.all => 'No alerts to display.',
      AlertFilter.warning => 'No active warnings.',
      AlertFilter.critical => 'No active critical alerts.',
      AlertFilter.resolved => 'No resolved alerts.',
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 34),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(
            Icons.notifications_none_rounded,
            size: 38,
            color: AppColors.primary.withValues(alpha: 0.8),
          ),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Example alerts are local demo data, not live sensor notifications.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
