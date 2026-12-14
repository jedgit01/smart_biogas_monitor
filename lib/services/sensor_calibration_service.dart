import '../models/sensor_calibration.dart';

/// Persistence contract for a future calibration-history implementation.
/// No Firebase Realtime Database adapter or synchronization is provided yet.
abstract interface class SensorCalibrationService {
  Stream<List<SensorCalibrationHistoryEntry>> watchHistory({
    required String sensorId,
  });

  Future<void> saveHistoryEntry({required SensorCalibrationHistoryEntry entry});
}
