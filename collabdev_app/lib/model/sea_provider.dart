import 'dart:math';
import 'package:collabdev_app/entity/bottle.dart';
import 'package:collabdev_app/entity/song.dart';
import 'package:collabdev_app/model/playlist_provider.dart';
import 'package:collabdev_app/services/ai/gemini_service.dart';
import 'package:collabdev_app/services/auth/firebase_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:collabdev_app/entity/message.dart';
import 'package:collabdev_app/entity/notification.dart';

class SeaProvider {
  MessageApiService messageApiService = MessageApiService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final List<String> _recommendedSongIds = []; // Track recommended songs

  Future<void> loadUserData(BuildContext context) async {
    var currentUserEmail = FirebaseService.currentEmail;
    if (currentUserEmail != null) {
      final userDoc = await FirebaseService().getCurrentUser();

      // Update the BottleProvider with the user's selected bottle
      final bottleProvider = Provider.of<Bottle>(context, listen: false);
      bottleProvider.setSelectedBottle(
        (userDoc?.data() as Map<String, dynamic>?)?['selectedBottleId'] ?? '',
        (userDoc?.data() as Map<String, dynamic>?)?['selectedBottleIconId']
                    ?.isEmpty ??
                true
            ? 'assets/images/defaultBottleIcon.png' // Use default icon if empty
            : (userDoc?.data()
                as Map<String, dynamic>?)?['selectedBottleIconId'],
      );
    }
  }

  // check whether input contains links
  Future<bool> containsUrl(String text) async {
    try {
      final response = await messageApiService.sendMessage(
        'Does this text contain any https:// or URLs or links? Reply with only "yes" or "no": $text',
      );
      return response.toLowerCase().trim() == 'yes';
    } catch (e) {
      return false;
    }
  }

  // Method to update user coins
  Future<void> updateUserCoins(int currentCoins) async {
    final userEmail = FirebaseService.currentEmail;
    if (userEmail == null) {
      print('Error: No current user email found.');
      return;
    }

    try {
      // Increment the coins by 10
      final updatedCoins = currentCoins + 10;

      // Update the user's coins in Firestore
      await _firestore.collection('Users').doc(userEmail).update({
        'coins': updatedCoins,
      });

      print('User coins updated successfully: $updatedCoins');
    } catch (e) {
      print('Error updating user coins: $e');
    }
  }

  // Store message in Firestore using the Message entity
  Future<void> storeMessage({
    required String message,
    required String seaName,
    required String userEmail,
    required String senderName,
  }) async {
    try {
      // Create a unique message ID
      final messageId = '${seaName}_${DateTime.now().millisecondsSinceEpoch}';

      // Create a Message object
      final newMessage = Message(
        messageId: messageId,
        message: message,
        seaName: seaName,
        senderEmail: userEmail,
        senderName: senderName,
        createTime: DateTime.now(),
      );

      // Store the message in Firestore
      await _firestore
          .collection('Messages')
          .doc(messageId)
          .set(newMessage.toMap());

      print('Message stored successfully: $messageId');
    } catch (e) {
      print('Error storing message: $e');
    }
  }

  // Method to get a random song
  Future<Song?> getRandomSong(BuildContext context, String seaName) async {
    try {
      // Get the playlist provider
      final provider = Provider.of<PlaylistProvider>(context, listen: false);
      provider.currentMood = seaName.toLowerCase();

      // Get the playlist for this mood
      final playlist = provider.playlist;
      if (playlist.isEmpty) return null;

      // If we've recommended all songs, clear the history and start over
      if (_recommendedSongIds.length >= playlist.length) {
        print('All songs have been recommended, starting over');
        _recommendedSongIds.clear();
      }

      // Filter out previously recommended songs
      final availableSongs =
          playlist
              .where((song) => !_recommendedSongIds.contains(song.songId))
              .toList();

      // Get a random song from available songs
      final random = Random();
      final randomSong = availableSongs[random.nextInt(availableSongs.length)];

      // Add this song to recommended history
      _recommendedSongIds.add(randomSong.songId);
      print('Recommended songs history: $_recommendedSongIds');

      return randomSong;
    } catch (e) {
      print('Error getting random song: $e');
      return null;
    }
  }

  // Get available messages
  Future<List<QueryDocumentSnapshot>> getAvailableMessages(
    String seaName,
    String? userEmail,
    String? lastThrownMessageId,
  ) async {
    try {
      // Query for available messages in this sea
      final querySnapshot =
          await _firestore
              .collection('Messages')
              .where('seaName', isEqualTo: seaName)
              .where('status', isEqualTo: 'available')
              .get();

      // Filter out messages
      final availableBottles =
          querySnapshot.docs.where((doc) {
            final senderEmail = doc.get('senderEmail');
            final messageId = doc.get('messageId');
            final thrownBackBy = List<String>.from(
              doc.get('thrownBackBy') ?? [],
            );

            return senderEmail != userEmail &&
                lastThrownMessageId != messageId &&
                !thrownBackBy.contains(userEmail); // Check if user is in array
          }).toList();

      return availableBottles;
    } catch (e) {
      print('Error fetching available messages: $e');
      rethrow;
    }
  }

  Future<void> createNotification({
    required String senderName,
    required String senderEmail,
    required String receiverEmail,
    required String originalMessage,
    required String originalSenderName,
    required String replyMessage,
    required String seaName,
    required String originalMessageId,
  }) async {
    try {
      final notification = Notifications(
        senderName: senderName,
        senderEmail: senderEmail,
        receiverEmail: receiverEmail,
        originalMessage: originalMessage,
        originalSenderName: originalSenderName,
        replyMessage: replyMessage,
        seaName: seaName,
        originalMessageId: originalMessageId,
      );

      await _firestore.collection('Notifications').add(notification.toMap());
      print('Notification created successfully.');
    } catch (e) {
      print('Error creating notification: $e');
      rethrow;
    }
  }
}
