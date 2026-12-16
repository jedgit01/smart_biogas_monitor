import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';

import 'package:firebase_auth/firebase_auth.dart';

import '../auth/login_screen.dart';
import '../calibration/sensor_calibration_screen.dart';
import '../../services/account_service.dart';
import '../../services/monitoring_preferences_service.dart';
import '../../services/sensor_configuration_service.dart';
import '../../services/theme_mode_service.dart';
import 'about_application_screen.dart';
import 'change_password_screen.dart';
import 'notification_preferences_screen.dart';
import 'privacy_policy_screen.dart';
import 'profile_screen.dart';
import 'safety_thresholds_screen.dart';
import 'sensor_configuration_screen.dart';

class SettingsScreen extends StatelessWidget {
  final AccountService? accountService;
  final CredentialService? credentialService;
  final NotificationPreferencesService? notificationPreferencesService;
  final SafetyThresholdService? safetyThresholdService;
  final SensorConfigurationService? sensorConfigurationService;
  final ThemeModeService? themeModeService;

  const SettingsScreen({
    super.key,
    this.accountService,
    this.credentialService,
    this.notificationPreferencesService,
    this.safetyThresholdService,
    this.sensorConfigurationService,
    this.themeModeService,
  });

  @override
  Widget build(BuildContext context) {
    AppColors.syncBrightness(context);
    final themeMode = themeModeService ?? ThemeModeService.instance;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Application Preferences',
              style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 18),
            _themeModeTile(context, themeMode),
            const SizedBox(height: 24),

            _sectionTitle('ACCOUNT'),
            _settingsTile(
              icon: Icons.person_outline_rounded,
              title: 'Profile',
              subtitle: 'Manage your account information',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ProfileScreen(service: accountService),
                  ),
                );
              },
            ),
            _settingsTile(
              icon: Icons.lock_outline_rounded,
              title: 'Change Password',
              subtitle: 'Update your account password',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        ChangePasswordScreen(service: credentialService),
                  ),
                );
              },
            ),

            const SizedBox(height: 24),

            _sectionTitle('MONITORING SYSTEM'),
            _settingsTile(
              icon: Icons.notifications_active_outlined,
              title: 'Safety Thresholds',
              subtitle: 'Configure warning limits',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        SafetyThresholdsScreen(service: safetyThresholdService),
                  ),
                );
              },
            ),
            _settingsTile(
              icon: Icons.sensors_outlined,
              title: 'Sensor Configuration',
              subtitle: 'View planned sensors and mock configuration.',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => SensorConfigurationScreen(
                      service: sensorConfigurationService,
                    ),
                  ),
                );
              },
            ),
            _settingsTile(
              icon: Icons.tune_rounded,
              title: 'Sensor Calibration',
              subtitle: 'Configure and calibrate monitoring sensors.',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const SensorCalibrationScreen(),
                  ),
                );
              },
            ),
            _settingsTile(
              icon: Icons.notifications_outlined,
              title: 'Notification Preferences',
              subtitle: 'Manage notification preferences',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => NotificationPreferencesScreen(
                      service: notificationPreferencesService,
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 24),

            _sectionTitle('APPLICATION'),
            _settingsTile(
              icon: Icons.info_outline_rounded,
              title: 'About Application',
              subtitle: 'Smart Biogas Monitor information',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const AboutApplicationScreen(),
                  ),
                );
              },
            ),
            _settingsTile(
              icon: Icons.privacy_tip_outlined,
              title: 'Privacy Policy',
              subtitle: 'View privacy information',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const PrivacyPolicyScreen(),
                  ),
                );
              },
            ),

            const SizedBox(height: 24),

            _sectionTitle('SESSION'),
            _settingsTile(
              icon: Icons.logout_rounded,
              title: 'Sign Out',
              subtitle: 'Log out from your account',
              iconColor: AppColors.danger,
              onTap: () {
                _showLogoutDialog(context);
              },
            ),

            const SizedBox(height: 30),

            Center(
              child: Text(
                'Smart Biogas Monitor',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
            ),
            const SizedBox(height: 5),
            Center(
              child: Text(
                'Version 1.0.0',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _themeModeTile(
    BuildContext context,
    ThemeModeService themeMode,
  ) {
    return AnimatedBuilder(
      animation: themeMode,
      builder: (context, _) {
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Material(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            clipBehavior: Clip.antiAlias,
            child: SwitchListTile(
              key: const ValueKey('dark-mode-switch'),
              value: themeMode.isDarkMode,
              onChanged: (enabled) {
                _setDarkMode(context, themeMode, enabled);
              },
              activeThumbColor: AppColors.gold,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 15,
                vertical: 5,
              ),
              secondary: Icon(
                Icons.dark_mode_outlined,
                color: AppColors.primary,
                size: 23,
              ),
              title: Text(
                'Dark Mode',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              subtitle: Text(
                'Use a darker appearance for the app',
                style: TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _setDarkMode(
    BuildContext context,
    ThemeModeService themeMode,
    bool enabled,
  ) async {
    try {
      await themeMode.setDarkMode(enabled);
    } on Exception catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save appearance setting: $error')),
      );
    }
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  Widget _settingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color? iconColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          onTap: onTap,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 15,
            vertical: 5,
          ),
          leading: Icon(icon, color: iconColor ?? AppColors.primary, size: 23),
          title: Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          subtitle: Text(
            subtitle,
            style: TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
          trailing: Icon(
            Icons.chevron_right_rounded,
            color: AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Sign Out'),
          content: const Text('Are you sure you want to sign out?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(dialogContext);

                try {
                  await FirebaseAuth.instance.signOut();

                  if (!context.mounted) return;

                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (route) => false,
                  );
                } catch (e) {
                  if (!context.mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Logout failed: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              child: Text(
                'Sign Out',
                style: TextStyle(color: AppColors.danger),
              ),
            ),
          ],
        );
      },
    );
  }
}
