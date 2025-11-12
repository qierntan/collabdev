import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:collabdev_app/services/auth/firebase_service.dart';

class HomePageProvider {
  Future<void> loadUnreadNotificationCount(
    Function(int) updateUnreadCount,
  ) async {
    try {
      final userEmail = FirebaseService.currentEmail;
      if (userEmail == null) {
        throw Exception("User email is null.");
      }

      // Fetch notifications from Firestore
      final querySnapshot =
          await FirebaseFirestore.instance.collection('Notifications').get();

      // Count user-specific unread notifications
      final userNotifications =
          querySnapshot.docs.where((doc) {
            // ignore: unnecessary_cast
            final data = doc.data() as Map<String, dynamic>;
            final receiverEmail = data['receiverEmail'] as String?;
            final isRead = data['isRead'];

            // Handle isRead as a bool
            if (isRead is bool) {
              return receiverEmail == userEmail && isRead == false;
            }
            return false;
          }).length;

      // Count global workshop unread notifications
      final workshopNotifications =
          querySnapshot.docs.where((doc) {
            // ignore: unnecessary_cast
            final data = doc.data() as Map<String, dynamic>;
            final isReadMap = data['isRead'];

            // Handle isRead as a Map<String, dynamic>
            if (isReadMap is Map<String, dynamic>) {
              return isReadMap[userEmail] == false;
            }
            return false;
          }).length;

      // Update the unread count
      updateUnreadCount(userNotifications + workshopNotifications);
    } catch (e) {
      print('Error loading unread notification count: $e');
      updateUnreadCount(0); // Set to 0 in case of an error
    }
  }

  void listenToUnreadNotificationCount(Function(int) updateUnreadCount) {
    final userEmail = FirebaseService.currentEmail;
    if (userEmail == null) return;

    FirebaseFirestore.instance.collection('Notifications').snapshots().listen((
      querySnapshot,
    ) {
      try {
        final userNotifications =
            querySnapshot.docs.where((doc) {
              // ignore: unnecessary_cast
              final data = doc.data() as Map<String, dynamic>;
              final receiverEmail = data['receiverEmail'] as String?;
              final isRead = data['isRead'];

              // Handle isRead as a bool
              if (isRead is bool) {
                return receiverEmail == userEmail && isRead == false;
              }
              return false;
            }).length;

        final workshopNotifications =
            querySnapshot.docs.where((doc) {
              // ignore: unnecessary_cast
              final data = doc.data() as Map<String, dynamic>;
              final isReadMap = data['isRead'];

              // Handle isRead as a Map<String, dynamic>
              if (isReadMap is Map<String, dynamic>) {
                return isReadMap[userEmail] == false;
              }
              return false;
            }).length;

        updateUnreadCount(userNotifications + workshopNotifications);
      } catch (e) {
        print('Error listening to unread notification count: $e');
      }
    });
  }
}
