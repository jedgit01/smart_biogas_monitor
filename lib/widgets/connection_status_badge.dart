import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

enum DeviceConnectionStatus { connected, disconnected, checking }

class ConnectionStatusBadge extends StatelessWidget {
  final DeviceConnectionStatus status;

  const ConnectionStatusBadge({super.key, required this.status});

  Color get _color {
    switch (status) {
      case DeviceConnectionStatus.connected:
        return AppColors.success;
      case DeviceConnectionStatus.disconnected:
        return AppColors.textSecondary;
      case DeviceConnectionStatus.checking:
        return AppColors.warning;
    }
  }

  String get _label {
    switch (status) {
      case DeviceConnectionStatus.connected:
        return 'Connected';
      case DeviceConnectionStatus.disconnected:
        return 'Disconnected';
      case DeviceConnectionStatus.checking:
        return 'Checking Connection';
    }
  }

  @override
  Widget build(BuildContext context) {
    AppColors.syncBrightness(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: _color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            _label,
            style: TextStyle(
              color: _color,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
