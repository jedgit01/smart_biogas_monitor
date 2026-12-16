import 'package:material_ui/material_ui.dart';

import '../../models/sensor_history.dart';
import '../../services/sensor_history_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/sensor_card.dart';
import '../../widgets/device_status_card.dart';

class HomeScreen extends StatefulWidget {
  final SensorHistoryRepository? historyRepository;

  const HomeScreen({super.key, this.historyRepository});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _refreshTurns = 0;

  @override
  Widget build(BuildContext context) {
    AppColors.syncBrightness(context);
    final repository =
        widget.historyRepository ?? LocalMockSensorHistoryRepository.instance;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Smart Biogas Monitor',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'System Overview',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    key: const ValueKey('home-refresh-button'),
                    tooltip: 'Refresh data',
                    onPressed: () => setState(() => _refreshTurns++),
                    icon: AnimatedRotation(
                      key: const ValueKey('home-refresh-animation'),
                      turns: _refreshTurns.toDouble(),
                      duration: const Duration(milliseconds: 600),
                      curve: Curves.easeInOut,
                      child: Icon(
                        Icons.refresh_rounded,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  Image.asset(
                    'assets/images/app_icon.png',
                    width: 48,
                    height: 48,
                    fit: BoxFit.contain,
                  ),
                ],
              ),

              const SizedBox(height: 16),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  'LOCAL MOCK DATA — sensor values shown here are samples, not live readings.',
                  style: TextStyle(fontSize: 12, color: AppColors.textPrimary),
                ),
              ),

              const SizedBox(height: 26),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.goldLight,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.goldBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.shield_rounded,
                          color: AppColors.gold,
                          size: 25,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'System Safety Status',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        StatusBadge(status: StatusType.unavailable),
                      ],
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Waiting for sensor readings to verify system safety.',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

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
                    Row(
                      children: [
                        Icon(
                          Icons.eco_rounded,
                          color: AppColors.primary,
                          size: 22,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Biogas Digester Status',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Icon(
                          Icons.wifi_off_rounded,
                          color: AppColors.textSecondary,
                          size: 23,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Biogas digester is offline',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        StatusBadge(status: StatusType.disconnected),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Check the power and network connection of your digester.',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              Text(
                'Sensor Monitoring',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'Sample environmental readings',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),

              const _DigesterLevelCard(),
              const SizedBox(height: 12),

              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.95,
                children: [
                  _TemperatureSensorCard(repository: repository),
                  const SensorCard(
                    title: 'Pressure',
                    value: '--',
                    unit: 'bar',
                    icon: Icons.speed_rounded,
                    status: StatusType.unavailable,
                  ),
                ],
              ),

              const SizedBox(height: 12),

              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.95,
                children: const [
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

              const SizedBox(height: 28),

              Text(
                'Device Monitoring',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'Current operating status of devices',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),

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

              _LastUpdatedCard(repository: repository),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _TemperatureSensorCard extends StatelessWidget {
  final SensorHistoryRepository repository;

  const _TemperatureSensorCard({required this.repository});

  @override
  Widget build(BuildContext context) {
    AppColors.syncBrightness(context);
    return StreamBuilder<SensorReading?>(
      stream: repository.watchLatest('temperature'),
      builder: (context, snapshot) {
        if (snapshot.hasError || !snapshot.hasData || snapshot.data == null) {
          return const SensorCard(
            title: 'Temperature',
            value: '--',
            unit: '°C',
            icon: Icons.thermostat_rounded,
            status: StatusType.unavailable,
          );
        }

        final reading = snapshot.data!;

        return SensorCard(
          title: 'Temperature',
          value: reading.value.toStringAsFixed(1),
          unit: '°C',
          icon: Icons.thermostat_rounded,
          status: StatusType.unavailable,
        );
      },
    );
  }
}

class _LastUpdatedCard extends StatelessWidget {
  final SensorHistoryRepository repository;

  const _LastUpdatedCard({required this.repository});

  @override
  Widget build(BuildContext context) {
    AppColors.syncBrightness(context);
    return StreamBuilder<SensorReading?>(
      stream: repository.watchLatest('temperature'),
      builder: (context, snapshot) {
        final reading = snapshot.data;
        final label = reading == null
            ? 'Sample Data: No Reading'
            : 'Sample Data Time: ${_formatTimestamp(reading.timestamp)}';

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Icon(Icons.access_time_rounded, color: AppColors.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatTimestamp(DateTime timestamp) {
    final date = timestamp.toLocal();
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year} '
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }
}

class _DigesterLevelCard extends StatelessWidget {
  const _DigesterLevelCard();

  @override
  Widget build(BuildContext context) {
    AppColors.syncBrightness(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.water_drop_rounded,
                  color: AppColors.primary,
                  size: 23,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Digester Level',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Liquid/Slurry Level',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const StatusBadge(status: StatusType.unavailable),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '--',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 38,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(width: 6),
              Text(
                '%',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Spacer(),
              Text(
                'No Data',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            height: 12,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
          ),
          const SizedBox(height: 7),
          Text(
            'Level indicator unavailable',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
          ),
        ],
      ),
    );
  }
}
