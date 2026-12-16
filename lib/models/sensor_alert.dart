import 'package:material_ui/material_ui.dart';

enum AlertSeverity {
  normal('Normal'),
  warning('Warning'),
  critical('Critical');

  const AlertSeverity(this.label);

  final String label;
}

enum AlertStatus {
  active('Active'),
  resolved('Resolved');

  const AlertStatus(this.label);

  final String label;
}

enum AlertFilter {
  all('All'),
  warning('Warning'),
  critical('Critical'),
  resolved('Resolved');

  const AlertFilter(this.label);

  final String label;
}

class AlertSensorDefinition {
  final String id;
  final String name;
  final String type;
  final String unit;
  final IconData icon;

  const AlertSensorDefinition({
    required this.id,
    required this.name,
    required this.type,
    required this.unit,
    required this.icon,
  });
}

class AlertSensors {
  AlertSensors._();

  static const temperature = AlertSensorDefinition(
    id: 'temperature',
    name: 'Temperature Sensor',
    type: 'DS18B20',
    unit: '°C',
    icon: Icons.thermostat_rounded,
  );
  static const pressure = AlertSensorDefinition(
    id: 'pressure',
    name: 'Pressure Sensor',
    type: 'Pressure sensor',
    unit: 'bar',
    icon: Icons.speed_rounded,
  );
  static const methaneInside = AlertSensorDefinition(
    id: 'methane_inside',
    name: 'Methane Inside Sensor',
    type: 'Methane sensor',
    unit: 'ppm',
    icon: Icons.gas_meter_rounded,
  );
  static const methaneOutside = AlertSensorDefinition(
    id: 'methane_outside',
    name: 'Methane Outside Sensor',
    type: 'Methane sensor',
    unit: 'ppm',
    icon: Icons.air_rounded,
  );
  static const ph = AlertSensorDefinition(
    id: 'ph',
    name: 'pH Sensor',
    type: 'pH sensor',
    unit: 'pH',
    icon: Icons.science_outlined,
  );

  static const List<AlertSensorDefinition> all = [
    temperature,
    pressure,
    methaneInside,
    methaneOutside,
    ph,
  ];
}

class SensorAlert {
  final String id;
  final AlertSensorDefinition sensor;
  final String conditionId;
  final AlertSeverity severity;
  final double reading;
  final String description;
  final DateTime occurredAt;
  final String recommendedAction;
  final AlertStatus status;
  final bool isRead;

  const SensorAlert({
    required this.id,
    required this.sensor,
    required this.conditionId,
    required this.severity,
    required this.reading,
    required this.description,
    required this.occurredAt,
    required this.recommendedAction,
    this.status = AlertStatus.active,
    this.isRead = false,
  });

  SensorAlert copyWith({AlertStatus? status, bool? isRead}) {
    return SensorAlert(
      id: id,
      sensor: sensor,
      conditionId: conditionId,
      severity: severity,
      reading: reading,
      description: description,
      occurredAt: occurredAt,
      recommendedAction: recommendedAction,
      status: status ?? this.status,
      isRead: isRead ?? this.isRead,
    );
  }
}

class AlertCounts {
  final int total;
  final int active;
  final int warnings;
  final int critical;
  final int resolved;

  const AlertCounts({
    required this.total,
    required this.active,
    required this.warnings,
    required this.critical,
    required this.resolved,
  });

  factory AlertCounts.fromAlerts(Iterable<SensorAlert> alerts) {
    final actionable = alerts
        .where((alert) => alert.severity != AlertSeverity.normal)
        .toList();
    final active = actionable
        .where((alert) => alert.status == AlertStatus.active)
        .toList();

    return AlertCounts(
      total: actionable.length,
      active: active.length,
      warnings: active
          .where((alert) => alert.severity == AlertSeverity.warning)
          .length,
      critical: active
          .where((alert) => alert.severity == AlertSeverity.critical)
          .length,
      resolved: actionable
          .where((alert) => alert.status == AlertStatus.resolved)
          .length,
    );
  }
}

String formatAlertReading(SensorAlert alert) {
  if (alert.sensor.unit == 'bar') {
    return alert.reading.toStringAsFixed(2);
  }
  if (alert.reading == alert.reading.roundToDouble()) {
    return alert.reading.toStringAsFixed(0);
  }
  return alert.reading.toStringAsFixed(1);
}

String formatAlertDateTime(DateTime timestamp) {
  final date = timestamp.toLocal();
  return '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/'
      '${date.year}  '
      '${date.hour.toString().padLeft(2, '0')}:'
      '${date.minute.toString().padLeft(2, '0')}';
}
