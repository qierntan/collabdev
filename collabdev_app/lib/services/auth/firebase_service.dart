import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static String? _currentEmail;

  // Set current email
  void setCurrentEmail(String email) {
    _currentEmail = email;
  }

  // Public getter for _currentEmail
  static String? get currentEmail => _currentEmail;

  // Get user email
  Future<String?> getUserEmail() async {
    try {
      final userDoc =
          await _firestore.collection('Users').doc(_currentEmail).get();

      if (userDoc.exists) {
        return userDoc.id;
      }
      return null;
    } catch (e) {
      print('Error getting user email: $e');
      return null;
    }
  }

  // Get current user document
  Future<DocumentSnapshot?> getCurrentUser() async {
    if (_currentEmail == null) return null;

    try {
      final userDoc =
          await _firestore.collection('Users').doc(_currentEmail).get();
      return userDoc;
    } catch (e) {
      print('Error fetching current user document: $e');
      return null;
    }
  }
}
