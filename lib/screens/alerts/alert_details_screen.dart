import 'package:material_ui/material_ui.dart';

import '../../models/sensor_alert.dart';
import '../../services/alert_repository.dart';
import '../../theme/app_colors.dart';
import '../../widgets/alert_badge.dart';

class AlertDetailsScreen extends StatefulWidget {
  final SensorAlert alert;
  final AlertRepository repository;
  final VoidCallback onAlertChanged;

  const AlertDetailsScreen({
    super.key,
    required this.alert,
    required this.repository,
    required this.onAlertChanged,
  });

  @override
  State<AlertDetailsScreen> createState() => _AlertDetailsScreenState();
}

class _AlertDetailsScreenState extends State<AlertDetailsScreen> {
  late SensorAlert _alert;
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    _alert = widget.alert;
  }

  Future<void> _markAsRead() async {
    await _updateAlert(
      update: () => widget.repository.markAsRead(_alert.id),
      successMessage: 'Alert marked as read locally.',
    );
  }

  Future<void> _resolveAlert() async {
    await _updateAlert(
      update: () => widget.repository.resolveAlert(_alert.id),
      successMessage: 'Alert resolved in the local demo.',
    );
  }

  Future<void> _updateAlert({
    required Future<void> Function() update,
    required String successMessage,
  }) async {
    if (_isUpdating) return;
    setState(() => _isUpdating = true);
    try {
      await update();
      final updatedAlert = widget.repository.getAlerts().firstWhere(
        (alert) => alert.id == _alert.id,
      );
      if (!mounted) return;
      setState(() => _alert = updatedAlert);
      widget.onAlertChanged();
      _showMessage(successMessage);
    } on Exception {
      if (!mounted) return;
      _showMessage('Unable to update this alert. Please try again.');
    } finally {
      if (mounted) setState(() => _isUpdating = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final alert = _alert;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('Alert Details'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            alert.sensor.icon,
                            color: AppColors.primary,
                            size: 25,
                          ),
                        ),
                        const SizedBox(width: 13),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                alert.sensor.name,
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                alert.sensor.type,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        AlertSeverityBadge(severity: alert.severity),
                        AlertStatusBadge(status: alert.status),
                        if (!alert.isRead)
                          const _UnreadBadge()
                        else
                          const _ReadBadge(),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _DetailRow(
                      label: 'Current reading',
                      value:
                          '${formatAlertReading(alert)} ${alert.sensor.unit}',
                    ),
                    const SizedBox(height: 14),
                    _DetailRow(
                      label: 'Date and time triggered',
                      value: formatAlertDateTime(alert.occurredAt),
                    ),
                    const SizedBox(height: 14),
                    _DetailRow(
                      label: 'Alert description',
                      value: alert.description,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Example recommendation',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      alert.recommendedAction,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.45,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Illustrative only—not operational safety guidance.',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFB45309),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (!alert.isRead)
              OutlinedButton.icon(
                onPressed: _isUpdating ? null : _markAsRead,
                icon: const Icon(Icons.mark_email_read_outlined),
                label: const Text('Mark as read'),
              ),
            if (alert.status == AlertStatus.active) ...[
              const SizedBox(height: 10),
              ElevatedButton.icon(
                onPressed: _isUpdating ? null : _resolveAlert,
                icon: const Icon(Icons.check_circle_outline_rounded),
                label: const Text('Resolve alert'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            height: 1.4,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _UnreadBadge extends StatelessWidget {
  const _UnreadBadge();

  @override
  Widget build(BuildContext context) =>
      const _ReadStateBadge(label: 'UNREAD', color: AppColors.info);
}

class _ReadBadge extends StatelessWidget {
  const _ReadBadge();

  @override
  Widget build(BuildContext context) =>
      const _ReadStateBadge(label: 'READ', color: AppColors.textSecondary);
}

class _ReadStateBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _ReadStateBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
