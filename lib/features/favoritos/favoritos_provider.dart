import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/product.dart';
import '../../data/repositories/product_repository.dart';
import '../cart/cart_provider.dart';

class FavItem {
  const FavItem({required this.product, required this.quantity});

  final Product product;
  final int quantity;

  FavItem copyWith({int? quantity}) {
    return FavItem(product: product, quantity: quantity ?? this.quantity);
  }
}

final favoritosProvider =
    AsyncNotifierProvider<FavoritosNotifier, List<FavItem>>(
      FavoritosNotifier.new,
    );

class FavoritosNotifier extends AsyncNotifier<List<FavItem>> {
  @override
  Future<List<FavItem>> build() async {
    final List<Product> favorites = await ref
        .watch(productRepositoryProvider)
        .getFavorites();
    return favorites.map((p) => FavItem(product: p, quantity: 0)).toList();
  }

  void changeQty(String productId, int delta) {
    final List<FavItem>? items = state.value;
    if (items == null) return;
    state = AsyncData([
      for (final FavItem item in items)
        if (item.product.id == productId)
          item.copyWith(quantity: math.max(0, item.quantity + delta))
        else
          item,
    ]);
  }

  /// Adds a favorite on the backend and to the list.
  Future<void> addFavorite(Product product) async {
    await ref.read(productRepositoryProvider).addFavorite(product.id);
    final List<FavItem> items = state.value ?? const [];
    if (items.any((i) => i.product.id == product.id)) return;
    state = AsyncData([...items, FavItem(product: product, quantity: 0)]);
  }

  /// Removes a favorite from the backend and from the list.
  Future<void> removeFavorite(String productId) async {
    await ref.read(productRepositoryProvider).removeFavorite(productId);
    final List<FavItem>? items = state.value;
    if (items == null) return;
    state = AsyncData([
      for (final FavItem item in items)
        if (item.product.id != productId) item,
    ]);
  }

  /// Adds every favorite with quantity > 0 to the shared cart provider.
  void addToCart() {
    final List<FavItem>? items = state.value;
    if (items == null) return;
    final CartNotifier cart = ref.read(cartProvider.notifier);
    for (final FavItem item in items) {
      if (item.quantity > 0) {
        cart.addQty(item.product, item.quantity);
      }
    }
    state = AsyncData([
      for (final FavItem item in items) item.copyWith(quantity: 0),
    ]);
  }
}
