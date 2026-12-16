import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/api/api_client.dart';
import '../../data/models/order.dart';

/// Placed orders from the backend API (newest first).
final ordersProvider = AsyncNotifierProvider<OrdersNotifier, List<Order>>(
  OrdersNotifier.new,
);

class OrdersNotifier extends AsyncNotifier<List<Order>> {
  @override
  Future<List<Order>> build() async {
    final dynamic data = await ApiClient.instance.get('/api/orders');
    final List<dynamic> raw = (data['orders'] as List?) ?? const [];
    return raw.map((e) => Order.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// Places an order on the server and adds it to the top of the list.
  Future<Order> placeOrder({
    required DateTime deliveryDate,
    required String timeSlot,
    required String local,
    required List<OrderItem> items,
    String? comment,
  }) async {
    final dynamic data = await ApiClient.instance.post(
      '/api/orders',
      body: {
        'deliveryDate': _formatDate(deliveryDate),
        'timeSlot': timeSlot,
        'local': local,
        'comment': comment,
        'items': [
          for (final OrderItem item in items)
            {
              'productId': item.productId,
              'quantity': item.quantity,
              if (item.note != null) 'note': item.note,
            },
        ],
      },
    );
    final Order order = Order.fromJson(data['order'] as Map<String, dynamic>);
    state = AsyncData([order, ...(state.value ?? const <Order>[])]);
    return order;
  }

  String _formatDate(DateTime date) {
    final String month = date.month.toString().padLeft(2, '0');
    final String day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}
