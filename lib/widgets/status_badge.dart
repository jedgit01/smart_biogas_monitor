import 'package:material_ui/material_ui.dart';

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
        return const Color(0xFF16A34A);
      case StatusType.connecting:
      case StatusType.warning:
        return const Color(0xFFF59E0B);
      case StatusType.disconnected:
      case StatusType.danger:
        return const Color(0xFFDC2626);
      case StatusType.unavailable:
        return const Color(0xFF6B7280);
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
