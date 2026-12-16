import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_biogas_monitor/models/sensor_alert.dart';
import 'package:smart_biogas_monitor/screens/alerts/alert_details_screen.dart';
import 'package:smart_biogas_monitor/screens/alerts/alerts_screen.dart';
import 'package:smart_biogas_monitor/screens/app_shell.dart';
import 'package:smart_biogas_monitor/services/alert_repository.dart';

void main() {
  group('LocalMockAlertRepository', () {
    test(
      'alert model supports severity and all required sensor categories',
      () {
        expect(AlertSeverity.values.map((severity) => severity.label), [
          'Normal',
          'Warning',
          'Critical',
        ]);
        expect(AlertSensors.all.map((sensor) => sensor.id), [
          'temperature',
          'pressure',
          'methane_inside',
          'methane_outside',
          'ph',
        ]);

        final original = LocalMockAlertRepository().getAlerts().first;
        final updated = original.copyWith(
          status: AlertStatus.resolved,
          isRead: true,
        );
        expect(updated.id, original.id);
        expect(updated.reading, original.reading);
        expect(updated.status, AlertStatus.resolved);
        expect(updated.isRead, isTrue);
      },
    );

    test('filters alerts and orders active critical alerts first', () {
      final repository = LocalMockAlertRepository();
      final all = repository.getAlerts();
      final counts = repository.getCounts();

      expect(all, hasLength(5));
      expect(all[0].severity, AlertSeverity.critical);
      expect(all[1].severity, AlertSeverity.critical);
      expect(all[2].severity, AlertSeverity.warning);
      expect(all.last.status, AlertStatus.resolved);
      expect(counts.total, 5);
      expect(counts.active, 4);
      expect(counts.warnings, 2);
      expect(counts.critical, 2);
      expect(counts.resolved, 1);
      expect(repository.getAlerts(filter: AlertFilter.warning), hasLength(2));
      expect(repository.getAlerts(filter: AlertFilter.critical), hasLength(2));
      expect(
        repository
            .getAlerts(filter: AlertFilter.resolved)
            .every((alert) => alert.status == AlertStatus.resolved),
        isTrue,
      );
    });

    test('prevents duplicate active sensor conditions', () async {
      final repository = LocalMockAlertRepository();
      final duplicate = _alert(
        id: 'another-pressure-critical',
        sensor: AlertSensors.pressure,
        conditionId: 'critical-example',
        severity: AlertSeverity.critical,
      );

      expect(await repository.addAlertIfNotActive(duplicate), isFalse);
      expect(repository.getCounts().total, 5);

      await repository.resolveAlert('pressure-critical-example');
      expect(await repository.addAlertIfNotActive(duplicate), isTrue);
      expect(repository.getCounts().total, 6);

      final normal = _alert(
        id: 'normal-condition',
        sensor: AlertSensors.ph,
        conditionId: 'normal',
        severity: AlertSeverity.normal,
      );
      expect(await repository.addAlertIfNotActive(normal), isFalse);
      expect(repository.getCounts().total, 6);
    });

    test(
      'mark-read and resolve operations update state and counters',
      () async {
        final repository = LocalMockAlertRepository();
        await repository.markAsRead('temperature-warning-example');
        expect(
          repository
              .getAlerts()
              .firstWhere((alert) => alert.id == 'temperature-warning-example')
              .isRead,
          isTrue,
        );

        await repository.resolveAlert('temperature-warning-example');
        final counts = repository.getCounts();
        expect(counts.total, 5);
        expect(counts.active, 3);
        expect(counts.warnings, 1);
        expect(counts.critical, 2);
        expect(counts.resolved, 2);
        expect(
          repository
              .getAlerts(filter: AlertFilter.warning)
              .map((alert) => alert.id),
          ['methane-outside-warning-example'],
        );
      },
    );
  });

  testWidgets('Alerts tab opens the single dashboard destination', (
    tester,
  ) async {
    _useLargeTestView(tester);
    await tester.pumpWidget(const MaterialApp(home: AppShell()));
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Alerts'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Alerts'), findsWidgets);
    expect(
      find.text(
        'Illustrative local mock alerts only. No live sensors, safety thresholds, or push notification delivery are connected.',
      ),
      findsOneWidget,
    );
    for (final sensor in AlertSensors.all) {
      expect(find.text(sensor.name), findsOneWidget);
    }
  });

  testWidgets('Alerts layout fits a compact Android viewport', (tester) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(home: AlertsScreen(repository: LocalMockAlertRepository())),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Critical'), findsWidgets);
    expect(find.text('Total Alerts'), findsOneWidget);
  });

  testWidgets('alert details allow read and resolve actions', (tester) async {
    _useLargeTestView(tester);
    final repository = LocalMockAlertRepository();
    await tester.pumpWidget(
      MaterialApp(home: AlertsScreen(repository: repository)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Temperature Sensor'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDetailsScreen), findsOneWidget);
    expect(find.text('Temperature Sensor'), findsOneWidget);
    expect(find.text('WARNING'), findsOneWidget);
    expect(find.text('Mark as read'), findsOneWidget);
    expect(
      find.text('Illustrative only—not operational safety guidance.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Mark as read'));
    await tester.pumpAndSettle();
    expect(find.text('READ'), findsOneWidget);
    expect(repository.getCounts().active, 4);

    await tester.tap(find.text('Resolve alert'));
    await tester.pumpAndSettle();
    expect(find.text('RESOLVED'), findsOneWidget);
    expect(repository.getCounts().active, 3);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('alert-summary-total')),
        matching: find.text('5'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('alert-summary-active')),
        matching: find.text('3'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('alert-summary-warnings')),
        matching: find.text('1'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Resolved').first);
    await tester.pumpAndSettle();
    expect(find.text('Temperature Sensor'), findsOneWidget);
    expect(find.text('pH Sensor'), findsOneWidget);
    expect(find.text('Methane Outside Sensor'), findsNothing);
    expect(find.text('Pressure Sensor'), findsNothing);
  });
}

SensorAlert _alert({
  required String id,
  required AlertSensorDefinition sensor,
  required String conditionId,
  required AlertSeverity severity,
}) {
  return SensorAlert(
    id: id,
    sensor: sensor,
    conditionId: conditionId,
    severity: severity,
    reading: 1,
    description: 'Illustrative test record.',
    occurredAt: DateTime(2026, 1, 1),
    recommendedAction: 'Example only.',
  );
}

void _useLargeTestView(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}
