import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/clothing.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<Clothing>> getClothes() {
    return _db
        .collection('clothes')
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Clothing.fromFirestore(doc)).toList(),
        );
  }
}
