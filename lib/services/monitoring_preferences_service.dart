import '../models/monitoring_preferences.dart';

abstract interface class NotificationPreferencesService {
  Future<NotificationPreferences> load();

  Future<void> save(NotificationPreferences preferences);
}

class LocalNotificationPreferencesService
    implements NotificationPreferencesService {
  LocalNotificationPreferencesService({
    NotificationPreferences initialPreferences =
        const NotificationPreferences(),
  }) : _preferences = initialPreferences;

  static final LocalNotificationPreferencesService instance =
      LocalNotificationPreferencesService._();

  LocalNotificationPreferencesService._()
    : _preferences = const NotificationPreferences();

  NotificationPreferences _preferences;

  @override
  Future<NotificationPreferences> load() async => _preferences;

  @override
  Future<void> save(NotificationPreferences preferences) async {
    _preferences = preferences;
  }
}

abstract interface class SafetyThresholdService {
  Future<Map<String, SensorThreshold>> load();

  Future<void> save(Map<String, SensorThreshold> thresholds);
}

class LocalSafetyThresholdService implements SafetyThresholdService {
  LocalSafetyThresholdService()
    : _thresholds = {
        for (final sensor in SafetyThresholdSensor.all)
          sensor.id: SensorThreshold(sensorId: sensor.id),
      };

  static final LocalSafetyThresholdService instance =
      LocalSafetyThresholdService._();

  LocalSafetyThresholdService._()
    : _thresholds = {
        for (final sensor in SafetyThresholdSensor.all)
          sensor.id: SensorThreshold(sensorId: sensor.id),
      };

  Map<String, SensorThreshold> _thresholds;

  @override
  Future<Map<String, SensorThreshold>> load() async =>
      Map.unmodifiable(_thresholds);

  @override
  Future<void> save(Map<String, SensorThreshold> thresholds) async {
    final validated = <String, SensorThreshold>{};
    for (final sensor in SafetyThresholdSensor.all) {
      final threshold = thresholds[sensor.id];
      if (threshold == null || threshold.sensorId != sensor.id) {
        throw ArgumentError('A threshold is required for ${sensor.name}.');
      }

      final lower = threshold.lowerLimit;
      final upper = threshold.upperLimit;
      if ((lower != null && !lower.isFinite) ||
          (upper != null && !upper.isFinite)) {
        throw ArgumentError('Thresholds for ${sensor.name} must be finite.');
      }
      if (lower != null && upper != null && lower >= upper) {
        throw ArgumentError(
          'The lower threshold for ${sensor.name} must be less than its upper threshold.',
        );
      }
      validated[sensor.id] = threshold;
    }

    _thresholds = validated;
  }
}
