import 'package:material_ui/material_ui.dart';

class MonitoredEquipment {
  final String id;
  final String name;
  final String activeState;
  final String inactiveState;
  final IconData icon;

  const MonitoredEquipment({
    required this.id,
    required this.name,
    required this.activeState,
    required this.inactiveState,
    required this.icon,
  });

  static const List<MonitoredEquipment> all = [
    MonitoredEquipment(
      id: 'solenoid_valve',
      name: 'Solenoid Valve',
      activeState: 'OPEN',
      inactiveState: 'CLOSED',
      icon: Icons.water_drop_rounded,
    ),
    MonitoredEquipment(
      id: 'mixing_motor',
      name: 'Mixing Motor',
      activeState: 'ON',
      inactiveState: 'OFF',
      icon: Icons.settings_rounded,
    ),
  ];

  bool acceptsState(String state) =>
      state == activeState || state == inactiveState;
}

class EquipmentEvent {
  final String state;
  final DateTime timestamp;

  const EquipmentEvent({required this.state, required this.timestamp});

  factory EquipmentEvent.fromMap(
    Map<String, dynamic> data, {
    required MonitoredEquipment equipment,
  }) {
    final state = data['state'];
    final timestamp = data['timestamp'];

    final parsedTimestamp = _parseTimestamp(timestamp);
    if (state is! String ||
        !equipment.acceptsState(state.toUpperCase()) ||
        parsedTimestamp == null) {
      throw FormatException(
        'Equipment event for ${equipment.name} must include a valid state and timestamp.',
      );
    }

    return EquipmentEvent(
      state: state.toUpperCase(),
      timestamp: parsedTimestamp,
    );
  }

  static DateTime? _parseTimestamp(Object? value) {
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    if (value is num && value.isFinite) {
      return DateTime.fromMillisecondsSinceEpoch(value.toInt(), isUtc: true);
    }
    return null;
  }
}
