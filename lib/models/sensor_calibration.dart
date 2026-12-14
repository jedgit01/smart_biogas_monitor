class SensorCalibration {
  final String id;
  final String name;
  final String type;

  const SensorCalibration({
    required this.id,
    required this.name,
    required this.type,
  });

  static const List<SensorCalibration> supportedSensors = [
    SensorCalibration(id: 'temperature', name: 'Temperature', type: 'DS18B20'),
    SensorCalibration(
      id: 'pressure',
      name: 'Pressure Sensor',
      type: 'Pressure sensor',
    ),
    SensorCalibration(
      id: 'methane_outside',
      name: 'Methane Outside',
      type: 'Methane sensor',
    ),
    SensorCalibration(
      id: 'methane_inside',
      name: 'Methane Inside',
      type: 'Methane sensor',
    ),
    SensorCalibration(
      id: 'digester_level',
      name: 'Digester Level',
      type: 'Level sensor',
    ),
  ];
}

class SensorCalibrationHistoryEntry {
  final String sensorId;
  final DateTime calibrationDate;
  final Map<String, Object?> previousInformation;
  final Map<String, Object?> newInformation;
  final String status;

  const SensorCalibrationHistoryEntry({
    required this.sensorId,
    required this.calibrationDate,
    required this.previousInformation,
    required this.newInformation,
    required this.status,
  });
}
