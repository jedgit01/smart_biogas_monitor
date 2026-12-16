import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';

class AboutApplicationScreen extends StatelessWidget {
  const AboutApplicationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    AppColors.syncBrightness(context);
    return Scaffold(
      appBar: AppBar(title: const Text('About Application')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: Icon(
                Icons.energy_savings_leaf_rounded,
                size: 56,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Smart Biogas Monitor',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Version 1.0.0',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 24),
            const _AboutSection(
              title: 'What this app does',
              body:
                  'Smart Biogas Monitor is a companion application for '
                  'viewing biogas digester monitoring information. It provides '
                  'screens for sensor readings, equipment history, account '
                  'access, and sensor reports when data is available.',
            ),
            const SizedBox(height: 12),
            const _AboutSection(
              title: 'Monitored data',
              body:
                  'The app is designed to display temperature, pressure, '
                  'methane levels inside and outside the system, digester '
                  'level, and equipment events. Availability depends on the '
                  'connected data source and the information supplied to '
                  'Firebase.',
            ),
            const SizedBox(height: 12),
            const _AboutSection(
              title: 'Current limitations',
              body:
                  'Some dashboard values are placeholders. Safety thresholds '
                  'are saved as configuration only and are not evaluated to '
                  'create alerts. Notification preferences are saved, but '
                  'notification delivery is not configured. Sensor '
                  'calibration is not available yet.',
            ),
            const SizedBox(height: 12),
            const _AboutSection(
              title: 'Safety notice',
              body:
                  'This application is for monitoring information only. It '
                  'does not replace certified gas detectors, equipment '
                  'safeguards, operating procedures, or professional safety '
                  'advice. Do not rely on this app as the sole means of '
                  'detecting or responding to a hazardous condition.',
            ),
          ],
        ),
      ),
    );
  }
}

class _AboutSection extends StatelessWidget {
  final String title;
  final String body;

  const _AboutSection({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    AppColors.syncBrightness(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              body,
              style: TextStyle(
                fontSize: 13,
                height: 1.5,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
