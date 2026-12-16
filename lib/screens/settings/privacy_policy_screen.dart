import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    AppColors.syncBrightness(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy Policy')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: const [
            _PolicyNotice(),
            SizedBox(height: 18),
            _PolicySection(
              title: 'Information used by the app',
              paragraphs: [
                'When an account is registered, Firebase Authentication '
                    'manages the email/password credentials and the app sets '
                    'the account display name. The registration address is '
                    'not saved by this prototype.',
                'Profile display name, notification preferences, safety '
                    'thresholds, and sensor/history examples are currently '
                    'handled by local mock repositories in app memory. These '
                    'examples are not live sensor data and are not synchronized '
                    'to a database.',
                'The app does not request device GPS location in its current '
                    'implementation.',
              ],
            ),
            SizedBox(height: 12),
            _PolicySection(
              title: 'How information is used',
              paragraphs: [
                'Account information is used to create and access an account. '
                    'Local sample monitoring information is used to demonstrate '
                    'history and report screens. Saved preferences are local '
                    'prototype configuration only.',
                'Notification preference settings do not currently cause the '
                    'app to send notifications. Safety-threshold settings do '
                    'not currently evaluate readings or generate alerts.',
              ],
            ),
            SizedBox(height: 12),
            _PolicySection(
              title: 'Storage and service providers',
              paragraphs: [
                'Firebase Authentication is used for account credentials. '
                    'The application does not currently use Cloud Firestore or '
                    'Firebase Realtime Database. Local mock settings and '
                    'readings are held in memory and may be reset when the app '
                    'restarts. Realtime Database integration is planned but '
                    'has not been connected.',
                'Google Firebase processes authentication data under its own '
                    'terms and privacy information: '
                    'https://firebase.google.com/support/privacy',
              ],
            ),
            SizedBox(height: 12),
            _PolicySection(
              title: 'Retention and deletion',
              paragraphs: [
                'Local mock settings are held in memory and do not have a '
                    'persistent retention period. Firebase Authentication '
                    'accounts are managed by the configured Firebase project. '
                    'The app does not provide an in-app account-deletion '
                    'control. Contact the organization operating this '
                    'installation to request account deletion.',
              ],
            ),
            SizedBox(height: 12),
            _PolicySection(
              title: 'Policy updates',
              paragraphs: [
                'This policy describes the current app implementation and '
                    'may need to be updated if data collection or services '
                    'change. The project operator should provide an up-to-date '
                    'contact and review this policy before public release.',
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PolicyNotice extends StatelessWidget {
  const _PolicyNotice();

  @override
  Widget build(BuildContext context) {
    AppColors.syncBrightness(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        'Privacy information for Smart Biogas Monitor. The project operator '
        'should review and adapt this notice to its actual deployment and '
        'applicable privacy requirements.',
        style: TextStyle(
          fontSize: 13,
          height: 1.4,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}

class _PolicySection extends StatelessWidget {
  final String title;
  final List<String> paragraphs;

  const _PolicySection({required this.title, required this.paragraphs});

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
            for (var index = 0; index < paragraphs.length; index++) ...[
              if (index > 0) const SizedBox(height: 8),
              Text(
                paragraphs[index],
                style: TextStyle(
                  fontSize: 13,
                  height: 1.5,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
