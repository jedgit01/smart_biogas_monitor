import '../models/sensor_configuration.dart';

abstract interface class SensorConfigurationService {
  Future<List<SensorConfiguration>> loadConfiguration();
}

class LocalMockSensorConfigurationService
    implements SensorConfigurationService {
  const LocalMockSensorConfigurationService();

  @override
  Future<List<SensorConfiguration>> loadConfiguration() async =>
      SensorConfiguration.plannedSensors;
}
