class OrderLineItem {
  final int productId;
  final String title;
  final String thumbnail;
  final double price;
  final int quantity;

  const OrderLineItem({
    required this.productId,
    required this.title,
    required this.thumbnail,
    required this.price,
    required this.quantity,
  });

  double get totalPrice => price * quantity;
}

class OrderModel {
  final String id;
  final List<OrderLineItem> items;
  final String customerName;
  final String phone;
  final String address;
  final String paymentMethod;
  final double total;
  final DateTime createdAt;
  final String status;

  // Return and refund fields
  final String? returnReason;
  final String returnStatus;
  final String refundStatus;

  const OrderModel({
    required this.id,
    required this.items,
    required this.customerName,
    required this.phone,
    required this.address,
    required this.paymentMethod,
    required this.total,
    required this.createdAt,
    this.status = 'Order Placed',
    this.returnReason,
    this.returnStatus = 'Not Requested',
    this.refundStatus = 'Not Started',
  });

  int get itemCount =>
      items.fold(0, (sum, item) => sum + item.quantity);

  OrderModel copyWith({
    String? status,
    String? returnReason,
    bool clearReturnReason = false,
    String? returnStatus,
    String? refundStatus,
  }) {
    return OrderModel(
      id: id,
      items: items,
      customerName: customerName,
      phone: phone,
      address: address,
      paymentMethod: paymentMethod,
      total: total,
      createdAt: createdAt,
      status: status ?? this.status,
      returnReason: clearReturnReason
          ? null
          : returnReason ?? this.returnReason,
      returnStatus: returnStatus ?? this.returnStatus,
      refundStatus: refundStatus ?? this.refundStatus,
    );
  }
}