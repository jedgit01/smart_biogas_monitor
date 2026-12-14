import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_biogas_monitor/screens/calibration/sensor_calibration_screen.dart';
import 'package:smart_biogas_monitor/screens/settings/settings_screen.dart';

void main() {
  testWidgets(
    'Settings opens the calibration screen with placeholder sensors',
    (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));

      expect(find.text('ACCOUNT'), findsOneWidget);
      expect(find.text('MONITORING SYSTEM'), findsOneWidget);
      expect(find.text('APPLICATION'), findsOneWidget);
      expect(find.text('SESSION'), findsOneWidget);
      for (final item in [
        'Profile',
        'Change Password',
        'Safety Thresholds',
        'Sensor Configuration',
        'Sensor Calibration',
        'Notification Preferences',
        'About Application',
        'Privacy Policy',
        'Sign Out',
      ]) {
        expect(find.text(item), findsOneWidget);
      }

      await tester.tap(find.text('Sensor Calibration'));
      await tester.pumpAndSettle();

      expect(find.text('ESP32 Connection'), findsNothing);
      expect(find.text('Sensor Configuration'), findsNothing);
      expect(find.text('Device Preferences'), findsNothing);
      expect(find.byType(SensorCalibrationScreen), findsOneWidget);
      final sensors = [
        ('temperature', 'Temperature', 'DS18B20'),
        ('pressure', 'Pressure Sensor', 'Pressure sensor'),
        ('methane_outside', 'Methane Outside', 'Methane sensor'),
        ('methane_inside', 'Methane Inside', 'Methane sensor'),
        ('digester_level', 'Digester Level', 'Level sensor'),
      ];
      for (final (id, name, type) in sensors) {
        final card = find.byKey(ValueKey('calibration-sensor-$id'));
        expect(
          find.descendant(of: card, matching: find.text(name)),
          findsOneWidget,
        );
        expect(
          find.descendant(of: card, matching: find.text('Sensor type: $type')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: card, matching: find.text('Not calibrated')),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: card,
            matching: find.text('No calibration recorded'),
          ),
          findsOneWidget,
        );
      }
      expect(find.text('No calibration history'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Sensor Calibration'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);
      expect(find.text('Change Password'), findsOneWidget);
      expect(find.text('About Application'), findsOneWidget);
      expect(find.text('Privacy Policy'), findsOneWidget);
      expect(find.text('Sign Out'), findsOneWidget);

      await tester.tap(find.text('Sign Out'));
      await tester.pumpAndSettle();
      expect(find.text('Are you sure you want to sign out?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
    },
  );

  testWidgets('Calibration action explains that workflow is not defined', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: SensorCalibrationScreen()));

    await tester.tap(find.text('Calibration unavailable').first);
    await tester.pumpAndSettle();

    expect(find.text('Calibration not available'), findsOneWidget);
    expect(
      find.textContaining('No calibration values have been changed'),
      findsOneWidget,
    );
  });
}
