class Product {
  final int id;
  final String title;
  final String description;
  final double price;
  final String thumbnail;
  final String category;
  final double rating;
  final int stock;
  final String brand;
  final double discountPercentage;

  Product({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.thumbnail,
    required this.category,
    required this.rating,
    required this.stock,
    this.brand = '',
    this.discountPercentage = 0,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      thumbnail: json['thumbnail']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      rating: (json['rating'] is num)
          ? (json['rating'] as num).toDouble()
          : ((json['rating'] is Map && json['rating']['rate'] is num)
                ? (json['rating']['rate'] as num).toDouble()
                : 0.0),
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      brand: json['brand']?.toString() ?? '',
      discountPercentage:
          (json['discountPercentage'] as num?)?.toDouble() ?? 0.0,
    );
  }

  // Discount ke baad product ki price
  double get discountedPrice {
    final discount = discountPercentage.clamp(0.0, 100.0);
    return price * (1 - discount / 100);
  }

  // Discount percentage
  double get discount => discountPercentage;

  // Category ko readable format mein dikhana
  String get displayCategory {
    if (category.isEmpty) return 'Other';

    return category
        .split(RegExp(r'[-_\s]+'))
        .where((word) => word.isNotEmpty)
        .map(
          (word) =>
              '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}',
        )
        .join(' ');
  }

  // API JSON mein product save karne ke liye
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'price': price,
      'thumbnail': thumbnail,
      'category': category,
      'rating': rating,
      'stock': stock,
      'brand': brand,
      'discountPercentage': discountPercentage,
    };
  }
}
