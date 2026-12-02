import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/order_model.dart';

class OrderProvider extends ChangeNotifier {
  final List<OrderModel> _orders = [];

  static const String _storageKey = 'shopeasy_orders';

  bool _isLoaded = false;

  List<OrderModel> get orders => List.unmodifiable(_orders);

  bool get isLoaded => _isLoaded;

  static const List<String> cancellableStatuses = [
    'Order Placed',
    'Confirmed',
    'Packed',
  ];

  static const List<String> returnStatuses = [
    'Not Requested',
    'Return Requested',
    'Return Approved',
    'Return Rejected',
    'Return Picked Up',
    'Return Completed',
  ];

  static const List<String> refundStatuses = [
    'Not Started',
    'Refund Processing',
    'Refund Completed',
    'Refund Failed',
  ];

  Future<void> loadOrders() async {
    if (_isLoaded) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      final savedData = prefs.getString(_storageKey);

      if (savedData != null) {
        final List<dynamic> decodedData = jsonDecode(savedData);
        _orders.clear();

        for (final entry in decodedData) {
          final data = Map<String, dynamic>.from(entry as Map);
          final savedItems = data['items'] as List<dynamic>;

          final items = savedItems.map((entry) {
            final item = Map<String, dynamic>.from(entry as Map);

            return OrderLineItem(
              productId: (item['productId'] as num).toInt(),
              title: item['title'] as String,
              thumbnail: item['thumbnail'] as String,
              price: (item['price'] as num).toDouble(),
              quantity: (item['quantity'] as num).toInt(),
            );
          }).toList();

          _orders.add(
            OrderModel(
              id: data['id'] as String,
              items: items,
              customerName: data['customerName'] as String,
              phone: data['phone'] as String,
              address: data['address'] as String,
              paymentMethod: data['paymentMethod'] as String,
              total: (data['total'] as num).toDouble(),
              createdAt: DateTime.parse(data['createdAt'] as String),
              status: (data['status'] as String?) ?? 'Order Placed',
              returnReason: data['returnReason'] as String?,
              returnStatus:
              (data['returnStatus'] as String?) ?? 'Not Requested',
              refundStatus:
              (data['refundStatus'] as String?) ?? 'Not Started',
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('Error loading orders: $e');
    } finally {
      _isLoaded = true;
      notifyListeners();
    }
  }

  Future<bool> _saveOrders() async {
    if (!_isLoaded) return false;

    try {
      final prefs = await SharedPreferences.getInstance();

      final savedOrders = _orders.map((order) {
        return {
          'id': order.id,
          'customerName': order.customerName,
          'phone': order.phone,
          'address': order.address,
          'paymentMethod': order.paymentMethod,
          'total': order.total,
          'createdAt': order.createdAt.toIso8601String(),
          'status': order.status,
          'returnReason': order.returnReason,
          'returnStatus': order.returnStatus,
          'refundStatus': order.refundStatus,
          'items': order.items.map((item) {
            return {
              'productId': item.productId,
              'title': item.title,
              'thumbnail': item.thumbnail,
              'price': item.price,
              'quantity': item.quantity,
            };
          }).toList(),
        };
      }).toList();

      return await prefs.setString(
        _storageKey,
        jsonEncode(savedOrders),
      );
    } catch (e) {
      debugPrint('Error saving orders: $e');
      return false;
    }
  }

  Future<void> placeOrder(OrderModel order) async {
    if (!_isLoaded) {
      await loadOrders();
    }

    _orders.insert(0, order);
    notifyListeners();

    final saved = await _saveOrders();

    if (!saved) {
      debugPrint('Could not save new order.');
    }
  }

  Future<void> updateOrderStatus(
      String orderId,
      String newStatus,
      ) async {
    if (!_isLoaded) await loadOrders();

    final index = _orders.indexWhere((order) => order.id == orderId);

    if (index == -1) {
      debugPrint('Order not found: $orderId');
      return;
    }

    final previousOrder = _orders[index];

    _orders[index] = previousOrder.copyWith(status: newStatus);

    final saved = await _saveOrders();

    if (!saved) {
      _orders[index] = previousOrder;
      debugPrint('Could not save order status.');
    }

    notifyListeners();
  }

  Future<bool> cancelOrder(String orderId) async {
    if (!_isLoaded) await loadOrders();

    final index = _orders.indexWhere((order) => order.id == orderId);

    if (index == -1) return false;

    final previousOrder = _orders[index];

    if (!cancellableStatuses.contains(previousOrder.status)) {
      return false;
    }

    _orders[index] = previousOrder.copyWith(status: 'Cancelled');
    notifyListeners();

    final saved = await _saveOrders();

    if (!saved) {
      _orders[index] = previousOrder;
      notifyListeners();
      return false;
    }

    return true;
  }

  // Customer requests a return for a delivered order.
  Future<bool> requestReturn(
      String orderId,
      String reason,
      ) async {
    if (!_isLoaded) await loadOrders();

    final index = _orders.indexWhere((order) => order.id == orderId);

    if (index == -1 || reason.trim().isEmpty) return false;

    final previousOrder = _orders[index];

    if (previousOrder.status != 'Delivered' ||
        previousOrder.returnStatus != 'Not Requested') {
      return false;
    }

    _orders[index] = previousOrder.copyWith(
      returnReason: reason.trim(),
      returnStatus: 'Return Requested',
      refundStatus: 'Not Started',
    );

    notifyListeners();

    final saved = await _saveOrders();

    if (!saved) {
      _orders[index] = previousOrder;
      notifyListeners();
      return false;
    }

    return true;
  }

  // Update return status.
  Future<bool> updateReturnStatus(
      String orderId,
      String newStatus,
      ) async {
    if (!_isLoaded) await loadOrders();

    if (!returnStatuses.contains(newStatus) ||
        newStatus == 'Not Requested') {
      return false;
    }

    final index = _orders.indexWhere((order) => order.id == orderId);

    if (index == -1) return false;

    final previousOrder = _orders[index];

    if (previousOrder.returnStatus == 'Not Requested' ||
        previousOrder.returnStatus == 'Return Rejected' ||
        previousOrder.returnStatus == 'Return Completed') {
      return false;
    }

    if (newStatus == 'Return Completed' &&
        previousOrder.returnStatus != 'Return Picked Up') {
      return false;
    }

    _orders[index] = previousOrder.copyWith(
      returnStatus: newStatus,
      refundStatus: newStatus == 'Return Rejected'
          ? 'Not Started'
          : previousOrder.refundStatus,
    );

    notifyListeners();

    final saved = await _saveOrders();

    if (!saved) {
      _orders[index] = previousOrder;
      notifyListeners();
      return false;
    }

    return true;
  }

  // Update refund status after a return has been approved.
  Future<bool> updateRefundStatus(
      String orderId,
      String newStatus,
      ) async {
    if (!_isLoaded) await loadOrders();

    if (!refundStatuses.contains(newStatus)) return false;

    final index = _orders.indexWhere((order) => order.id == orderId);

    if (index == -1) return false;

    final previousOrder = _orders[index];

    if (previousOrder.returnStatus != 'Return Approved' &&
        previousOrder.returnStatus != 'Return Picked Up' &&
        previousOrder.returnStatus != 'Return Completed') {
      return false;
    }

    if (newStatus == 'Refund Completed' &&
        previousOrder.returnStatus != 'Return Completed') {
      return false;
    }

    _orders[index] = previousOrder.copyWith(
      refundStatus: newStatus,
    );

    notifyListeners();

    final saved = await _saveOrders();

    if (!saved) {
      _orders[index] = previousOrder;
      notifyListeners();
      return false;
    }

    return true;
  }

  OrderModel? findOrder(String orderId) {
    for (final order in _orders) {
      if (order.id == orderId) return order;
    }

    return null;
  }
}