
import 'package:flutter/foundation.dart';

import '../models/product_model.dart';
import '../services/api_service.dart';

enum ProductSort {
  recommended,
  priceLowToHigh,
  priceHighToLow,
  rating,
}

class ProductProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Product> _products = [];
  List<String> _categories = [];

  bool _isLoading = false;
  String? _errorMessage;

  String _searchQuery = '';
  String _selectedCategory = 'All';
  ProductSort _sortOption = ProductSort.recommended;

  List<Product> get products => List.unmodifiable(_products);

  List<String> get categories => ['All', ..._categories];

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  String? get error => _errorMessage;

  String get searchQuery => _searchQuery;

  String get query => _searchQuery;

  String get selectedCategory => _selectedCategory;

  ProductSort get sortOption => _sortOption;

  List<Product> get filteredProducts {
    final searchText = _searchQuery.trim().toLowerCase();

    List<Product> result = _products.where((product) {
      final matchesSearch = searchText.isEmpty ||
          product.title.toLowerCase().contains(searchText) ||
          product.description.toLowerCase().contains(searchText) ||
          product.category.toLowerCase().contains(searchText) ||
          product.brand.toLowerCase().contains(searchText);

      final matchesCategory = _selectedCategory == 'All' ||
          product.category.trim().toLowerCase() ==
              _selectedCategory.trim().toLowerCase();

      return matchesSearch && matchesCategory;
    }).toList();

    switch (_sortOption) {
      case ProductSort.priceLowToHigh:
        result.sort(
              (a, b) =>
              a.discountedPrice.compareTo(b.discountedPrice),
        );
        break;

      case ProductSort.priceHighToLow:
        result.sort(
              (a, b) =>
              b.discountedPrice.compareTo(a.discountedPrice),
        );
        break;

      case ProductSort.rating:
        result.sort((a, b) => b.rating.compareTo(a.rating));
        break;

      case ProductSort.recommended:
      // API ka original order maintain rahega.
        break;
    }

    return result;
  }

  Future<void> loadProducts() async {
    await loadData();
  }

  Future<void> loadData() async {
    if (_isLoading) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    bool productsLoaded = false;

    try {
      // Products ko categories se independent load karein.
      try {
        final fetchedProducts = await _apiService.fetchProducts();

        _products = fetchedProducts;
        productsLoaded = true;

        debugPrint(
          'ProductProvider: ${_products.length} products loaded',
        );
      } catch (e) {
        debugPrint('ProductProvider products error: $e');
      }

      // Categories fail hone par products clear nahi honge.
      try {
        final fetchedCategories =
        await _apiService.fetchCategories();

        _categories = fetchedCategories
            .where(
              (category) =>
          category.trim().isNotEmpty &&
              category.trim().toLowerCase() != 'all',
        )
            .toSet()
            .toList();

        debugPrint(
          'ProductProvider: ${_categories.length} categories loaded',
        );

        if (_selectedCategory != 'All' &&
            !_categories.any(
                  (category) =>
              category.toLowerCase() ==
                  _selectedCategory.toLowerCase(),
            )) {
          _selectedCategory = 'All';
        }
      } catch (e) {
        debugPrint('ProductProvider categories error: $e');
      }

      // Sirf products API fail hone par main error set karein.
      if (!productsLoaded && _products.isEmpty) {
        _errorMessage =
        'Products load nahi ho paye. Internet check karke Retry karein.';
      } else {
        _errorMessage = null;
      }

      debugPrint(
        'ProductProvider final count: ${_products.length}',
      );
    } catch (e, stackTrace) {
      debugPrint('ProductProvider unexpected error: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (_products.isEmpty) {
        _errorMessage = 'Kuch galat ho gaya. Dobara try karein.';
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> retry() async {
    await loadData();
  }

  Future<void> refreshProducts() async {
    await loadData();
  }

  void searchProducts(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void search(String query) {
    searchProducts(query);
  }

  void clearSearch() {
    _searchQuery = '';
    notifyListeners();
  }

  void selectCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void changeSort(ProductSort option) {
    _sortOption = option;
    notifyListeners();
  }

  void resetFilters() {
    _searchQuery = '';
    _selectedCategory = 'All';
    _sortOption = ProductSort.recommended;
    notifyListeners();
  }

  @override
  void dispose() {
    _apiService.dispose();
    super.dispose();
  }
}
