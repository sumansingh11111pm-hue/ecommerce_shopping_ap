import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../core/app_constants.dart';
import '../models/product_model.dart';

class ApiService {
  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  Uri _buildUri(String endpoint) {
    final baseUrl = AppConstants.baseUrl.endsWith('/')
        ? AppConstants.baseUrl.substring(0, AppConstants.baseUrl.length - 1)
        : AppConstants.baseUrl;

    final path = endpoint.startsWith('/') ? endpoint : '/$endpoint';

    return Uri.parse('$baseUrl$path');
  }

  Future<http.Response> _get(Uri uri) async {
    try {
      return await _client
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: AppConstants.requestTimeoutSeconds));
    } on TimeoutException {
      debugPrint('API timeout: $uri');
      rethrow;
    } catch (e) {
      debugPrint('API network error for $uri: $e');
      rethrow;
    }
  }

  Future<List<Product>> fetchProducts() async {
    final uri = _buildUri(AppConstants.productsEndpoint).replace(
      queryParameters: {'limit': AppConstants.productsPerPage.toString()},
    );

    debugPrint('Products API URL: $uri');

    try {
      final response = await _get(uri);

      debugPrint('Products API status: ${response.statusCode}');

      if (response.statusCode != 200) {
        throw Exception('Products API failed: ${response.statusCode}');
      }

      final dynamic decoded = jsonDecode(response.body);

      if (decoded is! Map || decoded['products'] is! List) {
        throw const FormatException(
          'Products API response mein products list nahi mili.',
        );
      }

      final List<dynamic> items = decoded['products'] as List<dynamic>;

      final List<Product> products = [];

      for (final item in items) {
        if (item is Map) {
          try {
            final product = Product.fromJson(Map<String, dynamic>.from(item));

            products.add(product);
          } catch (e) {
            debugPrint('Invalid product skipped: $e');
          }
        }
      }

      debugPrint('Products parsed successfully: ${products.length}');

      return products;
    } catch (e, stackTrace) {
      debugPrint('fetchProducts error: $e');
      debugPrintStack(stackTrace: stackTrace);
      rethrow;
    }
  }

  Future<List<String>> fetchCategories() async {
    final uri = _buildUri(AppConstants.categoriesEndpoint);

    debugPrint('Categories API URL: $uri');

    try {
      final response = await _get(uri);

      debugPrint('Categories API status: ${response.statusCode}');

      if (response.statusCode != 200) {
        throw Exception('Categories API failed: ${response.statusCode}');
      }

      final dynamic decoded = jsonDecode(response.body);

      // API list ya {"categories": [...]} return kar sakti hai.
      dynamic items = decoded;

      if (decoded is Map && decoded['categories'] is List) {
        items = decoded['categories'];
      }

      if (items is! List) {
        throw const FormatException(
          'Categories API response format galat hai.',
        );
      }

      final List<String> categories = [];

      for (final item in items) {
        String category = '';

        if (item is String) {
          category = item.trim();
        } else if (item is Map) {
          category = (item['slug'] ?? item['name'] ?? '').toString().trim();
        }

        if (category.isNotEmpty &&
            !categories.any(
              (existing) => existing.toLowerCase() == category.toLowerCase(),
            )) {
          categories.add(category);
        }
      }

      debugPrint('Categories parsed successfully: ${categories.length}');

      return categories;
    } catch (e, stackTrace) {
      debugPrint('fetchCategories error: $e');
      debugPrintStack(stackTrace: stackTrace);
      rethrow;
    }
  }

  void dispose() {
    _client.close();
  }
}
