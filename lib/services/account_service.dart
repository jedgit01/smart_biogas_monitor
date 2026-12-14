import 'package:firebase_auth/firebase_auth.dart';

import '../models/account_profile.dart';

abstract interface class AccountService {
  Future<AccountProfile> loadProfile();

  Future<void> saveDisplayName(String displayName);
}

class LocalAccountService implements AccountService {
  LocalAccountService({AccountProfile? initialProfile})
    : _profile = initialProfile ?? _demoProfile;

  static final LocalAccountService instance = LocalAccountService._();

  LocalAccountService._() : _profile = _demoProfile;

  static const AccountProfile _demoProfile = AccountProfile(
    fullName: 'Demo Operator',
    email: 'demo@example.test',
    address: 'Sample digester site (mock)',
  );

  AccountProfile _profile;

  @override
  Future<AccountProfile> loadProfile() async => _profile;

  @override
  Future<void> saveDisplayName(String displayName) async {
    final trimmedName = displayName.trim();
    if (trimmedName.isEmpty) {
      throw ArgumentError.value(
        displayName,
        'displayName',
        'Name is required.',
      );
    }

    _profile = AccountProfile(
      fullName: trimmedName,
      email: _profile.email,
      address: _profile.address,
    );
  }
}

abstract interface class CredentialService {
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });
}

class FirebaseCredentialService implements CredentialService {
  FirebaseCredentialService({FirebaseAuth? auth}) : _providedAuth = auth;

  final FirebaseAuth? _providedAuth;

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final auth = _providedAuth ?? FirebaseAuth.instance;
    final user = auth.currentUser;
    if (user == null) {
      throw const AccountServiceException('Sign in to change your password.');
    }

    final email = user.email;
    if (email == null || email.isEmpty) {
      throw const AccountServiceException(
        'This account does not use email and password sign-in.',
      );
    }
    if (!user.providerData.any(
      (provider) => provider.providerId == 'password',
    )) {
      throw const AccountServiceException(
        'Password changes are only available for email and password accounts.',
      );
    }

    await user.reauthenticateWithCredential(
      EmailAuthProvider.credential(email: email, password: currentPassword),
    );
    await user.updatePassword(newPassword);
  }
}

class AccountServiceException implements Exception {
  final String message;

  const AccountServiceException(this.message);

  @override
  String toString() => message;
}
