
class Product {
  final int id;
  final String name;
  final String category;
  final String description;
  final double price;
  final String image;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.price,
    required this.image,
  });

  // Convert Product to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'description': description,
      'price': price,
      'image': image,
    };
  }

  // Convert API JSON to Product
factory Product.fromJson(Map<String, dynamic> json) {
  return Product(
  id: json['id'] as int,
  name: (json['name'] ?? json['title']) as String,
  category: json['category'] as String,
  description: json['description'] as String,
  price: (json['price'] as num).toDouble(),
  image: (json['image'] ?? json['thumbnail']) as String,
  );
}}