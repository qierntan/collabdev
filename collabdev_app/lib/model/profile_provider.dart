import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:collabdev_app/services/ai/cloudinary_service.dart';
import 'package:flutter_translate/flutter_translate.dart';
import '../services/auth/firebase_service.dart';

class ProfileProvider {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<DocumentSnapshot> fetchUserData() async {
    final userEmail = await FirebaseService().getUserEmail();
    print('Logged-in User Email: $userEmail');
    if (userEmail == null) {
      throw Exception("User email is null.");
    }

    final doc = await _firestore.collection('Users').doc(userEmail).get();
    print('Fetched User Data for $userEmail: ${doc.data()}');
    return doc;
  }

  Future<String?> fetchProfileImage() async {
    final userEmail = await FirebaseService().getUserEmail();
    if (userEmail == null) {
      throw Exception("User email is null.");
    }

    return await CloudinaryService().fetchProfileImage(userEmail);
  }

  Future<void> uploadProfileImage(File imageFile) async {
    final userEmail = await FirebaseService().getUserEmail();
    if (userEmail == null) {
      throw Exception("User email is null.");
    }

    await CloudinaryService().uploadProfileImage(userEmail, imageFile);
  }

  Future<String> translateseaName(String seaName) async {
    try {
      // Define translation keys for seas
      final translationKeys = {
        'happy': 'sea.happy',
        'sad': 'sea.sad',
        'anxious': 'sea.anxious',
      };

      // Get the translation key for the sea
      final key = translationKeys[seaName.toLowerCase()] ?? 'sea.happy';

      // Translate using the key
      return translate(key);
    } catch (e) {
      throw Exception("Error translating sea name: $e");
    }
  }
}
