import 'package:material_ui/material_ui.dart';

import '../../models/monitoring_preferences.dart';
import '../../services/monitoring_preferences_service.dart';
import '../../theme/app_colors.dart';

class SafetyThresholdsScreen extends StatefulWidget {
  final SafetyThresholdService? service;

  const SafetyThresholdsScreen({super.key, this.service});

  @override
  State<SafetyThresholdsScreen> createState() => _SafetyThresholdsScreenState();
}

class _SafetyThresholdsScreenState extends State<SafetyThresholdsScreen> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _lowerControllers = {};
  final Map<String, TextEditingController> _upperControllers = {};

  late final SafetyThresholdService _service;
  bool _isLoading = true;
  bool _isSaving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? LocalSafetyThresholdService.instance;

    for (final sensor in SafetyThresholdSensor.all) {
      _lowerControllers[sensor.id] = TextEditingController();
      _upperControllers[sensor.id] = TextEditingController();
    }
    _loadThresholds();
  }

  @override
  void dispose() {
    for (final controller in _lowerControllers.values) {
      controller.dispose();
    }
    for (final controller in _upperControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _loadThresholds() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final thresholds = await _service.load();
      if (!mounted) return;
      for (final sensor in SafetyThresholdSensor.all) {
        final threshold = thresholds[sensor.id];
        _lowerControllers[sensor.id]!.text = _formatLimit(
          threshold?.lowerLimit,
        );
        _upperControllers[sensor.id]!.text = _formatLimit(
          threshold?.upperLimit,
        );
      }
      setState(() => _isLoading = false);
    } on Exception {
      if (!mounted) return;
      setState(() {
        _error = 'Unable to load thresholds. Please try again.';
        _isLoading = false;
      });
    }
  }

  Future<void> _saveThresholds() async {
    if (_isSaving || !_formKey.currentState!.validate()) {
      return;
    }

    final thresholds = <String, SensorThreshold>{
      for (final sensor in SafetyThresholdSensor.all)
        sensor.id: SensorThreshold(
          sensorId: sensor.id,
          lowerLimit: _parseLimit(_lowerControllers[sensor.id]!.text),
          upperLimit: _parseLimit(_upperControllers[sensor.id]!.text),
        ),
    };

    setState(() => _isSaving = true);
    try {
      await _service.save(thresholds);
      if (!mounted) return;
      _showMessage(
        'Thresholds saved locally. They do not generate or trigger alerts yet.',
      );
    } on Exception {
      if (!mounted) return;
      _showMessage('Unable to save thresholds. Please try again.');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  String? _validateLimit(
    String? rawValue,
    String sensorId, {
    required bool isLower,
  }) {
    final input = rawValue?.trim() ?? '';
    if (input.isEmpty) return null;

    final value = double.tryParse(input);
    if (value == null || !value.isFinite) {
      return 'Enter a finite number or leave blank.';
    }

    final lower = isLower
        ? value
        : _parseLimit(_lowerControllers[sensorId]!.text);
    final upper = isLower
        ? _parseLimit(_upperControllers[sensorId]!.text)
        : value;
    if (lower != null && upper != null && lower >= upper) {
      return isLower
          ? 'Must be less than the upper limit.'
          : 'Must be greater than the lower limit.';
    }
    return null;
  }

  double? _parseLimit(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return null;
    return double.parse(trimmed);
  }

  String _formatLimit(double? value) {
    if (value == null) return '';
    if (value == value.roundToDouble()) {
      return value.toStringAsFixed(0);
    }
    return value.toString();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    AppColors.syncBrightness(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Safety Thresholds')),
      body: SafeArea(
        child: _isLoading
            ? Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              )
            : _error != null
            ? _LoadError(message: _error!, onRetry: _loadThresholds)
            : Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    const _ThresholdNotice(),
                    const SizedBox(height: 22),
                    Text(
                      'Sensor limits',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    for (final sensor in SafetyThresholdSensor.all) ...[
                      _ThresholdCard(
                        sensor: sensor,
                        lowerController: _lowerControllers[sensor.id]!,
                        upperController: _upperControllers[sensor.id]!,
                        validator: (value, {required isLower}) =>
                            _validateLimit(value, sensor.id, isLower: isLower),
                        onChanged: (_) => _formKey.currentState?.validate(),
                      ),
                      const SizedBox(height: 12),
                    ],
                    const SizedBox(height: 8),
                    ElevatedButton.icon(
                      onPressed: _isSaving ? null : _saveThresholds,
                      icon: _isSaving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.save_outlined),
                      label: Text(_isSaving ? 'Saving...' : 'Save thresholds'),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _ThresholdNotice extends StatelessWidget {
  const _ThresholdNotice();

  @override
  Widget build(BuildContext context) {
    AppColors.syncBrightness(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        'Local settings only. Limits are blank until you configure them. '
        'Saved values do not evaluate readings or generate alerts.',
        style: TextStyle(
          fontSize: 13,
          height: 1.4,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}

class _ThresholdCard extends StatelessWidget {
  final SafetyThresholdSensor sensor;
  final TextEditingController lowerController;
  final TextEditingController upperController;
  final String? Function(String?, {required bool isLower}) validator;
  final ValueChanged<String> onChanged;

  const _ThresholdCard({
    required this.sensor,
    required this.lowerController,
    required this.upperController,
    required this.validator,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    AppColors.syncBrightness(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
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
              'Unit: ${sensor.unit}',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    key: ValueKey('threshold-${sensor.id}-lower'),
                    controller: lowerController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                      signed: true,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Lower (${sensor.unit})',
                      border: const OutlineInputBorder(),
                    ),
                    validator: (value) => validator(value, isLower: true),
                    onChanged: onChanged,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    key: ValueKey('threshold-${sensor.id}-upper'),
                    controller: upperController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                      signed: true,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Upper (${sensor.unit})',
                      border: const OutlineInputBorder(),
                    ),
                    validator: (value) => validator(value, isLower: false),
                    onChanged: onChanged,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _LoadError({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    AppColors.syncBrightness(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.danger),
            ),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
