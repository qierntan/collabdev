import 'package:collabdev_app/component/cancelButton.dart';
import 'package:collabdev_app/model/homepage_provider.dart';
import 'package:collabdev_app/presentation/reward_page.dart';
import 'package:collabdev_app/services/ai/gemini_service.dart';
import 'package:collabdev_app/services/auth/firebase_service.dart';
import 'package:flutter/material.dart';
import '../component/sea.dart';
import '../component/bottom_navigation.dart';
import 'sea_page.dart';
import 'package:flutter_translate/flutter_translate.dart';
import 'gate.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final HomePageProvider _homePageProvider = HomePageProvider();
  int _unreadNotificationCount = 0; // Track unread notifications
  bool _isDialogOpen = false; // Track if a dialog is open

  @override
  void initState() {
    super.initState();
    _homePageProvider.listenToUnreadNotificationCount((count) {
      if (mounted) {
        setState(() {
          _unreadNotificationCount = count;
        });
      }
    });
  }

  // Navigate to the SeaPage
  void _navigateToSea(BuildContext context, String seaName) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => SeaPage(seaName: seaName)),
    );
  }

  // Notifications
  void _showNotifications(BuildContext context) async {
    if (_isDialogOpen) return; // Prevent multiple dialogs
    _isDialogOpen = true;

    try {
      final userEmail = FirebaseService.currentEmail;
      if (userEmail == null) {
        throw Exception("User email is null.");
      }

      // Fetch notifications from Firestore
      final querySnapshot =
          await FirebaseFirestore.instance
              .collection('Notifications')
              .orderBy('createTime', descending: true)
              .get();

      // Separate user-specific reply notifications and global workshop notifications
      final userNotifications =
          querySnapshot.docs.where((doc) {
            final data = doc.data();
            final receiverEmail = data['receiverEmail'] as String?;
            final isRead = data['isRead'];

            // Handle isRead as a bool
            if (isRead is bool) {
              return receiverEmail == userEmail && isRead == false;
            }
            return false;
          }).toList();

      final workshopNotifications =
          querySnapshot.docs.where((doc) {
            final data = doc.data();
            final isReadMap = data['isRead'];

            // Handle isRead as a Map<String, dynamic>
            if (isReadMap is Map<String, dynamic>) {
              return isReadMap[userEmail] == false;
            }
            return false;
          }).toList();

      // Combine both types of notifications
      final allNotifications = [...userNotifications, ...workshopNotifications];

      showDialog(
        barrierDismissible: false,
        context: context,
        builder:
            (context) => Dialog(
              backgroundColor: Colors.transparent,
              child: Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.8,
                  maxWidth: MediaQuery.of(context).size.width * 0.9,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.95),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 20,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(24),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.blue.shade100,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.notifications_outlined,
                              color: Colors.blue,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              translate('notifications.title'),
                              style: const TextStyle(
                                color: Colors.black87,
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(
                              Icons.close,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),

                    if (allNotifications.isEmpty)
                      // Empty State
                      Padding(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.notifications_none_outlined,
                              size: 64,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              translate('notifications.empty'),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      // Notifications List
                      Flexible(
                        child: ListView.separated(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          shrinkWrap: true,
                          itemCount: allNotifications.length,
                          separatorBuilder:
                              (context, index) => const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final notification = allNotifications[index];
                            final data =
                                // ignore: unnecessary_cast
                                notification.data() as Map<String, dynamic>;
                            final originalMessage =
                                data['originalMessage'] as String? ?? '';
                            final replyMessage =
                                data['replyMessage'] as String? ?? '';
                            final isWorkshopNotification =
                                data['isRead'] is Map<String, dynamic>;

                            return ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 8,
                              ),
                              leading: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade50,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  isWorkshopNotification
                                      ? Icons.work_outline
                                      : Icons.chat_outlined,
                                  color: Colors.blue,
                                  size: 24,
                                ),
                              ),
                              title: Text(
                                isWorkshopNotification
                                    ? translate('notifications.new_workshop')
                                    : translate('notifications.new_reply'),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                              subtitle: Text(
                                isWorkshopNotification
                                    ? data['workshopName'] ?? ''
                                    : originalMessage,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  height: 1.5,
                                ),
                              ),
                              onTap: () async {
                                // Mark notification as read
                                if (data['isRead'] is bool) {
                                  await notification.reference.update({
                                    "isRead": true,
                                  });
                                } else if (data['isRead']
                                    is Map<String, dynamic>) {
                                  final isReadMap =
                                      data['isRead'] as Map<String, dynamic>;
                                  isReadMap[userEmail] = true;
                                  await notification.reference.update({
                                    "isRead": isReadMap,
                                  });
                                }

                                Navigator.pop(context); // Close the dialog
                                _isDialogOpen = false;

                                if (isWorkshopNotification) {
                                  // Navigate to RewardPage with Workshop tab selected
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder:
                                          (context) => const RewardPage(
                                            initialTabIndex: 1,
                                          ),
                                    ),
                                  );
                                } else {
                                  // Show reply details for reply notifications
                                  _showNotificationDetails(
                                    context,
                                    originalMessage,
                                    replyMessage,
                                  );
                                }
                              },
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),
      ).then((_) {
        _isDialogOpen = false; // Reset the flag when the dialog is closed
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load notifications: $e')),
      );
      _isDialogOpen = false;
    }
  }

  void _showNotificationDetails(
    BuildContext context,
    String originalMessage,
    String replyMessage,
  ) {
    if (_isDialogOpen) return; // Prevent multiple dialogs
    _isDialogOpen = true;

    String displayedMessage = replyMessage; // Initially show the reply message
    bool isTranslated = false; // Track whether the message is translated

    showDialog(
      barrierDismissible: false,
      context: context,
      builder:
          (context) => StatefulBuilder(
            builder:
                (context, setState) => Dialog(
                  backgroundColor: Colors.transparent,
                  child: Container(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.of(context).size.height * 0.7,
                      maxWidth: MediaQuery.of(context).size.width * 0.9,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Header
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: const BoxDecoration(
                            color: Colors.blue,
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(20),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.chat_bubble_outline,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  translate('notifications.details'),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              IconButton(
                                onPressed: () => Navigator.pop(context),
                                icon: const Icon(
                                  Icons.close,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Content
                        Flexible(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Original Message
                                Container(
                                  margin: const EdgeInsets.only(bottom: 16),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.grey[100],
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: Colors.grey[300]!,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        translate(
                                          'notifications.original_message',
                                        ),
                                        style: TextStyle(
                                          color: Colors.grey[600],
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        originalMessage,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          height: 1.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                // Reply Message
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.blue[50],
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: Colors.blue[100]!,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        translate(
                                          'notifications.reply_message',
                                        ),
                                        style: TextStyle(
                                          color: Colors.blue[700],
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        displayedMessage,
                                        style: TextStyle(
                                          fontSize: 16,
                                          height: 1.5,
                                          color: Colors.blue[900],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Actions
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.grey[50],
                            borderRadius: const BorderRadius.vertical(
                              bottom: Radius.circular(20),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              // Translate/Original Button
                              OutlinedButton(
                                onPressed: () async {
                                  if (isTranslated) {
                                    // Revert to original message
                                    setState(() {
                                      displayedMessage = replyMessage;
                                      isTranslated = false;
                                    });
                                  } else {
                                    // Translate the message
                                    try {
                                      final currentLocale =
                                          LocalizedApp.of(
                                            context,
                                          ).delegate.currentLocale.languageCode;

                                      final translatedMessage =
                                          await MessageApiService()
                                              .translateMessage(
                                                replyMessage,
                                                currentLocale,
                                              );

                                      setState(() {
                                        displayedMessage = translatedMessage;
                                        isTranslated = true;
                                      });
                                    } catch (e) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            translate('error.translate_failed'),
                                          ),
                                        ),
                                      );
                                    }
                                  }
                                },
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.blue,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 12,
                                  ),
                                  side: BorderSide.none,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      isTranslated
                                          ? Icons
                                              .translate // Icon for reverting to original
                                          : Icons
                                              .translate, // Icon for translating
                                      color: Colors.blue,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      isTranslated
                                          ? translate('button.original')
                                          : translate('message.translate'),
                                    ),
                                  ],
                                ),
                              ),

                              // Close Button
                              CancelButton(
                                onPressed: () {
                                  Navigator.pop(context);
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
          ),
    ).then((_) {
      _isDialogOpen = false; // Reset the flag when the dialog is closed
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // Prevent default back navigation
      onPopInvoked: (bool didPop) async {
        if (!didPop) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => GatePage()),
          );
        }
        // Prevent default back navigation
      },
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed:
                () => Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => GatePage()),
                ),
          ),
          actions: [
            Stack(
              alignment: Alignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.notifications, color: Colors.white),
                  onPressed: () {
                    _showNotifications(context);
                  },
                ),
                if (_unreadNotificationCount > 0)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Text(
                        _unreadNotificationCount.toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
        body: GestureDetector(
          child: Stack(
            children: [
              Positioned.fill(
                child: Image.asset(
                  'assets/images/backgroundImage.jpg',
                  fit: BoxFit.cover,
                ),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Sea(
                        seaName: translate('sea.happy'),
                        onTap: () => _navigateToSea(context, 'Happy'),
                      ),
                      const SizedBox(height: 30),
                      Sea(
                        seaName: translate('sea.sad'),
                        onTap: () => _navigateToSea(context, 'Sad'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                  Sea(
                    seaName: translate('sea.angry'),
                    onTap: () => _navigateToSea(context, 'Angry'),
                  ),
                ],
              ),
            ],
          ),
        ),
        bottomNavigationBar: BottomNavigation(currentIndex: 0),
      ),
    );
  }
}
