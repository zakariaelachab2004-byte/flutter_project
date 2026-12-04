import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/clothing.dart';

class CartService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> addToCart(Clothing clothing) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Utilisateur non connecté');
    }

    await _db.collection('carts').doc(user.uid).collection('items').add({
      'clothingId': clothing.id,
      'addedAt': FieldValue.serverTimestamp(),
    });
  }
}
