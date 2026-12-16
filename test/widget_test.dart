import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_biogas_monitor/models/equipment_history.dart';
import 'package:smart_biogas_monitor/models/sensor_history.dart';
import 'package:smart_biogas_monitor/screens/home/home_screen.dart';
import 'package:smart_biogas_monitor/services/sensor_history_service.dart';

void main() {
  testWidgets('Home renders the Smart Biogas monitoring dashboard', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Smart Biogas Monitor'), findsOneWidget);
    expect(find.text('System Overview'), findsOneWidget);
    expect(find.textContaining('LOCAL MOCK DATA'), findsOneWidget);
  });

  testWidgets('Home refresh icon reloads sensor streams without a text label', (
    tester,
  ) async {
    final repository = _CountingSensorHistoryRepository();
    await tester.pumpWidget(
      MaterialApp(home: HomeScreen(historyRepository: repository)),
    );
    await tester.pumpAndSettle();

    final initialWatchCount = repository.latestWatchCount;
    final refreshAnimation = find.byKey(
      const ValueKey('home-refresh-animation'),
    );
    expect(initialWatchCount, greaterThan(0));
    expect(tester.widget<AnimatedRotation>(refreshAnimation).turns, 0);
    expect(find.byTooltip('Refresh data'), findsOneWidget);
    expect(find.text('Refresh data'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('home-refresh-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    final iconTransform = tester.widget<Transform>(
      find.descendant(of: refreshAnimation, matching: find.byType(Transform)),
    );
    expect(iconTransform.transform.entry(0, 0), lessThan(0));

    await tester.pumpAndSettle();

    expect(tester.widget<AnimatedRotation>(refreshAnimation).turns, 1);
    expect(repository.latestWatchCount, greaterThan(initialWatchCount));
  });
}

class _CountingSensorHistoryRepository implements SensorHistoryRepository {
  final _delegate = LocalMockSensorHistoryRepository.instance;
  int latestWatchCount = 0;

  @override
  Stream<SensorReading?> watchLatest(String sensorId) {
    latestWatchCount++;
    return _delegate.watchLatest(sensorId);
  }

  @override
  Stream<List<SensorReading>> watchHistory({
    required String sensorId,
    required DateTime start,
    required DateTime end,
  }) => _delegate.watchHistory(sensorId: sensorId, start: start, end: end);

  @override
  Future<List<SensorReading>> getHistory({
    required String sensorId,
    required DateTime start,
    required DateTime end,
  }) => _delegate.getHistory(sensorId: sensorId, start: start, end: end);

  @override
  Stream<List<EquipmentEvent>> watchEquipmentHistory({
    required MonitoredEquipment equipment,
    required DateTime start,
    required DateTime end,
  }) => _delegate.watchEquipmentHistory(
    equipment: equipment,
    start: start,
    end: end,
  );

  @override
  Future<void> recordEquipmentState({
    required MonitoredEquipment equipment,
    required String state,
    required DateTime timestamp,
  }) => _delegate.recordEquipmentState(
    equipment: equipment,
    state: state,
    timestamp: timestamp,
  );

  @override
  Future<void> deleteSensorReadings({
    required String sensorId,
    required List<DateTime> timestamps,
  }) => _delegate.deleteSensorReadings(
    sensorId: sensorId,
    timestamps: timestamps,
  );

  @override
  Future<void> deleteEquipmentEvents({
    required MonitoredEquipment equipment,
    required List<DateTime> timestamps,
  }) => _delegate.deleteEquipmentEvents(
    equipment: equipment,
    timestamps: timestamps,
  );
}
