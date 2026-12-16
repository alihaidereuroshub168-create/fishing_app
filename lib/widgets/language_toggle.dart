import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app_colors.dart';
import '../core/l10n.dart';

/// Small EN | FR segmented toggle.
class LanguageToggle extends ConsumerWidget {
  const LanguageToggle({super.key, this.onDark = false});

  /// Use over a dark image (white border/background).
  final bool onDark;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLanguage current = ref.watch(languageProvider);

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: onDark
            ? AppColors.white.withValues(alpha: 0.92)
            : AppColors.white,
        borderRadius: BorderRadius.circular(100),
        border: Border.all(
          color: onDark ? Colors.transparent : AppColors.border,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _LangButton(
            label: 'EN',
            selected: current == AppLanguage.en,
            onTap: () =>
                ref.read(languageProvider.notifier).setLanguage(AppLanguage.en),
          ),
          _LangButton(
            label: 'FR',
            selected: current == AppLanguage.fr,
            onTap: () =>
                ref.read(languageProvider.notifier).setLanguage(AppLanguage.fr),
          ),
        ],
      ),
    );
  }
}

class _LangButton extends StatelessWidget {
  const _LangButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(100),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: selected ? AppColors.white : AppColors.grayLabel,
          ),
        ),
      ),
    );
  }
}
