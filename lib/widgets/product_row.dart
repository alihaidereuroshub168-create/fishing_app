import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/app_colors.dart';
import '../data/api/api_client.dart';
import '../data/models/product.dart';
import '../features/cart/cart_provider.dart';
import '../features/favoritos/favoritos_provider.dart';
import 'quantity_stepper.dart';

/// Product row: name on the left, favorite heart, quantity stepper + unit.
/// Reads and updates the shared cart and favorites providers.
class ProductRow extends ConsumerWidget {
  const ProductRow({super.key, required this.product});

  final Product product;

  Future<void> _toggleFavorite(BuildContext context, WidgetRef ref) async {
    final FavoritosNotifier favorites = ref.read(favoritosProvider.notifier);
    try {
      if (_isFavorite(ref)) {
        await favorites.removeFavorite(product.id);
      } else {
        await favorites.addFavorite(product);
      }
    } on ApiException catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  bool _isFavorite(WidgetRef ref) {
    final List<FavItem>? items = ref.watch(favoritosProvider).value;
    if (items == null) return false;
    return items.any((item) => item.product.id == product.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int quantity = ref.watch(
      cartProvider.select((cart) => cart[product.id]?.quantity ?? 0),
    );
    final bool favorite = _isFavorite(ref);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 17),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Text(
                product.name,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 15.5,
                  fontWeight: FontWeight.w500,
                  color: AppColors.bodyText,
                ),
              ),
            ),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _toggleFavorite(context, ref),
            child: Padding(
              padding: const EdgeInsets.only(right: 10),
              child: Icon(
                favorite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                size: 21,
                color: favorite ? AppColors.primary : AppColors.grayLabel,
              ),
            ),
          ),
          QuantityStepper(
            quantity: quantity,
            unit: product.unit,
            onMinus: () =>
                ref.read(cartProvider.notifier).changeQty(product, -1),
            onPlus: () => ref.read(cartProvider.notifier).changeQty(product, 1),
          ),
        ],
      ),
    );
  }
}
