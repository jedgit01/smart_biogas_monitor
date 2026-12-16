import 'package:material_ui/material_ui.dart';

import '../../models/sensor_calibration.dart';
import '../../theme/app_colors.dart';

class SensorCalibrationScreen extends StatelessWidget {
  const SensorCalibrationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    AppColors.syncBrightness(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Sensor Calibration')),
      body: SafeArea(
        child: ListView(
          key: const ValueKey('sensor-calibration-list'),
          padding: const EdgeInsets.all(20),
          children: [
            const _CalibrationNotice(),
            const SizedBox(height: 24),
            Text(
              'Sensors',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            for (final sensor in SensorCalibration.supportedSensors) ...[
              _SensorCalibrationCard(sensor: sensor),
              const SizedBox(height: 12),
            ],
            const SizedBox(height: 16),
            Text(
              'Calibration History',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            const _EmptyCalibrationHistory(),
          ],
        ),
      ),
    );
  }
}

class _CalibrationNotice extends StatelessWidget {
  const _CalibrationNotice();

  @override
  Widget build(BuildContext context) {
    AppColors.syncBrightness(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, color: AppColors.primary),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Calibration procedures are not available yet. No calibration '
              'has been performed or saved.',
              style: TextStyle(
                fontSize: 13,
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

class _SensorCalibrationCard extends StatelessWidget {
  final SensorCalibration sensor;

  const _SensorCalibrationCard({required this.sensor});

  @override
  Widget build(BuildContext context) {
    AppColors.syncBrightness(context);
    return Card(
      key: ValueKey('calibration-sensor-${sensor.id}'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.sensors_rounded,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        sensor.name,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Sensor type: ${sensor.type}',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.schedule_rounded,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
            const SizedBox(height: 16),
            const _CalibrationDetail(
              label: 'Calibration status',
              value: 'Not calibrated',
            ),
            const SizedBox(height: 8),
            const _CalibrationDetail(
              label: 'Last calibration',
              value: 'No calibration recorded',
            ),
            const SizedBox(height: 14),
            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton.icon(
                onPressed: () => _showUnavailableMessage(context),
                icon: const Icon(Icons.tune_rounded, size: 18),
                label: const Text('Calibration unavailable'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 42),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showUnavailableMessage(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Calibration not available'),
        content: const Text(
          'The calibration workflow has not been defined. No calibration '
          'values have been changed or saved.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

class _CalibrationDetail extends StatelessWidget {
  final String label;
  final String value;

  const _CalibrationDetail({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    AppColors.syncBrightness(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

class _EmptyCalibrationHistory extends StatelessWidget {
  const _EmptyCalibrationHistory();

  @override
  Widget build(BuildContext context) {
    AppColors.syncBrightness(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(Icons.history_rounded, size: 30, color: AppColors.textSecondary),
          SizedBox(height: 8),
          Text(
            'No calibration history',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Completed calibration records will appear here.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
