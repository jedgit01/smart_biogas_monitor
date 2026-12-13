import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

import 'package:firebase_auth/firebase_auth.dart';

import '../auth/login_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Application Preferences',
              style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 18),

            _sectionTitle('Account'),
            _settingsTile(
              icon: Icons.person_outline_rounded,
              title: 'Profile',
              subtitle: 'Manage your account information',
              onTap: () {},
            ),
            _settingsTile(
              icon: Icons.lock_outline_rounded,
              title: 'Change Password',
              subtitle: 'Update your account password',
              onTap: () {},
            ),

            const SizedBox(height: 24),

            _sectionTitle('Monitoring System'),
            _settingsTile(
              icon: Icons.memory_rounded,
              title: 'ESP32 Connection',
              subtitle: 'Device configuration and connection',
              onTap: () {},
            ),
            _settingsTile(
              icon: Icons.sensors_rounded,
              title: 'Sensor Configuration',
              subtitle: 'Monitoring sensor settings',
              onTap: () {},
            ),
            _settingsTile(
              icon: Icons.notifications_active_outlined,
              title: 'Safety Thresholds',
              subtitle: 'Configure warning limits',
              onTap: () {},
            ),

            const SizedBox(height: 24),

            _sectionTitle('Application'),
            _settingsTile(
              icon: Icons.info_outline_rounded,
              title: 'About Application',
              subtitle: 'Smart Biogas Monitor information',
              onTap: () {},
            ),
            _settingsTile(
              icon: Icons.privacy_tip_outlined,
              title: 'Privacy Policy',
              subtitle: 'View privacy information',
              onTap: () {},
            ),

            const SizedBox(height: 24),

            _sectionTitle('Session'),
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

            const Center(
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
            const Center(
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

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: const TextStyle(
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
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          subtitle: Text(
            subtitle,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
          trailing: const Icon(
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
              child: const Text(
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
