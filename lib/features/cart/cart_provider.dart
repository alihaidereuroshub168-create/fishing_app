import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/mock/mock_products.dart';
import '../../data/models/product.dart';

/// One product line in the cart (single source of truth for the cart).
class CartLine {
  const CartLine({
    required this.productId,
    required this.name,
    required this.unit,
    required this.quantity,
    this.note,
  });

  final String productId;
  final String name;
  final String unit;
  final int quantity;
  final String? note;

  CartLine copyWith({int? quantity, String? note}) {
    return CartLine(
      productId: productId,
      name: name,
      unit: unit,
      quantity: quantity ?? this.quantity,
      note: note ?? this.note,
    );
  }
}

/// Cart state: product id -> line. Quantity 0 means the item is removed.
final cartProvider = NotifierProvider<CartNotifier, Map<String, CartLine>>(
  CartNotifier.new,
);

/// Total quantity shown on the bottom nav cart badge.
final cartCountProvider = Provider<int>((ref) {
  final Map<String, CartLine> cart = ref.watch(cartProvider);
  return cart.values.fold<int>(0, (sum, line) => sum + line.quantity);
});

class CartNotifier extends Notifier<Map<String, CartLine>> {
  @override
  Map<String, CartLine> build() {
    // Prototype demo state: Langostinos Jumbo (3) and Medallón de Atún (2).
    final Map<String, CartLine> initial = {};
    for (final String id in const ['3', '2']) {
      final Product product = mockProducts.firstWhere((p) => p.id == id);
      initial[id] = CartLine(
        productId: product.id,
        name: product.name,
        unit: product.unit,
        quantity: 1,
      );
    }
    return initial;
  }

  int quantityOf(String productId) => state[productId]?.quantity ?? 0;

  void changeQty(Product product, int delta) {
    final int current = quantityOf(product.id);
    final int next = math.max(0, current + delta);
    final Map<String, CartLine> updated = Map<String, CartLine>.of(state);
    if (next == 0) {
      updated.remove(product.id);
    } else {
      updated[product.id] = CartLine(
        productId: product.id,
        name: product.name,
        unit: product.unit,
        quantity: next,
        note: updated[product.id]?.note,
      );
    }
    state = updated;
  }

  void addQty(Product product, int quantity) {
    if (quantity <= 0) return;
    final int current = quantityOf(product.id);
    final Map<String, CartLine> updated = Map<String, CartLine>.of(state);
    updated[product.id] = CartLine(
      productId: product.id,
      name: product.name,
      unit: product.unit,
      quantity: current + quantity,
      note: updated[product.id]?.note,
    );
    state = updated;
  }

  void remove(String productId) {
    final Map<String, CartLine> updated = Map<String, CartLine>.of(state);
    updated.remove(productId);
    state = updated;
  }

  /// Changes the quantity of a cart line by id. Used by the Cart screen.
  void changeLineQty(String productId, int delta) {
    final CartLine? line = state[productId];
    if (line == null) return;
    final int next = math.max(0, line.quantity + delta);
    final Map<String, CartLine> updated = Map<String, CartLine>.of(state);
    if (next == 0) {
      updated.remove(productId);
    } else {
      updated[productId] = line.copyWith(quantity: next);
    }
    state = updated;
  }

  /// Sets or removes the note of a cart line.
  void setNote(String productId, String note) {
    final CartLine? line = state[productId];
    if (line == null) return;
    final String trimmed = note.trim();
    final Map<String, CartLine> updated = Map<String, CartLine>.of(state);
    updated[productId] = CartLine(
      productId: line.productId,
      name: line.name,
      unit: line.unit,
      quantity: line.quantity,
      note: trimmed.isEmpty ? null : trimmed,
    );
    state = updated;
  }

  void clear() {
    state = {};
  }
}
