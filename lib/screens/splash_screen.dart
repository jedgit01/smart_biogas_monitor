import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'auth/login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    Timer(const Duration(seconds: 3), () {
      if (!mounted) return;

      // Do not navigate if another screen is currently on top.
      if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;

      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => const LoginScreen()));
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset('assets/images/app_icon.png', width: 130, height: 130),
            const SizedBox(height: 24),
            const Text(
              'Smart Biogas Monitor',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: Color(0xFF176B3A),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Smart • Sustainable • Renewable',
              style: TextStyle(fontSize: 13, color: Colors.grey),
            ),
            const SizedBox(height: 35),
            SizedBox(
              width: 130,
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  return LinearProgressIndicator(
                    value: null,
                    backgroundColor: const Color(0xFFE5F2E9),
                    color: const Color(0xFF269B50),
                    borderRadius: BorderRadius.circular(20),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Initializing system...',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
