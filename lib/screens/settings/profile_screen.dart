import 'package:material_ui/material_ui.dart';

import '../../models/account_profile.dart';
import '../../services/account_service.dart';
import '../../theme/app_colors.dart';

class ProfileScreen extends StatefulWidget {
  final AccountService? service;

  const ProfileScreen({super.key, this.service});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  late final AccountService _service;
  AccountProfile? _profile;
  bool _isLoading = true;
  bool _isSaving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? LocalAccountService.instance;
    _loadProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final profile = await _service.loadProfile();
      if (!mounted) return;
      _profile = profile;
      _nameController.text = profile.fullName;
      setState(() => _isLoading = false);
    } on Exception {
      if (!mounted) return;
      setState(() {
        _error = 'Profile information is unavailable. Please try again.';
        _isLoading = false;
      });
    }
  }

  Future<void> _saveProfile() async {
    if (_isSaving || !_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      await _service.saveDisplayName(_nameController.text.trim());
      if (!mounted) return;
      _showMessage('Display name saved on this device.');
    } on Exception {
      if (!mounted) return;
      _showMessage('Unable to save the display name. Please try again.');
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
      appBar: AppBar(title: const Text('Profile')),
      body: SafeArea(
        child: _isLoading
            ? Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              )
            : _error != null
            ? _ProfileLoadError(message: _error!, onRetry: _loadProfile)
            : Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Text(
                      'Local demo profile',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TextFormField(
                              key: const ValueKey('profile-full-name'),
                              controller: _nameController,
                              textCapitalization: TextCapitalization.words,
                              decoration: const InputDecoration(
                                labelText: 'Display name',
                                prefixIcon: Icon(Icons.person_outline_rounded),
                              ),
                              validator: (value) =>
                                  value == null || value.trim().isEmpty
                                  ? 'Please enter a display name.'
                                  : null,
                            ),
                            const SizedBox(height: 16),
                            _ProfileValue(
                              label: 'Email address',
                              value: _profile?.email ?? '',
                              icon: Icons.email_outlined,
                            ),
                            const SizedBox(height: 16),
                            _ProfileValue(
                              label: 'Address',
                              value: _profile?.address ?? '',
                              icon: Icons.location_on_outlined,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Profile changes are stored locally for this prototype; '
                      'they are not synchronized to a database.',
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.4,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 18),
                    ElevatedButton.icon(
                      onPressed: _isSaving ? null : _saveProfile,
                      icon: _isSaving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.save_outlined),
                      label: Text(_isSaving ? 'Saving...' : 'Save profile'),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _ProfileValue extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _ProfileValue({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    AppColors.syncBrightness(context);
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
      ),
      child: Text(value),
    );
  }
}

class _ProfileLoadError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ProfileLoadError({required this.message, required this.onRetry});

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
