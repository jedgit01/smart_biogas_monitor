import 'package:material_ui/material_ui.dart';

import '../../models/sensor_configuration.dart';
import '../../services/sensor_configuration_service.dart';
import '../../theme/app_colors.dart';

class SensorConfigurationScreen extends StatefulWidget {
  final SensorConfigurationService? service;

  const SensorConfigurationScreen({super.key, this.service});

  @override
  State<SensorConfigurationScreen> createState() =>
      _SensorConfigurationScreenState();
}

class _SensorConfigurationScreenState extends State<SensorConfigurationScreen> {
  late final SensorConfigurationService _service;
  bool _isLoading = true;
  String? _error;
  List<SensorConfiguration> _sensors = const [];

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? const LocalMockSensorConfigurationService();
    _loadConfiguration();
  }

  Future<void> _loadConfiguration() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final sensors = await _service.loadConfiguration();
      if (!mounted) return;
      setState(() {
        _sensors = sensors;
        _isLoading = false;
      });
    } on Exception {
      if (!mounted) return;
      setState(() {
        _error = 'Unable to load sensor configuration. Please try again.';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    AppColors.syncBrightness(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Sensor Configuration')),
      body: SafeArea(
        child: _isLoading
            ? Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              )
            : _error != null
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _error!,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.danger),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: _loadConfiguration,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              )
            : ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      'Mock configuration — these are planned sensors, not '
                      'live device settings. Sensor connections and readings '
                      'are not configured.',
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.4,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  for (final sensor in _sensors) ...[
                    _SensorConfigurationCard(sensor: sensor),
                    const SizedBox(height: 12),
                  ],
                ],
              ),
      ),
    );
  }
}

class _SensorConfigurationCard extends StatelessWidget {
  final SensorConfiguration sensor;

  const _SensorConfigurationCard({required this.sensor});

  @override
  Widget build(BuildContext context) {
    AppColors.syncBrightness(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.sensors_outlined,
              color: AppColors.primary,
              size: 24,
            ),
            const SizedBox(width: 14),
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
                  const SizedBox(height: 5),
                  Text(
                    '${sensor.type} · Unit: ${sensor.unit}',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 9),
                  Text(
                    'Status: Planned (mock)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
