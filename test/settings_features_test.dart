import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_biogas_monitor/models/monitoring_preferences.dart';
import 'package:smart_biogas_monitor/screens/settings/about_application_screen.dart';
import 'package:smart_biogas_monitor/screens/settings/privacy_policy_screen.dart';
import 'package:smart_biogas_monitor/screens/settings/safety_thresholds_screen.dart';
import 'package:smart_biogas_monitor/screens/settings/notification_preferences_screen.dart';
import 'package:smart_biogas_monitor/screens/settings/settings_screen.dart';
import 'package:smart_biogas_monitor/screens/settings/sensor_configuration_screen.dart';
import 'package:smart_biogas_monitor/services/monitoring_preferences_service.dart';
import 'package:smart_biogas_monitor/services/theme_mode_service.dart';
import 'package:smart_biogas_monitor/theme/app_theme.dart';

void main() {
  testWidgets('Settings dark mode switch updates the app theme', (
    tester,
  ) async {
    _useLargeTestView(tester);
    final store = _MemoryThemeModeStore();
    final service = ThemeModeService(store: store);
    await service.load();

    await tester.pumpWidget(
      AnimatedBuilder(
        animation: service,
        builder: (context, _) => MaterialApp(
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: service.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          home: SettingsScreen(themeModeService: service),
        ),
      ),
    );

    expect(
      Theme.of(tester.element(find.byType(SettingsScreen))).brightness,
      Brightness.light,
    );
    await tester.tap(find.byKey(const ValueKey('dark-mode-switch')));
    await tester.pumpAndSettle();

    expect(service.isDarkMode, isTrue);
    expect(store.savedDarkMode, isTrue);
    expect(
      Theme.of(tester.element(find.byType(SettingsScreen))).brightness,
      Brightness.dark,
    );
  });

  test('local safety threshold repository saves and reloads values', () async {
    final service = LocalSafetyThresholdService();
    final thresholds = await service.load();
    expect(thresholds['temperature']!.lowerLimit, isNull);
    expect(thresholds['temperature']!.upperLimit, isNull);

    await service.save({
      ...thresholds,
      'temperature': const SensorThreshold(
        sensorId: 'temperature',
        lowerLimit: 30,
        upperLimit: 40,
      ),
    });

    final savedThresholds = await service.load();
    expect(savedThresholds['temperature']!.lowerLimit, 30);
    expect(savedThresholds['temperature']!.upperLimit, 40);
  });

  testWidgets('notification choices save and reload locally', (tester) async {
    _useLargeTestView(tester);
    final service = _MemoryNotificationPreferencesService();

    await tester.pumpWidget(
      MaterialApp(
        home: SettingsScreen(notificationPreferencesService: service),
      ),
    );
    await tester.tap(find.text('Notification Preferences'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('does not yet generate in-app alerts'),
      findsOneWidget,
    );
    final inAppSwitch = find.descendant(
      of: find.ancestor(
        of: find.text('In-app notifications'),
        matching: find.byType(SwitchListTile),
      ),
      matching: find.byType(Switch),
    );
    await tester.tap(inAppSwitch);
    await tester.pumpAndSettle();
    expect(service.preferences.inAppNotifications, isFalse);

    final pushSwitch = find.descendant(
      of: find.ancestor(
        of: find.text('Push notifications'),
        matching: find.byType(SwitchListTile),
      ),
      matching: find.byType(Switch),
    );
    await tester.tap(pushSwitch);
    await tester.pumpAndSettle();
    expect(service.preferences.pushNotifications, isTrue);

    final warningSwitch = find.descendant(
      of: find.ancestor(
        of: find.text('Warning alerts'),
        matching: find.byType(SwitchListTile),
      ),
      matching: find.byType(Switch),
    );
    expect(tester.widget<Switch>(warningSwitch).value, isTrue);
    await tester.tap(warningSwitch);
    await tester.pumpAndSettle();

    expect(service.preferences.warningAlerts, isFalse);
    expect(service.saveCount, 3);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Notification Preferences'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<Switch>(
            find.descendant(
              of: find.ancestor(
                of: find.text('Warning alerts'),
                matching: find.byType(SwitchListTile),
              ),
              matching: find.byType(Switch),
            ),
          )
          .value,
      isFalse,
    );
  });

  testWidgets('local Settings screens open without Firebase initialization', (
    tester,
  ) async {
    _useLargeTestView(tester);
    await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Local demo profile'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Notification Preferences'));
    await tester.pumpAndSettle();
    expect(find.byType(NotificationPreferencesScreen), findsOneWidget);
    expect(find.text('Push delivery is not configured.'), findsOneWidget);
    final pushSwitch = find.descendant(
      of: find.ancestor(
        of: find.text('Push notifications'),
        matching: find.byType(SwitchListTile),
      ),
      matching: find.byType(Switch),
    );
    expect(tester.widget<Switch>(pushSwitch).value, isFalse);
    await tester.tap(pushSwitch);
    await tester.pumpAndSettle();
    expect(
      find.text('Notification preference saved locally on this device.'),
      findsOneWidget,
    );
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Notification Preferences'));
    await tester.pumpAndSettle();
    final savedPushSwitch = find.descendant(
      of: find.ancestor(
        of: find.text('Push notifications'),
        matching: find.byType(SwitchListTile),
      ),
      matching: find.byType(Switch),
    );
    expect(tester.widget<Switch>(savedPushSwitch).value, isTrue);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Safety Thresholds'));
    await tester.pumpAndSettle();
    expect(find.byType(SafetyThresholdsScreen), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sensor Configuration'));
    await tester.pumpAndSettle();
    expect(find.byType(SensorConfigurationScreen), findsOneWidget);
    expect(find.textContaining('Mock configuration'), findsOneWidget);
    for (final name in [
      'Temperature',
      'Pressure Sensor',
      'Methane Outside',
      'Methane Inside',
      'Digester Level',
    ]) {
      expect(find.text(name), findsOneWidget);
    }
  });

  testWidgets('threshold screen validates and saves user-entered limits', (
    tester,
  ) async {
    _useLargeTestView(tester);
    final service = _MemorySafetyThresholdService();

    await tester.pumpWidget(
      MaterialApp(home: SettingsScreen(safetyThresholdService: service)),
    );
    await tester.tap(find.text('Safety Thresholds'));
    await tester.pumpAndSettle();

    expect(find.byType(SafetyThresholdsScreen), findsOneWidget);
    expect(find.textContaining('do not evaluate readings'), findsOneWidget);
    final lower = find.byKey(const ValueKey('threshold-temperature-lower'));
    final upper = find.byKey(const ValueKey('threshold-temperature-upper'));
    expect(tester.widget<TextFormField>(lower).controller!.text, isEmpty);
    expect(tester.widget<TextFormField>(upper).controller!.text, isEmpty);

    await tester.enterText(lower, '30');
    await tester.enterText(upper, '20');
    await tester.tap(find.text('Save thresholds'));
    await tester.pumpAndSettle();

    expect(find.text('Must be less than the upper limit.'), findsOneWidget);
    expect(service.savedThresholds, isNull);

    await tester.enterText(upper, '40');
    await tester.tap(find.text('Save thresholds'));
    await tester.pumpAndSettle();

    expect(service.savedThresholds!['temperature']!.lowerLimit, 30);
    expect(service.savedThresholds!['temperature']!.upperLimit, 40);
    expect(service.savedThresholds!['pressure']!.lowerLimit, isNull);
    expect(
      find.text(
        'Thresholds saved locally. They do not generate or trigger alerts yet.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('Settings opens the About and Privacy pages', (tester) async {
    _useLargeTestView(tester);
    await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));

    await tester.tap(find.text('About Application'));
    await tester.pumpAndSettle();
    expect(find.byType(AboutApplicationScreen), findsOneWidget);
    expect(find.text('Smart Biogas Monitor'), findsOneWidget);
    expect(find.text('Current limitations'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Privacy Policy'));
    await tester.pumpAndSettle();
    expect(find.byType(PrivacyPolicyScreen), findsOneWidget);
    expect(find.text('Information used by the app'), findsOneWidget);
    expect(find.text('Retention and deletion'), findsOneWidget);
    expect(find.textContaining('persistent retention period'), findsOneWidget);
  });
}

void _useLargeTestView(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

class _MemoryNotificationPreferencesService
    implements NotificationPreferencesService {
  NotificationPreferences preferences = const NotificationPreferences();
  int saveCount = 0;

  @override
  Future<NotificationPreferences> load() async => preferences;

  @override
  Future<void> save(NotificationPreferences next) async {
    preferences = next;
    saveCount++;
  }
}

class _MemorySafetyThresholdService implements SafetyThresholdService {
  Map<String, SensorThreshold>? savedThresholds;

  @override
  Future<Map<String, SensorThreshold>> load() async => const {};

  @override
  Future<void> save(Map<String, SensorThreshold> thresholds) async {
    savedThresholds = Map.of(thresholds);
  }
}

class _MemoryThemeModeStore implements ThemeModeStore {
  bool darkMode = false;
  bool? savedDarkMode;

  @override
  Future<bool> loadDarkMode() async => darkMode;

  @override
  Future<void> saveDarkMode(bool enabled) async {
    savedDarkMode = enabled;
    darkMode = enabled;
  }
}
