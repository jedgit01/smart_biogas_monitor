import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/sensor_card.dart';
import '../../widgets/device_status_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              const Text(
                'Smart Biogas Monitor',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),

              const SizedBox(height: 6),

              const Text(
                'System Overview',
                style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
              ),

              const SizedBox(height: 24),

              // ESP32 Connection
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'ESP32 Connection',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Row(
                      children: [
                        Icon(
                          Icons.wifi_off_rounded,
                          color: AppColors.textSecondary,
                          size: 22,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Device is not connected',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        StatusBadge(status: StatusType.disconnected),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Waiting for ESP32 connection',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 26),

              // Sensor Monitoring
              const Text(
                'Sensor Monitoring',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),

              const SizedBox(height: 14),

              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.95,
                children: const [
                  SensorCard(
                    title: 'Temperature',
                    value: '--',
                    unit: '°C',
                    icon: Icons.thermostat_rounded,
                    status: StatusType.unavailable,
                  ),
                  SensorCard(
                    title: 'Pressure',
                    value: '--',
                    unit: 'bar',
                    icon: Icons.speed_rounded,
                    status: StatusType.unavailable,
                  ),
                  SensorCard(
                    title: 'Methane Outside',
                    value: '--',
                    unit: 'ppm',
                    icon: Icons.air_rounded,
                    status: StatusType.unavailable,
                  ),
                  SensorCard(
                    title: 'Methane Inside',
                    value: '--',
                    unit: 'ppm',
                    icon: Icons.gas_meter_rounded,
                    status: StatusType.unavailable,
                  ),
                ],
              ),

              const SizedBox(height: 26),

              // Device Monitoring
              const Text(
                'Device Monitoring',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),

              const SizedBox(height: 14),

              const DeviceStatusCard(
                title: 'Solenoid Valve',
                icon: Icons.water_drop_rounded,
                state: DeviceState.unavailable,
              ),

              const SizedBox(height: 12),

              const DeviceStatusCard(
                title: 'Mixer Motor',
                icon: Icons.settings_rounded,
                state: DeviceState.unavailable,
              ),

              const SizedBox(height: 26),

              // Last Updated
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.access_time_rounded, color: AppColors.primary),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Last Updated: No Data',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.primaryDark,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
