import 'package:cloud_firestore/cloud_firestore.dart';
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

  factory EquipmentEvent.fromFirestore(
    Map<String, dynamic> data, {
    required MonitoredEquipment equipment,
  }) {
    final state = data['state'];
    final timestamp = data['timestamp'];

    if (state is! String ||
        !equipment.acceptsState(state.toUpperCase()) ||
        timestamp is! Timestamp) {
      throw FormatException(
        'Equipment event for ${equipment.name} must include a valid state and Firestore timestamp.',
      );
    }

    return EquipmentEvent(
      state: state.toUpperCase(),
      timestamp: timestamp.toDate(),
    );
  }
}
