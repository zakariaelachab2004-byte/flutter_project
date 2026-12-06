import 'package:cloud_firestore/cloud_firestore.dart';

class Clothing {
  final String id;
  final String title;
  final String category;
  final String size;
  final String brand;
  final double price;
  final String imageUrl;

  const Clothing({
    required this.id,
    required this.title,
    required this.category,
    required this.size,
    required this.brand,
    required this.price,
    required this.imageUrl,
  });

  factory Clothing.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    return Clothing.fromMap(doc.id, doc.data()!);
  }

  factory Clothing.fromMap(String id, Map<String, dynamic> data) {
    return Clothing(
      id: id,
      title: data['title'] as String,
      category: data['category'] as String,
      size: data['size'] as String,
      brand: data['brand'] as String,
      price: (data['price'] as num).toDouble(),
      imageUrl: data['imageUrl'] as String,
    );
  }
}
