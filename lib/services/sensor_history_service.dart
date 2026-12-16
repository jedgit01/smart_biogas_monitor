import '../models/equipment_history.dart';
import '../models/sensor_history.dart';

abstract interface class SensorHistoryRepository {
  Stream<SensorReading?> watchLatest(String sensorId);

  Stream<List<SensorReading>> watchHistory({
    required String sensorId,
    required DateTime start,
    required DateTime end,
  });

  Future<List<SensorReading>> getHistory({
    required String sensorId,
    required DateTime start,
    required DateTime end,
  });

  Stream<List<EquipmentEvent>> watchEquipmentHistory({
    required MonitoredEquipment equipment,
    required DateTime start,
    required DateTime end,
  });

  Future<void> recordEquipmentState({
    required MonitoredEquipment equipment,
    required String state,
    required DateTime timestamp,
  });

  Future<void> deleteSensorReadings({
    required String sensorId,
    required List<DateTime> timestamps,
  });

  Future<void> deleteEquipmentEvents({
    required MonitoredEquipment equipment,
    required List<DateTime> timestamps,
  });
}

class LocalMockSensorHistoryRepository implements SensorHistoryRepository {
  LocalMockSensorHistoryRepository._()
    : _readings = _createMockReadings(),
      _equipmentEvents = _createMockEquipmentEvents();

  static final LocalMockSensorHistoryRepository instance =
      LocalMockSensorHistoryRepository._();

  final Map<String, List<SensorReading>> _readings;
  final Map<String, List<EquipmentEvent>> _equipmentEvents;

  static Map<String, List<SensorReading>> _createMockReadings() {
    final now = DateTime.now();
    return {
      for (final sensor in BiogasSensor.all)
        sensor.id: List.generate(12, (index) {
          final value = switch (sensor.id) {
            'temperature' => 34.0 + index * 0.15,
            'pressure' => 0.12 + (index % 4) * 0.01,
            'methane_outside' => 42.0 + (index % 5) * 2,
            'methane_inside' => 680.0 + index * 4,
            'digester_level' => 61.0 + (index % 4) * 0.5,
            _ => 0.0,
          };
          return SensorReading(
            value: value,
            unit: sensor.unit,
            timestamp: now.subtract(Duration(hours: (11 - index) * 2)),
          );
        }),
    };
  }

  static Map<String, List<EquipmentEvent>> _createMockEquipmentEvents() {
    final now = DateTime.now();
    return {
      for (final equipment in MonitoredEquipment.all)
        equipment.id: [
          EquipmentEvent(
            state: equipment.activeState,
            timestamp: now.subtract(const Duration(hours: 8)),
          ),
          EquipmentEvent(
            state: equipment.inactiveState,
            timestamp: now.subtract(const Duration(hours: 4)),
          ),
        ],
    };
  }

  @override
  Stream<SensorReading?> watchLatest(String sensorId) {
    final readings = _readings[sensorId];
    return Stream.value(
      readings == null || readings.isEmpty ? null : readings.last,
    );
  }

  @override
  Stream<List<SensorReading>> watchHistory({
    required String sensorId,
    required DateTime start,
    required DateTime end,
  }) {
    return Stream.value(_readingsInRange(sensorId, start, end));
  }

  @override
  Future<List<SensorReading>> getHistory({
    required String sensorId,
    required DateTime start,
    required DateTime end,
  }) async => _readingsInRange(sensorId, start, end);

  List<SensorReading> _readingsInRange(
    String sensorId,
    DateTime start,
    DateTime end,
  ) {
    return List.unmodifiable(
      (_readings[sensorId] ?? const <SensorReading>[])
          .where(
            (reading) =>
                !reading.timestamp.isBefore(start) &&
                reading.timestamp.isBefore(end),
          )
          .toList(),
    );
  }

  @override
  Stream<List<EquipmentEvent>> watchEquipmentHistory({
    required MonitoredEquipment equipment,
    required DateTime start,
    required DateTime end,
  }) {
    final events = (_equipmentEvents[equipment.id] ?? const <EquipmentEvent>[])
        .where(
          (event) =>
              !event.timestamp.isBefore(start) && event.timestamp.isBefore(end),
        )
        .toList();
    return Stream.value(List.unmodifiable(events));
  }

  @override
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

    _equipmentEvents[equipment.id]!.add(
      EquipmentEvent(state: normalizedState, timestamp: timestamp),
    );
    _equipmentEvents[equipment.id]!.sort(
      (first, second) => first.timestamp.compareTo(second.timestamp),
    );
  }

  @override
  Future<void> deleteSensorReadings({
    required String sensorId,
    required List<DateTime> timestamps,
  }) async {
    final timestampsToDelete = timestamps.toSet();
    _readings[sensorId]?.removeWhere(
      (reading) => timestampsToDelete.contains(reading.timestamp),
    );
  }

  @override
  Future<void> deleteEquipmentEvents({
    required MonitoredEquipment equipment,
    required List<DateTime> timestamps,
  }) async {
    final timestampsToDelete = timestamps.toSet();
    _equipmentEvents[equipment.id]?.removeWhere(
      (event) => timestampsToDelete.contains(event.timestamp),
    );
  }
}
