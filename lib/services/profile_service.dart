import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_profile.dart';

class ProfileService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  User get _user {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Utilisateur non connecté');
    }

    return user;
  }

  // Récupérer le profil
  Future<UserProfile> getProfile() async {
    final doc = await _db.collection('users').doc(_user.uid).get();

    if (!doc.exists) {
      throw Exception('Profil introuvable');
    }

    return UserProfile.fromMap(doc.data()!);
  }

  // Modifier les informations personnelles
  Future<void> updateProfile({
    required String birthday,
    required String address,
    required String postalCode,
    required String city,
  }) async {
    await _db.collection('users').doc(_user.uid).update({
      'birthday': birthday,
      'address': address,
      'postalCode': postalCode,
      'city': city,
    });
  }

  // Modifier le mot de passe
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _user;

    final credential = EmailAuthProvider.credential(
      email: user.email!,
      password: currentPassword,
    );

    await user.reauthenticateWithCredential(credential);
    await user.updatePassword(newPassword);
  }
}
