import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_colors.dart';
import '../../core/app_routes.dart';
import '../../core/l10n.dart';
import '../../data/api/api_client.dart';
import '../../data/models/user.dart';
import '../../widgets/language_toggle.dart';
import '../auth/session_provider.dart';
import '../cart/cart_provider.dart';
import '../home/tab_provider.dart';
import 'perfil_provider.dart';

/// Profile: banner, user data, orders shortcut, language, edit and logout.
class PerfilScreen extends ConsumerWidget {
  const PerfilScreen({super.key});

  String _initials(String name) {
    final List<String> parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    final String first = parts.first[0];
    final String second = parts.length > 1 ? parts[1][0] : '';
    return (first + second).toUpperCase();
  }

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    await ref.read(sessionProvider.notifier).logout();
    if (!context.mounted) return;
    ref.read(cartProvider.notifier).clear();
    ref.read(selectedTabProvider.notifier).select(0);
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(AppRoutes.welcome, (Route<dynamic> _) => false);
  }

  Future<void> _openEditDialog(BuildContext context, WidgetRef ref) async {
    final User? user = ref.read(userProvider);
    if (user == null) return;
    final L10n l = L10n(ref.read(languageProvider));
    final _ProfileFormData? result = await showDialog<_ProfileFormData>(
      context: context,
      builder: (_) => _EditProfileDialog(user: user, l: l),
    );
    if (result == null) return;
    try {
      await ref
          .read(sessionProvider.notifier)
          .updateProfile(
            name: result.name,
            email: result.email,
            restaurantName: result.restaurantName,
            address: result.address,
          );
    } on ApiException catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final User? user = ref.watch(userProvider);
    final L10n l = L10n(ref.watch(languageProvider));

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _buildHeader(ref, l),
              Expanded(
                child: user == null
                    ? const Center(child: CircularProgressIndicator())
                    : SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Image.asset(
                                'assets/images/perfil-banner.png',
                                height: 118,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(height: 22),
                            _buildIdentity(user, l),
                            const SizedBox(height: 22),
                            _buildInfoCard(user, l),
                            const SizedBox(height: 16),
                            _buildLanguageCard(l),
                            const SizedBox(height: 10),
                            _buildOption(
                              icon: Icons.receipt_long_rounded,
                              label: l.myOrders,
                              onTap: () => ref
                                  .read(selectedTabProvider.notifier)
                                  .select(1),
                            ),
                            const SizedBox(height: 10),
                            _buildOption(
                              icon: Icons.edit_outlined,
                              label: l.editProfile,
                              onTap: () => _openEditDialog(context, ref),
                            ),
                            const SizedBox(height: 10),
                            _buildOption(
                              icon: Icons.logout_rounded,
                              label: l.logout,
                              color: Colors.red,
                              onTap: () => _logout(context, ref),
                            ),
                          ],
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(WidgetRef ref, L10n l) {
    return Container(
      width: double.infinity,
      color: AppColors.white,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Text(
            l.profileTitle,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 16.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
              color: AppColors.headingInk,
            ),
          ),
          Positioned(
            left: 2,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => ref.read(selectedTabProvider.notifier).select(0),
              child: const Padding(
                padding: EdgeInsets.all(8),
                child: Icon(
                  Icons.chevron_left,
                  size: 26,
                  color: AppColors.headingInk,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIdentity(User user, L10n l) {
    return Row(
      children: [
        Container(
          width: 68,
          height: 68,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Text(
            _initials(user.name),
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                user.name,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.headingInk,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Text(
                  l.roleLabel(user.role),
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCard(User user, L10n l) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          _infoRow(l.restaurantLabel, user.restaurantName),
          _infoRow(l.email, user.email),
          _infoRow(l.address, user.address, last: true),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value, {bool last = false}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(bottom: last ? 0 : 12, top: last ? 0 : 0),
      margin: EdgeInsets.only(bottom: last ? 0 : 12),
      decoration: last
          ? null
          : const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 12.5,
              color: AppColors.grayLabel,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: AppColors.bodyText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageCard(L10n l) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.language_rounded,
            size: 21,
            color: AppColors.bodyText,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              l.language,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.bodyText,
              ),
            ),
          ),
          const LanguageToggle(),
        ],
      ),
    );
  }

  Widget _buildOption({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color color = AppColors.bodyText,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Icon(icon, size: 21, color: color),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right,
              size: 22,
              color: AppColors.grayLabel,
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileFormData {
  const _ProfileFormData({
    required this.name,
    required this.email,
    required this.restaurantName,
    required this.address,
  });

  final String name;
  final String email;
  final String restaurantName;
  final String address;
}

class _EditProfileDialog extends StatefulWidget {
  const _EditProfileDialog({required this.user, required this.l});

  final User user;
  final L10n l;

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _restaurantController;
  late final TextEditingController _addressController;

  String? _error;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.name);
    _emailController = TextEditingController(text: widget.user.email);
    _restaurantController = TextEditingController(
      text: widget.user.restaurantName,
    );
    _addressController = TextEditingController(text: widget.user.address);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _restaurantController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _save() {
    final L10n l = widget.l;
    final String name = _nameController.text.trim();
    final String email = _emailController.text.trim();
    final String restaurant = _restaurantController.text.trim();
    final String address = _addressController.text.trim();
    final bool emailValid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
        .hasMatch(email);

    if (name.isEmpty || restaurant.isEmpty || address.isEmpty) {
      setState(() => _error = l.completeAllFields);
      return;
    }
    if (!emailValid) {
      setState(() => _error = l.invalidEmail);
      return;
    }
    Navigator.of(context).pop(
      _ProfileFormData(
        name: name,
        email: email,
        restaurantName: restaurant,
        address: address,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final L10n l = widget.l;
    return AlertDialog(
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        l.editProfile,
        style: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: AppColors.headingInk,
        ),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _field(_nameController, l.name, TextInputType.name),
            const SizedBox(height: 12),
            _field(_emailController, l.email, TextInputType.emailAddress),
            const SizedBox(height: 12),
            _field(_restaurantController, l.restaurant, TextInputType.text),
            const SizedBox(height: 12),
            _field(_addressController, l.address, TextInputType.streetAddress),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  _error!,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    color: Colors.red,
                  ),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            l.cancel,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.w600,
              color: AppColors.grayLabel,
            ),
          ),
        ),
        TextButton(
          onPressed: _save,
          child: Text(
            l.save,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _field(
    TextEditingController controller,
    String hint,
    TextInputType keyboardType,
  ) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(
        fontFamily: 'Inter',
        fontSize: 15,
        color: AppColors.bodyText,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 15,
          color: AppColors.inputHint,
        ),
        filled: true,
        fillColor: AppColors.inputFill,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.2),
        ),
      ),
    );
  }
}
