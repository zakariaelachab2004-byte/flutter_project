import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/clothing.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Récupérer les vêtements
  Stream<List<Clothing>> getClothes() {
    return _db
        .collection('clothes')
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Clothing.fromFirestore(doc)).toList(),
        );
  }

  // Ajouter un nouveau vêtement
  Future<void> addClothing({
    required String title,
    required String category,
    required String size,
    required String brand,
    required int price,
    required String imageUrl,
  }) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('Utilisateur non connecté');
    }

    await _db.collection('clothes').add({
      'title': title,
      'category': category,
      'size': size,
      'brand': brand,
      'price': price,
      'imageUrl': imageUrl,
      'createdBy': user.uid,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
