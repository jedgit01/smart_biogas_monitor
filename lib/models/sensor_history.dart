import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

class BiogasSensor {
  final String id;
  final String name;
  final String unit;
  final IconData icon;

  const BiogasSensor({
    required this.id,
    required this.name,
    required this.unit,
    required this.icon,
  });

  static const List<BiogasSensor> all = [
    BiogasSensor(
      id: 'temperature',
      name: 'Temperature',
      unit: '°C',
      icon: Icons.thermostat_rounded,
    ),
    BiogasSensor(
      id: 'pressure',
      name: 'Pressure',
      unit: 'bar',
      icon: Icons.speed_rounded,
    ),
    BiogasSensor(
      id: 'methane_outside',
      name: 'Methane Outside',
      unit: 'ppm',
      icon: Icons.air_rounded,
    ),
    BiogasSensor(
      id: 'methane_inside',
      name: 'Methane Inside',
      unit: 'ppm',
      icon: Icons.gas_meter_rounded,
    ),
    BiogasSensor(
      id: 'digester_level',
      name: 'Digester Level',
      unit: '%',
      icon: Icons.water_drop_rounded,
    ),
  ];
}

class SensorReading {
  final double value;
  final String unit;
  final DateTime timestamp;

  const SensorReading({
    required this.value,
    required this.unit,
    required this.timestamp,
  });

  factory SensorReading.fromFirestore(Map<String, dynamic> data) {
    final value = data['value'];
    final unit = data['unit'];
    final timestamp = data['timestamp'];

    if (value is! num ||
        unit is! String ||
        unit.trim().isEmpty ||
        timestamp is! Timestamp) {
      throw const FormatException(
        'Sensor reading must include a numeric value, unit, and Firestore timestamp.',
      );
    }

    return SensorReading(
      value: value.toDouble(),
      unit: unit,
      timestamp: timestamp.toDate(),
    );
  }
}
