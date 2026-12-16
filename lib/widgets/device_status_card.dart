
import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';

enum DeviceState {
  active,
  inactive,
  unavailable,
}

class DeviceStatusCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final DeviceState state;

  const DeviceStatusCard({
    super.key,
    required this.title,
    required this.icon,
    required this.state,
  });

  Color get stateColor {
    switch (state) {
      case DeviceState.active:
        return AppColors.success;
      case DeviceState.inactive:
        return AppColors.textSecondary;
      case DeviceState.unavailable:
        return AppColors.warning;
    }
  }

  String get stateText {
    switch (state) {
      case DeviceState.active:
        return 'Active';
      case DeviceState.inactive:
        return 'Inactive';
      case DeviceState.unavailable:
        return 'No Data';
    }
  }

  @override
  Widget build(BuildContext context) {
    AppColors.syncBrightness(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: AppColors.primary,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: stateColor.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              stateText,
              style: TextStyle(
                color: stateColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
