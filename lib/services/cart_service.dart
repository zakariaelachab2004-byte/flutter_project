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
      'addedAt': FieldValue.serverTimestamp(),
    });
  }

  // Récupérer les vêtements du panier
  Stream<List<CartItem>> getCartItems() {
    return _getCart().snapshots().asyncMap((snapshot) async {
      final items = <CartItem>[];

      for (final doc in snapshot.docs) {
        final clothingId = doc.data()['clothingId'] as String;

        final clothingDoc = await _db
            .collection('clothes')
            .doc(clothingId)
            .get();

        if (clothingDoc.exists) {
          items.add(
            CartItem(id: doc.id, clothing: Clothing.fromFirestore(clothingDoc)),
          );
        }
      }

      return items;
    });
  }

  // Supprimer un article du panier
  Future<void> removeFromCart(String itemId) async {
    await _getCart().doc(itemId).delete();
  }
}
