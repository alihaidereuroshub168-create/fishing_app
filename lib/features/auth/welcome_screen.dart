import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_routes.dart';
import '../../core/l10n.dart';
import '../../widgets/language_toggle.dart';
import '../../widgets/primary_pill_button.dart';

/// Welcome: full-screen seafood image with the INGRESAR pill button at bottom.
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Size size = MediaQuery.sizeOf(context);
    final double width = math.min(313, size.width - 77);
    final L10n l = L10n(ref.watch(languageProvider));

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset('assets/images/welcome-screen.png', fit: BoxFit.cover),
            Positioned(
              top: 0,
              right: 16,
              child: SafeArea(child: LanguageToggle(onDark: true)),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: size.height * 0.19,
              child: Center(
                child: PrimaryPillButton(
                  label: l.welcomeButton,
                  width: width,
                  onPressed: () {
                    Navigator.of(context).pushNamed(AppRoutes.login);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
