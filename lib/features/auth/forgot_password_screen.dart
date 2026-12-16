import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_colors.dart';
import '../../core/l10n.dart';
import '../../data/api/api_client.dart';
import '../../widgets/language_toggle.dart';
import '../../widgets/primary_pill_button.dart';
import 'session_provider.dart';

/// Forgot password: enter email, get a 6-digit code, set a new password.
/// Dev mode: the server returns the code, so it is shown on screen.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _codeSent = false;
  bool _loading = false;
  String? _error;
  String? _info;

  @override
  void dispose() {
    _emailController.dispose();
    _codeController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    if (_loading) return;
    final L10n l = L10n(ref.read(languageProvider));
    final String email = _emailController.text.trim();
    final bool emailValid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
        .hasMatch(email);
    if (!emailValid) {
      setState(() => _error = l.invalidEmail);
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
      _info = null;
    });
    try {
      final String? code = await ref
          .read(sessionProvider.notifier)
          .requestPasswordReset(email);
      if (!mounted) return;
      setState(() {
        _loading = false;
        _codeSent = true;
        _info = code != null
            ? L10n(ref.read(languageProvider)).recoveryCodeDemo(code)
            : L10n(ref.read(languageProvider)).codeSentGeneric;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.message;
      });
    }
  }

  Future<void> _resetPassword() async {
    if (_loading) return;
    final L10n l = L10n(ref.read(languageProvider));
    final String email = _emailController.text.trim();
    final String code = _codeController.text.trim();
    final String password = _passwordController.text;

    String? error;
    if (code.length != 6) {
      error = l.enter6DigitCode;
    } else if (password.length < 6) {
      error = l.passwordMin6;
    }
    if (error != null) {
      setState(() => _error = error);
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await ref
          .read(sessionProvider.notifier)
          .resetPassword(email: email, code: code, newPassword: password);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l.passwordUpdated)));
      Navigator.of(context).pop();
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
                  l.forgotTitle,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.headingInk,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l.forgotSubtitle,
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
                        _emailController,
                        l.email,
                        TextInputType.emailAddress,
                        enabled: !_codeSent && !_loading,
                      ),
                      if (_info != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Text(
                            _info!,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      if (!_codeSent) ...[
                        const SizedBox(height: 22),
                        PrimaryPillButton(
                          label: _loading ? l.sending : l.sendCode,
                          width: double.infinity,
                          onPressed: _loading ? null : _sendCode,
                        ),
                      ] else ...[
                        const SizedBox(height: 14),
                        _field(
                          _codeController,
                          l.codeLabel,
                          TextInputType.number,
                          enabled: !_loading,
                        ),
                        const SizedBox(height: 14),
                        _field(
                          _passwordController,
                          l.newPassword,
                          TextInputType.visiblePassword,
                          enabled: !_loading,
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
                        const SizedBox(height: 22),
                        PrimaryPillButton(
                          label: _loading ? l.saving : l.changePassword,
                          width: double.infinity,
                          onPressed: _loading ? null : _resetPassword,
                        ),
                        const SizedBox(height: 10),
                        Center(
                          child: TextButton(
                            onPressed: _loading
                                ? null
                                : () {
                                    setState(() {
                                      _codeSent = false;
                                      _info = null;
                                      _error = null;
                                    });
                                  },
                            child: Text(
                              l.useAnotherEmail,
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontWeight: FontWeight.w600,
                                color: AppColors.bodyText,
                              ),
                            ),
                          ),
                        ),
                      ],
                      if (_error != null && !_codeSent)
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
    TextInputType keyboardType, {
    required bool enabled,
    bool obscure = false,
  }) {
    return TextField(
      controller: controller,
      enabled: enabled,
      keyboardType: keyboardType,
      obscureText: obscure,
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
        disabledBorder: OutlineInputBorder(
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
