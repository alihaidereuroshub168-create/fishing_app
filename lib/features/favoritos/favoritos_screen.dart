import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_colors.dart';
import '../../core/l10n.dart';
import '../../data/api/api_client.dart';
import '../../data/mock/mock_products.dart';
import '../../widgets/primary_pill_button.dart';
import '../../widgets/quantity_stepper.dart';
import '../home/tab_provider.dart';
import 'favoritos_provider.dart';

/// Favoritos: cyan product names, stepper, "Agregar al carrito" pill.
class FavoritosScreen extends ConsumerWidget {
  const FavoritosScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<FavItem>> favoritesAsync = ref.watch(
      favoritosProvider,
    );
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
                child: favoritesAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (Object e, StackTrace _) => Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            e.toString(),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 14,
                              color: AppColors.bodyText,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: () => ref.invalidate(favoritosProvider),
                            child: Text(
                              l.retry,
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  data: (List<FavItem> favorites) => SingleChildScrollView(
                    child: Column(
                      children: [
                        for (final FavItem item in favorites)
                          _buildFavoriteRow(ref, item),
                      ],
                    ),
                  ),
                ),
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(0, 22, 0, 30),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.bodyText.withValues(alpha: 0.08),
                      blurRadius: 18,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: Center(
                  child: PrimaryPillButton(
                    label: l.addToCart,
                    width: 313,
                    onPressed: () {
                      ref.read(favoritosProvider.notifier).addToCart();
                      ref.read(selectedTabProvider.notifier).select(2);
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _removeFavorite(WidgetRef ref, FavItem item) async {
    try {
      await ref
          .read(favoritosProvider.notifier)
          .removeFavorite(item.product.id);
      if (!ref.context.mounted) return;
      ScaffoldMessenger.of(ref.context).showSnackBar(
        SnackBar(
          content: Text(L10n(ref.read(languageProvider)).favoriteRemoved),
        ),
      );
    } on ApiException catch (e) {
      if (!ref.context.mounted) return;
      ScaffoldMessenger.of(ref.context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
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
            l.favoritesTitle,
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

  Widget _buildFavoriteRow(WidgetRef ref, FavItem item) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.product.name,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _removeFavorite(ref, item),
                      child: const Padding(
                        padding: EdgeInsets.only(left: 8),
                        child: Icon(
                          Icons.delete_outline_rounded,
                          size: 20,
                          color: AppColors.grayLabel,
                        ),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 210),
                    child: const Text(
                      favoriteSubtitle,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13,
                        height: 1.4,
                        color: AppColors.grayLabel,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          QuantityStepper(
            quantity: item.quantity,
            unit: item.product.unit,
            onMinus: () => ref
                .read(favoritosProvider.notifier)
                .changeQty(item.product.id, -1),
            onPlus: () => ref
                .read(favoritosProvider.notifier)
                .changeQty(item.product.id, 1),
          ),
        ],
      ),
    );
  }
}
