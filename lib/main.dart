import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:firebase_core/firebase_core.dart';
import 'package:app_links/app_links.dart';

import 'screens/splash_screen.dart';
import 'firebase_options.dart';
import 'theme/app_theme.dart';
import 'services/theme_mode_service.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/reset_password_screen.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await ThemeModeService.instance.load();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const SmartBiogasApp());
}

class SmartBiogasApp extends StatefulWidget {
  const SmartBiogasApp({super.key});

  @override
  State<SmartBiogasApp> createState() => _SmartBiogasAppState();
}

class _SmartBiogasAppState extends State<SmartBiogasApp> {
  late final AppLinks _appLinks;
  StreamSubscription<Uri>? _linkSubscription;

  String? _lastHandledCode;

  bool _initialLinkChecked = false;
  Uri? _pendingLink;

  @override
  void initState() {
    super.initState();

    _appLinks = AppLinks();
    _initializeAppLinks();
  }

  Future<void> _initializeAppLinks() async {
    _linkSubscription = _appLinks.uriLinkStream.listen(
      (uri) {
        // Wait until initial link checking is complete.
        if (!_initialLinkChecked) {
          _pendingLink = uri;
          return;
        }

        _handleIncomingLink(uri);
      },
      onError: (error) {
        debugPrint('App Link Error: $error');
      },
    );

    final initialUri = await _appLinks.getInitialLink();

    if (!mounted) return;

    if (initialUri != null) {
      _handleIncomingLink(initialUri, launchedFromLink: true);
    }

    _initialLinkChecked = true;

    // Process any link received while checking initial link.
    final pendingLink = _pendingLink;
    _pendingLink = null;

    if (pendingLink != null) {
      _handleIncomingLink(pendingLink);
    }
  }

  Uri? _findActionUri(Uri uri) {
    if (uri.queryParameters.containsKey('oobCode')) {
      return uri;
    }

    for (final key in ['link', 'deep_link_id']) {
      final nestedLink = uri.queryParameters[key];

      if (nestedLink != null) {
        final nestedUri = Uri.tryParse(nestedLink);

        if (nestedUri != null) {
          final result = _findActionUri(nestedUri);

          if (result != null) {
            return result;
          }
        }
      }
    }

    return null;
  }

  void _handleIncomingLink(Uri uri, {bool launchedFromLink = false}) {
    debugPrint('Incoming App Link: $uri');

    final actionUri = _findActionUri(uri);

    if (actionUri == null) {
      debugPrint('No Firebase action code found.');
      return;
    }

    final mode = actionUri.queryParameters['mode'];
    final oobCode = actionUri.queryParameters['oobCode'];

    if (mode != 'resetPassword' || oobCode == null || oobCode.isEmpty) {
      debugPrint('Not a valid password reset link.');
      return;
    }

    if (_lastHandledCode == oobCode) {
      debugPrint('Reset link already handled.');
      return;
    }

    final navigator = navigatorKey.currentState;

    if (navigator == null) {
      debugPrint('Navigator is not ready.');
      return;
    }

    _lastHandledCode = oobCode;

    if (launchedFromLink) {
      // Cold start: use Login as the base screen.
      navigator.pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }

    // Running app: preserve the existing Login Screen.
    navigator.push(
      MaterialPageRoute(builder: (_) => ResetPasswordScreen(oobCode: oobCode)),
    );

    debugPrint('Reset Password Screen opened.');
  }

  @override
  void dispose() {
    _linkSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeModeService = ThemeModeService.instance;
    return AnimatedBuilder(
      animation: themeModeService,
      builder: (context, _) {
        return MaterialApp(
          navigatorKey: navigatorKey,
          title: 'Smart Biogas Monitor',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeModeService.isDarkMode
              ? ThemeMode.dark
              : ThemeMode.light,
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [Locale('en')],
          home: const SplashScreen(),
        );
      },
    );
  }
}
