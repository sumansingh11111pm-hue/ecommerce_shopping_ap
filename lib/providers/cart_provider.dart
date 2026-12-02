
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/product_model.dart';

class CartItem {
  final Product product;
  int quantity;

  CartItem({
    required this.product,
    this.quantity = 1,
  });

  double get totalPrice => product.price * quantity;
}

class CartProvider extends ChangeNotifier {
  final Map<int, CartItem> _items = {};

  static const String _storageKey = 'shopeasy_cart_items';

  bool _isLoaded = false;

  Map<int, CartItem> get items => Map.unmodifiable(_items);

  List<CartItem> get cartItems => _items.values.toList();

  int get itemCount =>
      _items.values.fold(0, (sum, item) => sum + item.quantity);

  // Total quantity of all cart items.
  int get totalQuantity => itemCount;

  // Total price of all cart items.
  double get totalPrice =>
      _items.values.fold(0.0, (sum, item) => sum + item.totalPrice);

  // Alias for totalPrice, for screens using totalAmount.
  double get totalAmount => totalPrice;

  bool get isLoaded => _isLoaded;

  // Load saved cart when the app starts.
  Future<void> loadCart() async {
    if (_isLoaded) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      final savedData = prefs.getString(_storageKey);

      _items.clear();

      if (savedData != null && savedData.isNotEmpty) {
        final decodedData = jsonDecode(savedData);

        if (decodedData is List) {
          for (final entry in decodedData) {
            if (entry is! Map) continue;

            try {
              final itemData = Map<String, dynamic>.from(entry);

              final rawProduct = itemData['product'];
              if (rawProduct is! Map) continue;

              final productData =
              Map<String, dynamic>.from(rawProduct);

              final product = Product.fromJson(productData);

              final rawQuantity = itemData['quantity'];
              final quantity = rawQuantity is num
                  ? rawQuantity.toInt()
                  : 1;

              if (quantity > 0) {
                _items[product.id] = CartItem(
                  product: product,
                  quantity: quantity,
                );
              }
            } catch (e) {
              debugPrint('Skipping invalid cart item: $e');
            }
          }
        }
      }
    } catch (e) {
      debugPrint('Error loading cart: $e');
    } finally {
      _isLoaded = true;
      notifyListeners();
    }
  }

  // Save current cart to local storage.
  Future<void> _saveCart() async {
    if (!_isLoaded) return;

    try {
      final prefs = await SharedPreferences.getInstance();

      final savedItems = _items.values.map((item) {
        return {
          'product': {
            'id': item.product.id,
            'title': item.product.title,
            'description': item.product.description,
            'price': item.product.price,
            'thumbnail': item.product.thumbnail,
            'category': item.product.category,
            'rating': item.product.rating,
            'stock': item.product.stock,
          },
          'quantity': item.quantity,
        };
      }).toList();

      await prefs.setString(
        _storageKey,
        jsonEncode(savedItems),
      );
    } catch (e) {
      debugPrint('Error saving cart: $e');
    }
  }

  // Add a product to the cart.
  void addToCart(Product product) {
    final existingItem = _items[product.id];

    if (existingItem != null) {
      existingItem.quantity++;
    } else {
      _items[product.id] = CartItem(product: product);
    }

    notifyListeners();
    _saveCart();
  }

  // Increase item quantity.
  void increaseQuantity(int productId) {
    final item = _items[productId];

    if (item == null) return;

    item.quantity++;

    notifyListeners();
    _saveCart();
  }

  // Decrease quantity; remove the item when it reaches zero.
  void decreaseQuantity(int productId) {
    final item = _items[productId];

    if (item == null) return;

    if (item.quantity > 1) {
      item.quantity--;
    } else {
      _items.remove(productId);
    }

    notifyListeners();
    _saveCart();
  }

  // Remove a product from the cart.
  void removeFromCart(int productId) {
    if (_items.remove(productId) != null) {
      notifyListeners();
      _saveCart();
    }
  }

  // Clear the complete cart.
  void clearCart() {
    if (_items.isEmpty) return;

    _items.clear();

    notifyListeners();
    _saveCart();
  }
}
