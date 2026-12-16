import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_routes.dart';
import 'session_provider.dart';

/// Splash: salmon photo full screen + 50% black overlay + Kasani Fish logo.
/// Restores the saved session, then goes to Home (logged in) or Welcome.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    final SessionNotifier session = ref.read(sessionProvider.notifier);
    await Future.wait([
      Future<void>.delayed(const Duration(seconds: 2)),
      session.restore(),
    ]);
    if (!mounted) return;
    final bool loggedIn = ref.read(sessionProvider).isLoggedIn;
    Navigator.of(context)
        .pushReplacementNamed(loggedIn ? AppRoutes.home : AppRoutes.welcome);
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset('assets/images/splash-bg.png', fit: BoxFit.cover),
            Container(color: Colors.black.withValues(alpha: 0.5)),
            SafeArea(
              child: Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: const EdgeInsets.only(top: 120),
                  child: Image.asset(
                    'assets/images/logo-kasani.png',
                    width: 150,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
