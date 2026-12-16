import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_biogas_monitor/services/theme_mode_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('dark mode preference persists between service instances', () async {
    SharedPreferences.setMockInitialValues({});

    final service = ThemeModeService();
    await service.load();
    expect(service.isDarkMode, isFalse);

    await service.setDarkMode(true);

    final restoredService = ThemeModeService();
    await restoredService.load();
    expect(restoredService.isDarkMode, isTrue);
  });
}
