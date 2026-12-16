class CartItem {
  const CartItem({required this.productId, required this.quantity, this.note});

  final String productId;
  final int quantity;
  final String? note;
}

class OrderItem {
  const OrderItem({
    required this.productId,
    required this.name,
    required this.quantity,
    required this.unit,
    this.note,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      productId: json['productId'].toString(),
      name: json['name'] as String,
      quantity: json['quantity'] as int,
      unit: json['unit'] as String,
      note: json['note'] as String?,
    );
  }

  final String productId;
  final String name;
  final int quantity;
  final String unit;
  final String? note;
}

class Order {
  const Order({
    required this.id,
    required this.date,
    required this.deliveryDate,
    required this.timeSlot,
    required this.local,
    required this.items,
    this.comment,
    this.status = 'registrado',
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawItems = (json['items'] as List?) ?? const [];
    return Order(
      id: json['id'] as String,
      date: DateTime.parse(json['date'] as String),
      deliveryDate: DateTime.parse(json['deliveryDate'] as String),
      timeSlot: json['timeSlot'] as String,
      local: json['local'] as String,
      items: rawItems
          .map((e) => OrderItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      comment: json['comment'] as String?,
      status: (json['status'] as String?) ?? 'registrado',
    );
  }

  final String id;
  final DateTime date;
  final DateTime deliveryDate;
  final String timeSlot;
  final String local;
  final List<OrderItem> items;
  final String? comment;
  final String status;
}
