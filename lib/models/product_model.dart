/// Represents a product retrieved from the DummyJSON API.
class ProductModel {
  final int id;
  final String title;
  final String description;
  final String category;
  final double price;
  final double rating;
  final String thumbnail;
  final List<String> images;

  /// Creates a product with the provided information.
  const ProductModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    required this.rating,
    required this.thumbnail,
    this.images = const [],
  });

  /// Creates a product from a JSON map.
  ///
  /// Default values are used when optional fields are missing or null.
  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title'] as String? ?? 'Sin título',
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? 'general',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      thumbnail: json['thumbnail'] as String? ?? '',
      images:
          (json['images'] as List?)
              ?.whereType<String>()
              .where((image) => image.trim().isNotEmpty)
              .toList(growable: false) ??
          const [],
    );
  }
}
