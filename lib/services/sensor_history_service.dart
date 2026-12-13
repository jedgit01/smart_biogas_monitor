import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/equipment_history.dart';
import '../models/sensor_history.dart';

class SensorHistoryService {
  final String userId;
  final FirebaseFirestore _firestore;

  SensorHistoryService({required this.userId, FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _readings =>
      _firestore.collection('users').doc(userId).collection('sensor_readings');

  CollectionReference<Map<String, dynamic>> get _equipmentEvents =>
      _firestore.collection('users').doc(userId).collection('equipment_events');

  Stream<SensorReading?> watchLatest(String sensorId) {
    return _readings
        .where('sensorId', isEqualTo: sensorId)
        .orderBy('timestamp', descending: true)
        .limit(1)
        .snapshots()
        .map((snapshot) {
          if (snapshot.docs.isEmpty) return null;
          return SensorReading.fromFirestore(snapshot.docs.first.data());
        });
  }

  Stream<List<SensorReading>> watchHistory({
    required String sensorId,
    required DateTime start,
    required DateTime end,
  }) {
    return _historyQuery(
      sensorId: sensorId,
      start: start,
      end: end,
    ).snapshots().map(_parseReadings);
  }

  Future<List<SensorReading>> getHistory({
    required String sensorId,
    required DateTime start,
    required DateTime end,
  }) {
    return _historyQuery(
      sensorId: sensorId,
      start: start,
      end: end,
    ).get().then((snapshot) => _parseReadings(snapshot));
  }

  Query<Map<String, dynamic>> _historyQuery({
    required String sensorId,
    required DateTime start,
    required DateTime end,
  }) {
    return _readings
        .where('sensorId', isEqualTo: sensorId)
        .where('timestamp', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .where('timestamp', isLessThan: Timestamp.fromDate(end))
        .orderBy('timestamp');
  }

  List<SensorReading> _parseReadings(
    QuerySnapshot<Map<String, dynamic>> snapshot,
  ) {
    return snapshot.docs
        .map((document) => SensorReading.fromFirestore(document.data()))
        .toList();
  }

  Stream<List<EquipmentEvent>> watchEquipmentHistory({
    required MonitoredEquipment equipment,
    required DateTime start,
    required DateTime end,
  }) {
    return _equipmentEvents
        .where('componentId', isEqualTo: equipment.id)
        .where('timestamp', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .where('timestamp', isLessThan: Timestamp.fromDate(end))
        .orderBy('timestamp')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (document) => EquipmentEvent.fromFirestore(
                  document.data(),
                  equipment: equipment,
                ),
              )
              .toList(),
        );
  }

  Future<void> recordEquipmentState({
    required MonitoredEquipment equipment,
    required String state,
    required DateTime timestamp,
  }) async {
    final normalizedState = state.toUpperCase();
    if (!equipment.acceptsState(normalizedState)) {
      throw ArgumentError.value(
        state,
        'state',
        'Expected ${equipment.activeState} or ${equipment.inactiveState}.',
      );
    }

    await _equipmentEvents.add({
      'componentId': equipment.id,
      'state': normalizedState,
      'timestamp': Timestamp.fromDate(timestamp),
    });
  }
}
