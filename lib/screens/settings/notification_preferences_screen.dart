import 'package:material_ui/material_ui.dart';

import '../../models/monitoring_preferences.dart';
import '../../services/monitoring_preferences_service.dart';
import '../../theme/app_colors.dart';

class NotificationPreferencesScreen extends StatefulWidget {
  final NotificationPreferencesService? service;

  const NotificationPreferencesScreen({super.key, this.service});

  @override
  State<NotificationPreferencesScreen> createState() =>
      _NotificationPreferencesScreenState();
}

class _NotificationPreferencesScreenState
    extends State<NotificationPreferencesScreen> {
  late final NotificationPreferencesService _service;
  NotificationPreferences _preferences = const NotificationPreferences();
  bool _isLoading = true;
  bool _isSaving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? LocalNotificationPreferencesService.instance;
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final preferences = await _service.load();
      if (!mounted) return;
      setState(() {
        _preferences = preferences;
        _isLoading = false;
      });
    } on Exception {
      if (!mounted) return;
      setState(() {
        _error = 'Unable to load preferences. Please try again.';
        _isLoading = false;
      });
    }
  }

  Future<void> _savePreferences(
    NotificationPreferences updatedPreferences,
  ) async {
    if (_isSaving) return;

    final previousPreferences = _preferences;
    setState(() {
      _preferences = updatedPreferences;
      _isSaving = true;
    });
    try {
      await _service.save(updatedPreferences);
      if (!mounted) return;
      _showMessage('Notification preference saved locally on this device.');
    } on Exception {
      if (!mounted) return;
      setState(() => _preferences = previousPreferences);
      _showMessage('Unable to save the preference. Please try again.');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    AppColors.syncBrightness(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Notification Preferences')),
      body: SafeArea(
        child: _isLoading
            ? Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              )
            : _error != null
            ? _LoadError(message: _error!, onRetry: _loadPreferences)
            : ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const _NotificationNotice(),
                  const SizedBox(height: 22),
                  Text(
                    'Delivery preferences',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _PreferenceTile(
                    title: 'In-app notifications',
                    subtitle:
                        'Local preference only; alert display is not '
                        'connected to a live alert source.',
                    value: _preferences.inAppNotifications,
                    isSaving: _isSaving,
                    onChanged: (value) => _savePreferences(
                      _preferences.copyWith(inAppNotifications: value),
                    ),
                  ),
                  _PreferenceTile(
                    title: 'Push notifications',
                    subtitle: 'Push delivery is not configured.',
                    value: _preferences.pushNotifications,
                    isSaving: _isSaving,
                    onChanged: (value) => _savePreferences(
                      _preferences.copyWith(pushNotifications: value),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Alert categories',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _PreferenceTile(
                    title: 'Warning alerts',
                    subtitle: 'Preferences for warning-level events.',
                    value: _preferences.warningAlerts,
                    isSaving: _isSaving,
                    onChanged: (value) => _savePreferences(
                      _preferences.copyWith(warningAlerts: value),
                    ),
                  ),
                  _PreferenceTile(
                    title: 'Critical alerts',
                    subtitle: 'Preferences for critical events.',
                    value: _preferences.criticalAlerts,
                    isSaving: _isSaving,
                    onChanged: (value) => _savePreferences(
                      _preferences.copyWith(criticalAlerts: value),
                    ),
                  ),
                  _PreferenceTile(
                    title: 'System updates',
                    subtitle: 'Preferences for system status updates.',
                    value: _preferences.systemUpdates,
                    isSaving: _isSaving,
                    onChanged: (value) => _savePreferences(
                      _preferences.copyWith(systemUpdates: value),
                    ),
                  ),
                  if (_isSaving) ...[
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      color: AppColors.primary,
                      minHeight: 2,
                    ),
                  ],
                ],
              ),
      ),
    );
  }
}

class _NotificationNotice extends StatelessWidget {
  const _NotificationNotice();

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
        'These preferences are saved locally on this device. The app does '
        'not yet generate in-app alerts, and push notification delivery is '
        'not configured.',
        style: TextStyle(
          fontSize: 13,
          height: 1.4,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}

class _PreferenceTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool value;
  final bool isSaving;
  final ValueChanged<bool> onChanged;

  const _PreferenceTile({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.isSaving,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    AppColors.syncBrightness(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: SwitchListTile(
        value: value,
        onChanged: isSaving ? null : onChanged,
        activeThumbColor: AppColors.primary,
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
          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _LoadError({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    AppColors.syncBrightness(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.danger),
            ),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
