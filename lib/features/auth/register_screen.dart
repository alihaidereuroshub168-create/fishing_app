import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_colors.dart';
import '../../core/app_routes.dart';
import '../../core/l10n.dart';
import '../../data/api/api_client.dart';
import '../../widgets/language_toggle.dart';
import '../../widgets/primary_pill_button.dart';
import 'session_provider.dart';

/// Register: name, restaurant, email, address and password.
/// Calls POST /api/auth/register; goes to Home on success.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _restaurantController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _restaurantController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _onRegister() async {
    if (_loading) return;
    final L10n l = L10n(ref.read(languageProvider));
    final String name = _nameController.text.trim();
    final String restaurant = _restaurantController.text.trim();
    final String email = _emailController.text.trim();
    final String address = _addressController.text.trim();
    final String password = _passwordController.text;

    final bool emailValid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
        .hasMatch(email);

    setState(() {
      if (name.isEmpty ||
          restaurant.isEmpty ||
          email.isEmpty ||
          address.isEmpty ||
          password.isEmpty) {
        _error = l.completeAllFields;
      } else if (!emailValid) {
        _error = l.invalidEmail;
      } else if (password.length < 6) {
        _error = l.passwordMin6;
      } else {
        _error = null;
      }
    });
    if (_error != null) return;

    setState(() => _loading = true);
    try {
      await ref
          .read(sessionProvider.notifier)
          .register(
            name: name,
            email: email,
            password: password,
            restaurantName: restaurant,
            address: address,
          );
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(AppRoutes.home);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final L10n l = L10n(ref.watch(languageProvider));

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => Navigator.of(context).pop(),
                      child: const Padding(
                        padding: EdgeInsets.all(8),
                        child: Icon(
                          Icons.chevron_left,
                          size: 26,
                          color: AppColors.headingInk,
                        ),
                      ),
                    ),
                    const Spacer(),
                    const LanguageToggle(),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  l.registerTitle,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.headingInk,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l.registerSubtitle,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    color: AppColors.grayLabel,
                  ),
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.fromLTRB(22, 26, 22, 28),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.bodyText.withValues(alpha: 0.08),
                        blurRadius: 22,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _field(
                        _nameController,
                        l.name,
                        TextInputType.name,
                        TextInputAction.next,
                      ),
                      const SizedBox(height: 14),
                      _field(
                        _restaurantController,
                        l.restaurant,
                        TextInputType.text,
                        TextInputAction.next,
                      ),
                      const SizedBox(height: 14),
                      _field(
                        _emailController,
                        l.email,
                        TextInputType.emailAddress,
                        TextInputAction.next,
                      ),
                      const SizedBox(height: 14),
                      _field(
                        _addressController,
                        l.address,
                        TextInputType.streetAddress,
                        TextInputAction.next,
                      ),
                      const SizedBox(height: 14),
                      _field(
                        _passwordController,
                        l.password,
                        TextInputType.visiblePassword,
                        TextInputAction.done,
                        obscure: true,
                      ),
                      if (_error != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Text(
                            _error!,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 12.5,
                              color: Colors.red,
                            ),
                          ),
                        ),
                      const SizedBox(height: 26),
                      PrimaryPillButton(
                        label: _loading ? l.registering : l.registerButton,
                        width: double.infinity,
                        onPressed: _loading ? null : _onRegister,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String hint,
    TextInputType keyboardType,
    TextInputAction action, {
    bool obscure = false,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      textInputAction: action,
      obscureText: obscure,
      onSubmitted: action == TextInputAction.done ? (_) => _onRegister() : null,
      style: const TextStyle(
        fontFamily: 'Inter',
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: AppColors.bodyText,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: AppColors.inputHint,
        ),
        filled: true,
        fillColor: AppColors.inputFill,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.2),
        ),
      ),
    );
  }
}
