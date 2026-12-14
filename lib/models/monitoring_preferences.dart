class NotificationPreferences {
  final bool inAppNotifications;
  final bool pushNotifications;
  final bool warningAlerts;
  final bool criticalAlerts;
  final bool systemUpdates;

  const NotificationPreferences({
    this.inAppNotifications = true,
    this.pushNotifications = false,
    this.warningAlerts = true,
    this.criticalAlerts = true,
    this.systemUpdates = true,
  });

  NotificationPreferences copyWith({
    bool? inAppNotifications,
    bool? pushNotifications,
    bool? warningAlerts,
    bool? criticalAlerts,
    bool? systemUpdates,
  }) {
    return NotificationPreferences(
      inAppNotifications: inAppNotifications ?? this.inAppNotifications,
      pushNotifications: pushNotifications ?? this.pushNotifications,
      warningAlerts: warningAlerts ?? this.warningAlerts,
      criticalAlerts: criticalAlerts ?? this.criticalAlerts,
      systemUpdates: systemUpdates ?? this.systemUpdates,
    );
  }
}

class SafetyThresholdSensor {
  final String id;
  final String name;
  final String unit;

  const SafetyThresholdSensor({
    required this.id,
    required this.name,
    required this.unit,
  });

  static const List<SafetyThresholdSensor> all = [
    SafetyThresholdSensor(id: 'temperature', name: 'Temperature', unit: '°C'),
    SafetyThresholdSensor(id: 'pressure', name: 'Pressure', unit: 'bar'),
    SafetyThresholdSensor(
      id: 'methane_outside',
      name: 'Methane Outside',
      unit: 'ppm',
    ),
    SafetyThresholdSensor(
      id: 'methane_inside',
      name: 'Methane Inside',
      unit: 'ppm',
    ),
    SafetyThresholdSensor(
      id: 'digester_level',
      name: 'Digester Level',
      unit: '%',
    ),
  ];
}

class SensorThreshold {
  final String sensorId;
  final double? lowerLimit;
  final double? upperLimit;

  const SensorThreshold({
    required this.sensorId,
    this.lowerLimit,
    this.upperLimit,
  });
}
