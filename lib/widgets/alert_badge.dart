import 'package:material_ui/material_ui.dart';

import '../models/sensor_alert.dart';
import '../theme/app_colors.dart';

class AlertSeverityBadge extends StatelessWidget {
  final AlertSeverity severity;

  const AlertSeverityBadge({super.key, required this.severity});

  Color get _color => switch (severity) {
    AlertSeverity.normal => AppColors.success,
    AlertSeverity.warning => const Color(0xFFB45309),
    AlertSeverity.critical => AppColors.danger,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        severity.label.toUpperCase(),
        style: TextStyle(
          color: _color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

class AlertStatusBadge extends StatelessWidget {
  final AlertStatus status;

  const AlertStatusBadge({super.key, required this.status});

  Color get _color => status == AlertStatus.active
      ? AppColors.primary
      : AppColors.textSecondary;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.label.toUpperCase(),
        style: TextStyle(
          color: _color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}
