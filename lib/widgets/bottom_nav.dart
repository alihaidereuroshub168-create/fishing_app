import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/app_colors.dart';
import '../core/l10n.dart';
import '../features/cart/cart_provider.dart';
import '../features/home/tab_provider.dart';

/// Bottom navigation: Inicio · Historial · Carrito (badge) · Favoritos · Perfil.
class BottomNav extends ConsumerWidget {
  const BottomNav({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int selected = ref.watch(selectedTabProvider);
    final int cartCount = ref.watch(cartCountProvider);
    final L10n l = L10n(ref.watch(languageProvider));
    final List<_NavItem> items = [
      _NavItem(label: l.navHome, icon: Icons.home_rounded),
      _NavItem(label: l.navHistory, icon: Icons.receipt_long_rounded),
      _NavItem(label: l.navCart, icon: Icons.shopping_cart_rounded),
      _NavItem(label: l.navFavorites, icon: Icons.favorite_rounded),
      _NavItem(label: l.navProfile, icon: Icons.person_rounded),
    ];

    return Container(
      height: 70,
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: Color(0xFFE6EEEE))),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            for (int i = 0; i < items.length; i++)
              Expanded(
                child: _TabButton(
                  item: items[i],
                  selected: selected == i,
                  badgeCount: i == 2 ? cartCount : 0,
                  onTap: () => ref.read(selectedTabProvider.notifier).select(i),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NavItem {
  const _NavItem({required this.label, required this.icon});

  final String label;
  final IconData icon;
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.item,
    required this.selected,
    required this.badgeCount,
    required this.onTap,
  });

  final _NavItem item;
  final bool selected;
  final int badgeCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  item.icon,
                  size: 22,
                  color: selected ? AppColors.primary : AppColors.grayLabel,
                ),
                if (badgeCount > 0)
                  Positioned(
                    top: -4,
                    right: -10,
                    child: Container(
                      constraints: const BoxConstraints(
                        minWidth: 18,
                        minHeight: 18,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '$badgeCount',
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.white,
                          height: 1.2,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              item.label,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 10,
                fontWeight: FontWeight.w400,
                color: AppColors.grayLabel,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
