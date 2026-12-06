import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/clothing.dart';
import '../models/cart_item.dart';

class CartService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> _getCart() {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Utilisateur non connecté');
    }

    return _db.collection('carts').doc(user.uid).collection('items');
  }

  // Ajouter un vêtement au panier
  Future<void> addToCart(Clothing clothing) async {
    await _getCart().add({
      'clothingId': clothing.id,
      'clothing': {
        'title': clothing.title,
        'category': clothing.category,
        'size': clothing.size,
        'brand': clothing.brand,
        'price': clothing.price,
        'imageUrl': clothing.imageUrl,
      },
      'addedAt': FieldValue.serverTimestamp(),
    });
  }

  static double calculateTotal(Iterable<CartItem> items) {
    return items.fold<double>(0, (total, item) => total + item.clothing.price);
  }

  Stream<List<CartItem>> getCartItems() {
    return _getCart().snapshots().asyncMap((snapshot) async {
      final items = await Future.wait(
        snapshot.docs.map((doc) async {
          final data = doc.data();
          final savedClothing = data['clothing'];

          if (savedClothing is Map<String, dynamic>) {
            return CartItem(
              id: doc.id,
              clothing: Clothing.fromMap(
                data['clothingId'] as String,
                savedClothing,
              ),
            );
          }

          final clothingId = data['clothingId'] as String;
          final clothingDoc = await _db
              .collection('clothes')
              .doc(clothingId)
              .get();

          if (!clothingDoc.exists) return null;

          return CartItem(
            id: doc.id,
            clothing: Clothing.fromFirestore(clothingDoc),
          );
        }),
      );

      return items.whereType<CartItem>().toList();
    });
  }

  // Supprimer un article du panier
  Future<void> removeFromCart(String itemId) async {
    await _getCart().doc(itemId).delete();
  }
}
