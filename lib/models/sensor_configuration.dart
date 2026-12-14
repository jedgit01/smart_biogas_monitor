class SensorConfiguration {
  final String id;
  final String name;
  final String type;
  final String unit;

  const SensorConfiguration({
    required this.id,
    required this.name,
    required this.type,
    required this.unit,
  });

  static const List<SensorConfiguration> plannedSensors = [
    SensorConfiguration(
      id: 'temperature',
      name: 'Temperature',
      type: 'DS18B20',
      unit: '°C',
    ),
    SensorConfiguration(
      id: 'pressure',
      name: 'Pressure Sensor',
      type: 'Pressure sensor',
      unit: 'bar',
    ),
    SensorConfiguration(
      id: 'methane_outside',
      name: 'Methane Outside',
      type: 'Methane sensor',
      unit: 'ppm',
    ),
    SensorConfiguration(
      id: 'methane_inside',
      name: 'Methane Inside',
      type: 'Methane sensor',
      unit: 'ppm',
    ),
    SensorConfiguration(
      id: 'digester_level',
      name: 'Digester Level',
      type: 'Level sensor',
      unit: '%',
    ),
  ];
}
