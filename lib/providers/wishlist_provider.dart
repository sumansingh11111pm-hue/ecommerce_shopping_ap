import 'package:flutter/foundation.dart';

import '../models/product_model.dart'; // apna Product model ka path
import '../services/wishlist_service.dart';

class WishlistProvider extends ChangeNotifier {
  final WishlistService _service = WishlistService();

  final List<Product> _items = [];
  bool _isLoading = false;

  WishlistProvider() {
    loadWishlist();
  }

  List<Product> get items => List.unmodifiable(_items);
  bool get isLoading => _isLoading;
  int get count => _items.length;

  bool isFavorite(int productId) => _items.any((p) => p.id == productId);

  Future<void> loadWishlist() async {
    _isLoading = true;
    notifyListeners();

    final saved = await _service.loadWishlist();
    _items
      ..clear()
      ..addAll(saved);

    _isLoading = false;
    notifyListeners();
  }

  /// Product detail / product card ke heart icon ke liye
  Future<void> toggleFavorite(Product product) async {
    if (isFavorite(product.id)) {
      await removeFavorite(product.id);
    } else {
      await addFavorite(product);
    }
  }

  Future<void> addFavorite(Product product) async {
    if (isFavorite(product.id)) return;
    _items.insert(0, product); // naya item sabse upar
    notifyListeners();
    await _service.saveWishlist(_items);
  }

  Future<void> removeFavorite(int productId) async {
    _items.removeWhere((p) => p.id == productId);
    notifyListeners();
    await _service.saveWishlist(_items);
  }

  /// Undo ke liye: item ko uski purani position par wapas daalta hai
  Future<void> restoreFavorite(Product product, int index) async {
    if (isFavorite(product.id)) return;
    _items.insert(index.clamp(0, _items.length), product);
    notifyListeners();
    await _service.saveWishlist(_items);
  }

  Future<void> clearAll() async {
    _items.clear();
    notifyListeners();
    await _service.clearWishlist();
  }
}