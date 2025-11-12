import 'package:collabdev_app/component/cancelButton.dart';
import 'package:collabdev_app/component/error_message.dart';
import 'package:collabdev_app/component/success_message.dart';
import 'package:collabdev_app/entity/bottle.dart';
import 'package:collabdev_app/model/sea_provider.dart';
import 'package:collabdev_app/services/ai/cloudinary_service.dart';
import 'package:collabdev_app/services/ai/gemini_service.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../component/bottom_navigation.dart';
import '../component/floating_bottles.dart';
import '../services/auth/firebase_service.dart';
import 'dart:math';
import 'package:flutter_translate/flutter_translate.dart';
import '../utils/responsive_size.dart';
import 'package:provider/provider.dart';
import '../presentation/musicPlayer/song_page.dart';
import '../../model/playlist_provider.dart';

class SeaPage extends StatefulWidget {
  final String seaName;

  const SeaPage({super.key, required this.seaName});

  @override
  State<SeaPage> createState() => _SeaPageState();
}

class _SeaPageState extends State<SeaPage> {
  final _messageController = TextEditingController();
  final seaProvider = SeaProvider();
  late QueryDocumentSnapshot randomBottle;
  String _currentDisplayedMessage = '';

  final _sendColor = Colors.blue[700]!;

  // Add this variable to track last thrown message ID
  String? _lastThrownMessageId;

  // Add this flag to track if a dialog is open
  bool _isDialogOpen = false;

  @override
  void initState() {
    super.initState();
    SeaProvider().loadUserData(context);
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  // Method to get mood color based on music type
  Color _getMoodColor(String mood) {
    switch (mood.toLowerCase()) {
      case 'happy':
        return Colors.amber;
      case 'sad':
        return Colors.blue;
      case 'angry':
        return Colors.red;
      default:
        return Colors.indigo;
    }
  }

  // Method to get mood icon based on music type
  IconData _getMoodIcon(String mood) {
    switch (mood.toLowerCase()) {
      case 'happy':
        return Icons.sentiment_very_satisfied;
      case 'sad':
        return Icons.sentiment_dissatisfied;
      case 'angry':
        return Icons.sentiment_very_dissatisfied;
      default:
        return Icons.music_note;
    }
  }

  // Throw Bottle
  void _showThrowBottleDialog() {
    if (_isDialogOpen) return; // Prevent multiple dialogs
    _isDialogOpen = true;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.8,
              ),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.95),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.1),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(20),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.create, color: Colors.blue, size: 24),
                        const SizedBox(width: 12),
                        Text(
                          translate('message.write'),
                          style: const TextStyle(
                            color: Colors.blue,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Scrollable content
                  Flexible(
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: TextField(
                          controller: _messageController,
                          decoration: InputDecoration(
                            hintText: translate('message.share'),
                            filled: true,
                            fillColor: Colors.grey[100],
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Colors.grey.withOpacity(0.2),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Colors.blue),
                            ),
                          ),
                          maxLines: 4,
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                  ),
                  // Fixed bottom buttons
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        CancelButton(
                          onPressed: () {
                            _messageController.clear();
                            Navigator.pop(context);
                          },
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          autofocus: _isDialogOpen = false,
                          onPressed: _submitMessage,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _sendColor,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(translate('button.send')),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
    ).then((_) {
      // Reset the flag when the dialog is closed
      _isDialogOpen = false;
    });
  }

  Future<void> _submitMessage() async {
    // Check if the dialog is already open
    if (_isDialogOpen) return; // Prevent multiple dialogs
    _isDialogOpen = true;
    final message = _messageController.text.trim();
    if (message.isEmpty) {
      await ErrorDialog(
        context,
      ).showErrorDialog(message: translate('error.empty_message'));
      return;
    }

    try {
      // Check for URLs
      final containsUrl = await seaProvider.containsUrl(message);
      if (containsUrl) {
        await ErrorDialog(
          context,
        ).showErrorDialog(message: translate('error.contains_link'));
        return;
      }

      // Get user email
      final userEmail = FirebaseService.currentEmail;

      // Get current user data
      final userDoc = await FirebaseService().getCurrentUser();
      final senderName =
          ((userDoc?.data() as Map<String, dynamic>?)?['name'] ?? userEmail)
              as String;
      final currentCoins =
          ((userDoc?.data() as Map<String, dynamic>?)?['coins'] ?? 0) as int;

      // Update user coins (+10)
      await seaProvider.updateUserCoins(currentCoins);

      // Store the message in Firestore
      await seaProvider.storeMessage(
        message: message,
        seaName: widget.seaName,
        userEmail: userEmail!,
        senderName: senderName,
      );

      // Clear input and close dialog
      _messageController.clear();
      Navigator.pop(context);

      // Show success message
      await SuccessDialog(context).showSuccessDialog(
        title: translate('message.successTitle'),
        message: translate('message.success'),
      );

      // Show music recommendation after success message is dismissed
      if (mounted) {
        _showMusicRecommendationDialog(widget.seaName);
      }
    } catch (e) {
      await ErrorDialog(context).showErrorDialog(
        message: translate(
          'error.send_failed',
        ).replaceAll('{error}', e.toString()),
      );
    }
  }

  Future<void> _showMusicRecommendationDialog(String seaName) async {
    if (_isDialogOpen) return; // Prevent multiple dialogs
    _isDialogOpen = true;

    // Get a random song recommendation
    final randomSong = await SeaProvider().getRandomSong(context, seaName);
    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => Dialog(
            backgroundColor: Colors.transparent,
            child: Container(
              width: ResponsiveSize.getProportionateScreenWidth(320),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.95),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: _getMoodColor(seaName).withOpacity(0.1),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(20),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _getMoodIcon(seaName),
                          color: _getMoodColor(seaName),
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          translate('music.recommendation_title'),
                          style: TextStyle(
                            color: _getMoodColor(seaName),
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Song recommendation content
                  if (randomSong != null) ...[
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          // Song image
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.asset(
                              randomSong.albumArtImagePath,
                              width: 120,
                              height: 120,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(height: 16),
                          // Song title
                          Text(
                            randomSong.songName,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          // Artist name
                          Text(
                            randomSong.artistName,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 20),
                          // Action buttons
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CancelButton(
                                onPressed: () {
                                  Navigator.pop(context);
                                },
                              ),
                              const SizedBox(width: 12),
                              // Listen button
                              ElevatedButton.icon(
                                onPressed: () {
                                  Navigator.pop(context); // Close dialog
                                  // Get the playlist provider
                                  final provider =
                                      Provider.of<PlaylistProvider>(
                                        context,
                                        listen: false,
                                      );
                                  // Find the index of the random song
                                  final songIndex = provider.playlist.indexOf(
                                    randomSong,
                                  );
                                  if (songIndex != -1) {
                                    provider.currentSongIndex = songIndex;
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => const SongPage(),
                                      ),
                                    );
                                  }
                                },
                                icon: const Icon(
                                  Icons.play_circle_outline,
                                  color: Colors.black,
                                ),
                                label: Text(translate('button.listen')),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _getMoodColor(seaName),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ] else ...[
                    // Show message if no song is available
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        translate('music.no_recommendation'),
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ),
                    CancelButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
    ).then((_) {
      // Reset the flag when the dialog is closed
      _isDialogOpen = false;
    });
  }

  // Receive Bottle
  Future<void> _receiveBottle() async {
    final userEmail = FirebaseService.currentEmail;
    try {
      // Use SeaProvider to get available messages
      final availableBottles = await seaProvider.getAvailableMessages(
        widget.seaName,
        userEmail,
        _lastThrownMessageId,
      );

      if (availableBottles.isEmpty) {
        // Show error dialog if no messages are available
        await ErrorDialog(
          context,
        ).showErrorDialog(message: translate('error.no_messages'));
        return;
      }

      // Get a random message from filtered bottles
      final random = Random();
      randomBottle = availableBottles[random.nextInt(availableBottles.length)];
      final message = randomBottle.get('message');

      // Show the message dialog
      _showMessageDialog(randomBottle, message);
    } catch (e) {
      // Show the error dialog with the translated error message
      await ErrorDialog(context).showErrorDialog(
        message: translate(
          'error.receive_failed',
        ).replaceAll('{error}', e.toString()),
      );
    }
  }

  Future<void> _translateMessage(String message) async {
    try {
      // Show loading dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      final currentLocale =
          LocalizedApp.of(context).delegate.currentLocale.languageCode;

      // Call the SeaProvider's translateMessage method
      final translatedText = await MessageApiService().translateMessage(
        message,
        currentLocale,
      );

      // Check if the translated text is the same as the original message
      if (translatedText == message) {
        Navigator.pop(context); // Remove loading dialog
        await ErrorDialog(
          context,
        ).showErrorDialog(message: translate('error.same_language'));
        return;
      }

      _currentDisplayedMessage = translatedText;

      // Close the loading dialog
      Navigator.pop(context); // Remove loading dialog
      Navigator.pop(context); // Remove current dialog

      // Show the translated message in a new dialog
      _showMessageDialog(randomBottle, translatedText);
    } catch (e) {
      Navigator.pop(context); // Remove loading dialog
      await ErrorDialog(context).showErrorDialog(
        message: translate(
          'error.translate_failed',
        ).replaceAll('{error}', e.toString()),
      );
    }
  }

  void _replyToMessage(QueryDocumentSnapshot bottle) {
    if (_isDialogOpen) return; // Prevent multiple dialogs
    _isDialogOpen = true;

    Navigator.pop(context); // Close the original message dialog first
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.8,
              ),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.95),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.1),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(20),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.reply, color: Colors.blue, size: 24),
                        const SizedBox(width: 12),
                        Text(
                          translate('message.reply'),
                          style: TextStyle(
                            color: Colors.blue,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Scrollable content
                  Flexible(
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.grey[100],
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.grey.withOpacity(0.2),
                                ),
                              ),
                              child: Text(
                                _currentDisplayedMessage.isNotEmpty
                                    ? _currentDisplayedMessage
                                    : bottle.get('message'),
                                style: const TextStyle(fontSize: 16),
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextField(
                              controller: _messageController,
                              decoration: InputDecoration(
                                hintText: translate('message.write_reply'),
                                filled: true,
                                fillColor: Colors.grey[100],
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: Colors.grey.withOpacity(0.2),
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                    color: Colors.blue,
                                  ),
                                ),
                              ),
                              maxLines: 4,
                              style: const TextStyle(fontSize: 16),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Fixed bottom buttons
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        CancelButton(
                          onPressed: () {
                            _messageController.clear();
                            Navigator.pop(context);
                            _showMessageDialog(
                              bottle,
                              _currentDisplayedMessage.isNotEmpty
                                  ? _currentDisplayedMessage
                                  : bottle.get('message'),
                            );
                          },
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          autofocus: _isDialogOpen = false,
                          onPressed: () => _submitReply(bottle),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _sendColor,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(translate('button.send')),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
    ).then((_) {
      // Reset the flag when the dialog is closed
      _isDialogOpen = false;
    });
  }

  void _showMessageDialog(QueryDocumentSnapshot bottle, String message) {
    // Only reset if it's a new message, not when returning from reply
    if (message == bottle.get('message')) {
      _currentDisplayedMessage = '';
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => Dialog(
            backgroundColor: Colors.transparent,
            child: Container(
              width: ResponsiveSize.getProportionateScreenWidth(320),
              constraints: BoxConstraints(
                maxHeight: ResponsiveSize.getProportionateScreenHeight(500),
              ),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.95),
                borderRadius: BorderRadius.circular(
                  ResponsiveSize.getProportionateScreenWidth(20),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Scrollable content
                  Flexible(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Original message
                          if (_currentDisplayedMessage.isNotEmpty) ...[
                            Padding(
                              padding: EdgeInsets.only(
                                top: ResponsiveSize.getProportionateScreenWidth(
                                  20,
                                ),
                                left:
                                    ResponsiveSize.getProportionateScreenWidth(
                                      20,
                                    ),
                                right:
                                    ResponsiveSize.getProportionateScreenWidth(
                                      20,
                                    ),
                                bottom: 0,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    translate('message.original'),
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.grey[100],
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      bottle.get('message'),
                                      style: TextStyle(
                                        fontSize:
                                            ResponsiveSize.getProportionateScreenWidth(
                                              16,
                                            ),
                                        color: Colors.grey[900],
                                      ),
                                    ),
                                  ),
                                  const Divider(height: 32),
                                ],
                              ),
                            ),
                          ],

                          // Current message (original or translated)
                          Padding(
                            padding: EdgeInsets.all(
                              ResponsiveSize.getProportionateScreenWidth(20),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (_currentDisplayedMessage.isNotEmpty) ...[
                                  Text(
                                    translate('message.translated'),
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                ],
                                Container(
                                  // Add container for consistent style
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.grey[100],
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    message,
                                    style: TextStyle(
                                      fontSize:
                                          ResponsiveSize.getProportionateScreenWidth(
                                            16,
                                          ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Action buttons (fixed at bottom)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.withOpacity(0.1)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildActionButton(
                          icon: Icons.translate,
                          label: translate('message.translate'),
                          onPressed: () => _translateMessage(message),
                          color: Colors.blue[600]!,
                        ),
                        Container(
                          height: 24,
                          width: 1,
                          color: Colors.grey.withOpacity(0.3),
                        ),
                        _buildActionButton(
                          icon: Icons.reply,
                          label: translate('message.reply_action'),
                          onPressed: () => _replyToMessage(bottle),
                          color: Colors.teal[600]!,
                        ),
                        Container(
                          height: 24,
                          width: 1,
                          color: Colors.grey.withOpacity(0.3),
                        ),
                        _buildActionButton(
                          icon: Icons.undo,
                          label: translate('message.throw_back'),
                          onPressed: () => _throwBackBottle(bottle),
                          color: Colors.amber[700]!,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
    );
  }

  Future<void> _submitReply(QueryDocumentSnapshot bottle) async {
    // Check if the dialog is already open
    if (_isDialogOpen) return; // Prevent multiple dialogs
    _isDialogOpen = true;

    final reply = _messageController.text.trim();
    if (reply.isEmpty) {
      await ErrorDialog(
        context,
      ).showErrorDialog(message: translate('error.empty_reply'));
      return;
    }

    try {
      // Check for URLs
      final containsUrl = await seaProvider.containsUrl(reply);
      if (containsUrl) {
        await ErrorDialog(
          context,
        ).showErrorDialog(message: translate('error.contains_link'));
        return;
      }

      // Get user email (receiver)
      final userEmail = FirebaseService.currentEmail;

      // Get current user data
      final userDoc = FirebaseService().getCurrentUser();
      final userData = (await userDoc)?.data() as Map<String, dynamic>?;
      final currentCoins = (userData?['coins'] ?? 0) as int;

      // Update user coins (+10)
      await seaProvider.updateUserCoins(currentCoins);

      // Update original message with receiver email and reply message
      await bottle.reference.update({
        'status': 'notAvailable',
        'receiverEmail': userEmail, // Set receiver email
        'replyMessage': reply, // Set reply message
      });

      // Create a notification for the original sender
      await seaProvider.createNotification(
        senderName: userData?['name'] ?? userEmail!,
        senderEmail: userEmail!,
        receiverEmail: bottle.get('senderEmail'),
        originalMessage: bottle.get('message'),
        originalSenderName: bottle.get('senderName'),
        replyMessage: reply,
        seaName: widget.seaName,
        originalMessageId: bottle.get('messageId'),
      );

      // Clear input and close dialog
      _messageController.clear();
      Navigator.pop(context);

      // Show success message
      await SuccessDialog(context).showSuccessDialog(
        title: translate('message.successReplyTitle'),
        message: translate('message.successReply'),
      );
    } catch (e) {
      await ErrorDialog(context).showErrorDialog(
        message: translate(
          'error.reply_failed',
        ).replaceAll('{error}', e.toString()),
      );
    } finally {
      // Reset the flag when the dialog is closed
      _isDialogOpen = false;
    }
  }

  Future<void> _throwBackBottle(QueryDocumentSnapshot bottle) async {
    try {
      final userEmail = FirebaseService.currentEmail;

      // Update the message in Firestore using arrayUnion to add email to array
      await bottle.reference.update({
        'thrownBackBy': FieldValue.arrayUnion([userEmail]),
      });

      // Store the ID of thrown message locally
      _lastThrownMessageId = bottle.get('messageId');

      Navigator.pop(context);

      // Show success message
      await SuccessDialog(context).showSuccessDialog(
        title: translate('message.throw_back_success_title'),
        message: translate('message.throw_back_success_message'),
      );
    } catch (e) {
      await ErrorDialog(
        context,
      ).showErrorDialog(message: translate('error.throw_back_failed'));
    }
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    required Color color,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: Colors.white,
            size: ResponsiveSize.getProportionateScreenWidth(24),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          translate('sea.${widget.seaName.toLowerCase()}'),
          style: TextStyle(
            color: Colors.white,
            fontSize: ResponsiveSize.getProportionateScreenWidth(20),
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // Background Image
          Positioned.fill(
            child: Image.asset(
              'assets/images/backgroundImage.jpg',
              fit: BoxFit.cover,
            ),
          ),
          FloatingBottles(seaName: widget.seaName),
          // Throw Bottle Button (Bottom Left)
          Positioned(
            bottom: ResponsiveSize.getProportionateScreenHeight(35),
            left: ResponsiveSize.getProportionateScreenWidth(20),
            child: GestureDetector(
              onTap: _showThrowBottleDialog,
              child: Column(
                children: [
                  Consumer<Bottle>(
                    builder: (context, bottleProvider, child) {
                      final iconPath = bottleProvider.selectedBottleIcon;

                      if (iconPath.startsWith('http')) {
                        // Use Cloudinary URL
                        return Image.network(
                          iconPath,
                          width: ResponsiveSize.getProportionateScreenWidth(80),
                          height: ResponsiveSize.getProportionateScreenWidth(
                            80,
                          ),
                          errorBuilder: (context, error, stackTrace) {
                            // Fallback to default icon if Cloudinary image fails
                            return Image.asset(
                              'assets/images/defaultBottleIcon.png',
                              width: ResponsiveSize.getProportionateScreenWidth(
                                80,
                              ),
                              height:
                                  ResponsiveSize.getProportionateScreenWidth(
                                    80,
                                  ),
                            );
                          },
                        );
                      } else {
                        // Fetch the bottle icon from Cloudinary
                        return FutureBuilder<String?>(
                          future: CloudinaryService().fetchBottleIconImage(
                            iconPath,
                          ),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const CircularProgressIndicator(); // Show loading indicator
                            } else if (snapshot.hasError ||
                                snapshot.data == null) {
                              // Fallback to default icon if Cloudinary image fails
                              return Image.asset(
                                'assets/images/defaultBottleIcon.png',
                                width:
                                    ResponsiveSize.getProportionateScreenWidth(
                                      80,
                                    ),
                                height:
                                    ResponsiveSize.getProportionateScreenWidth(
                                      80,
                                    ),
                              );
                            } else {
                              // Display the fetched Cloudinary image
                              return Image.network(
                                snapshot.data!,
                                width:
                                    ResponsiveSize.getProportionateScreenWidth(
                                      80,
                                    ),
                                height:
                                    ResponsiveSize.getProportionateScreenWidth(
                                      80,
                                    ),
                                errorBuilder: (context, error, stackTrace) {
                                  // Fallback to default icon if network image fails
                                  return Image.asset(
                                    'assets/images/defaultBottleIcon.png',
                                    width:
                                        ResponsiveSize.getProportionateScreenWidth(
                                          80,
                                        ),
                                    height:
                                        ResponsiveSize.getProportionateScreenWidth(
                                          80,
                                        ),
                                  );
                                },
                              );
                            }
                          },
                        );
                      }
                    },
                  ),
                  SizedBox(
                    height: ResponsiveSize.getProportionateScreenHeight(5),
                  ),
                  Text(
                    translate('message.throw'),
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: ResponsiveSize.getProportionateScreenWidth(16),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Receive Bottle Button (Bottom Right)
          Positioned(
            bottom: ResponsiveSize.getProportionateScreenHeight(35),
            right: ResponsiveSize.getProportionateScreenWidth(20),
            child: GestureDetector(
              onTap: _receiveBottle,
              child: Column(
                children: [
                  Image.asset(
                    'assets/images/bucket.png',
                    width: ResponsiveSize.getProportionateScreenWidth(80),
                    height: ResponsiveSize.getProportionateScreenWidth(80),
                  ),
                  SizedBox(
                    height: ResponsiveSize.getProportionateScreenHeight(5),
                  ),
                  Text(
                    translate('message.receive'),
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: ResponsiveSize.getProportionateScreenWidth(16),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const BottomNavigation(currentIndex: -1),
    );
  }
}
