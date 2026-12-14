import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_biogas_monitor/models/account_profile.dart';
import 'package:smart_biogas_monitor/screens/settings/change_password_screen.dart';
import 'package:smart_biogas_monitor/screens/settings/profile_screen.dart';
import 'package:smart_biogas_monitor/screens/settings/settings_screen.dart';
import 'package:smart_biogas_monitor/services/account_service.dart';

void main() {
  testWidgets('Profile edits and reloads a local display name', (tester) async {
    _useLargeTestView(tester);
    final service = LocalAccountService(
      initialProfile: const AccountProfile(
        fullName: 'Existing Name',
        email: 'demo@example.test',
        address: 'Sample site',
      ),
    );
    await tester.pumpWidget(
      MaterialApp(home: SettingsScreen(accountService: service)),
    );

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(find.text('Local demo profile'), findsOneWidget);
    expect(find.text('demo@example.test'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('profile-full-name')),
      'New Name',
    );
    await tester.tap(find.text('Save profile'));
    await tester.pumpAndSettle();

    expect((await service.loadProfile()).fullName, 'New Name');
    expect(find.text('Display name saved on this device.'), findsOneWidget);
  });

  testWidgets('Change password validates and invokes the credential service', (
    tester,
  ) async {
    _useLargeTestView(tester);
    final service = _MemoryCredentialService();
    await tester.pumpWidget(
      MaterialApp(home: SettingsScreen(credentialService: service)),
    );

    await tester.tap(find.text('Change Password'));
    await tester.pumpAndSettle();
    expect(find.byType(ChangePasswordScreen), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('current-password')),
      'old-password',
    );
    await tester.enterText(
      find.byKey(const ValueKey('new-password')),
      'new-password',
    );
    await tester.enterText(
      find.byKey(const ValueKey('confirm-password')),
      'different-password',
    );
    await tester.tap(find.text('Update password'));
    await tester.pumpAndSettle();
    expect(find.text('Passwords do not match.'), findsOneWidget);
    expect(service.changedPassword, isNull);

    await tester.enterText(
      find.byKey(const ValueKey('confirm-password')),
      'new-password',
    );
    await tester.tap(find.text('Update password'));
    await tester.pumpAndSettle();

    expect(service.changedPassword, 'new-password');
    expect(service.passwordChangeCurrentPassword, 'old-password');
    expect(find.text('Password updated successfully.'), findsOneWidget);
  });
}

void _useLargeTestView(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

class _MemoryCredentialService implements CredentialService {
  String? changedPassword;
  String? passwordChangeCurrentPassword;

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    passwordChangeCurrentPassword = currentPassword;
    changedPassword = newPassword;
  }
}
