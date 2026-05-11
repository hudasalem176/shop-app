import 'package:cloud_firestore/cloud_firestore.dart';

class ProductModel {
  final String id;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final String category;
  final bool isFeatured;
  final int stock;

  ProductModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.category,
    this.isFeatured = false,
    this.stock = 0,
  });

  factory ProductModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?;
    if (data == null) {
      return ProductModel(
        id: doc.id,
        name: 'Unknown',
        description: '',
        price: 0.0,
        imageUrl: 'https://picsum.photos/seed/${doc.id}/600/600',
        category: 'General',
        stock: 0,
      );
    }
    
    String id = doc.id;
    
    // Generate a random image URL if none is provided in Firestore
    String imageUrl = data['imageUrl'] ?? '';
    if (imageUrl.isEmpty) {
      imageUrl = 'https://picsum.photos/seed/$id/600/600';
    }

    // Safe price parsing
    double price = 0.0;
    if (data['price'] != null) {
      if (data['price'] is num) {
        price = (data['price'] as num).toDouble();
      } else {
        price = double.tryParse(data['price'].toString()) ?? 0.0;
      }
    }

    return ProductModel(
      id: id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      price: price,
      imageUrl: imageUrl,
      category: data['category'] ?? 'General',
      isFeatured: data['isFeatured'] ?? false,
      stock: data['stock'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'price': price,
      'imageUrl': imageUrl,
      'category': category,
      'isFeatured': isFeatured,
      'stock': stock,
    };
  }
}
