import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

enum StatusType {
  connected,
  connecting,
  disconnected,
  warning,
  danger,
  unavailable,
}

class StatusBadge extends StatelessWidget {
  final StatusType status;

  const StatusBadge({super.key, required this.status});

  Color get statusColor {
    switch (status) {
      case StatusType.connected:
        return AppColors.success;
      case StatusType.connecting:
      case StatusType.warning:
        return AppColors.warning;
      case StatusType.disconnected:
      case StatusType.danger:
        return AppColors.danger;
      case StatusType.unavailable:
        return AppColors.textSecondary;
    }
  }

  String get statusText {
    switch (status) {
      case StatusType.connected:
        return 'Connected';
      case StatusType.connecting:
        return 'Connecting';
      case StatusType.disconnected:
        return 'Offline';
      case StatusType.warning:
        return 'Warning';
      case StatusType.danger:
        return 'Critical';
      case StatusType.unavailable:
        return 'No Data';
    }
  }

  @override
  Widget build(BuildContext context) {
    AppColors.syncBrightness(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: statusColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            statusText,
            style: TextStyle(
              color: statusColor,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
