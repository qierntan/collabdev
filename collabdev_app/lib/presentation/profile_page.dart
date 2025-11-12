import 'package:collabdev_app/component/cancelButton.dart';
import 'package:collabdev_app/model/profile_provider.dart';
import 'package:collabdev_app/services/ai/gemini_service.dart';
import 'package:collabdev_app/services/auth/firebase_service.dart';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:collabdev_app/presentation/home_page.dart';
import '../component/bottom_navigation.dart';
import '../utils/responsive_size.dart';
import 'package:flutter_translate/flutter_translate.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Future<DocumentSnapshot> userDataFuture = Future(
    () => throw translate('profile.loading'),
  ); // Loading....

  File? _selectedImage;
  String? _profileImageUrl; // Store the fetched profile image URL
  bool _isUploading = false; // Add a state variable to track upload status
  bool _isDialogOpen = false; // Add this flag to track if a dialog is open

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _fetchProfileImage(); // Fetch the profile image on initialization
  }

  Future<void> _loadUserData() async {
    try {
      final userData = await ProfileProvider().fetchUserData();
      setState(() {
        userDataFuture = Future.value(userData);
      });
    } catch (e) {
      setState(() {
        userDataFuture = Future.error(e.toString());
      });
    }
  }

  Future<void> _fetchProfileImage() async {
    try {
      final profileImageUrl = await ProfileProvider().fetchProfileImage();
      if (mounted) {
        setState(() {
          _profileImageUrl = profileImageUrl;
        });
      }
    } catch (e) {
      if (mounted) {
        try {
          final currentLocale =
              LocalizedApp.of(context).delegate.currentLocale.languageCode;

          final translatedError = await MessageApiService().translateMessage(
            e.toString(),
            currentLocale,
          );

          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(translatedError)));
        } catch (translationError) {
          final currentLocale =
              LocalizedApp.of(context).delegate.currentLocale.languageCode;

          final translatedError = await MessageApiService().translateMessage(
            e.toString(),
            currentLocale,
          );

          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(translatedError)));
        }
      }
    }
  }

  Future<void> _pickAndUploadImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
        _isUploading = true;
      });

      try {
        await ProfileProvider().uploadProfileImage(_selectedImage!);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(translate('profile.image_upload_success'))),
        );

        // Refresh the entire page to reload the BottomNavigation profile
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const ProfilePage()),
        );
      } catch (e) {
        if (mounted) {
          try {
            final currentLocale =
                LocalizedApp.of(context).delegate.currentLocale.languageCode;

            final translatedError = await MessageApiService().translateMessage(
              e.toString(),
              currentLocale,
            );

            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(translatedError)));
          } catch (translationError) {
            final currentLocale =
                LocalizedApp.of(context).delegate.currentLocale.languageCode;

            final translatedError = await MessageApiService().translateMessage(
              e.toString(),
              currentLocale,
            );

            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(translatedError)));
          }
        }
      } finally {
        if (mounted) {
          setState(() {
            _isUploading = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // Prevent default back navigation
      onPopInvoked: (bool didPop) async {
        if (!didPop) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const HomePage(),
            ), // Navigate to HomePage
          );
        }
        return; // Prevent default back navigation
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          automaticallyImplyLeading:
              false, // Prevent Flutter from adding a back arrow
          leading: null, // Explicitly set leading to null
          title: Text(
            translate('nav.profile'), // Translated
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20, // Fixed font size
              fontWeight: FontWeight.bold,
            ),
          ),
          centerTitle: true, // Center the title
        ),
        body: Stack(
          children: [
            // Main Content
            Container(
              width: double.infinity,
              height: double.infinity,
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/images/backgroundImage.jpg'),
                  fit: BoxFit.cover,
                ),
              ),
              child: SafeArea(
                child: FutureBuilder<DocumentSnapshot>(
                  future: userDataFuture,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Center(
                        child: Text(
                          snapshot.error.toString(),
                          style: const TextStyle(color: Colors.white),
                        ),
                      );
                    }

                    if (!snapshot.hasData) {
                      return const Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      );
                    }

                    final userData =
                        snapshot.data!.data() as Map<String, dynamic>;

                    return SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            // Profile Header
                            Container(
                              padding: EdgeInsets.all(
                                ResponsiveSize.getProportionateScreenWidth(16),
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
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Column(
                                    children: [
                                      // Avatar and Name
                                      Stack(
                                        alignment: Alignment.bottomRight,
                                        children: [
                                          CircleAvatar(
                                            radius:
                                                ResponsiveSize.getProportionateScreenWidth(
                                                  40,
                                                ),
                                            backgroundColor: Colors.blue[100],
                                            backgroundImage:
                                                _profileImageUrl != null
                                                    ? NetworkImage(
                                                      _profileImageUrl!,
                                                    )
                                                    : null,
                                            child:
                                                _profileImageUrl == null
                                                    ? Icon(
                                                      Icons.person,
                                                      size:
                                                          ResponsiveSize.getProportionateScreenWidth(
                                                            40,
                                                          ),
                                                      color: Colors.blue[700],
                                                    )
                                                    : null, // Show person icon if no profile image
                                          ),
                                          Positioned(
                                            bottom: -3,
                                            right: -3,
                                            child: GestureDetector(
                                              onTap: _pickAndUploadImage,
                                              child: Container(
                                                padding: EdgeInsets.all(4),
                                                decoration: BoxDecoration(
                                                  color: Colors.blue,
                                                  shape: BoxShape.circle,
                                                  border: Border.all(
                                                    color: Colors.white,
                                                    width: 2,
                                                  ),
                                                ),
                                                child: Icon(
                                                  Icons.add,
                                                  color: Colors.white,
                                                  size:
                                                      ResponsiveSize.getProportionateScreenWidth(
                                                        18,
                                                      ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(
                                        height:
                                            ResponsiveSize.getProportionateScreenHeight(
                                              12,
                                            ),
                                      ),
                                      Text(
                                        userData['name'] ?? '',
                                        style: TextStyle(
                                          fontSize:
                                              ResponsiveSize.getProportionateScreenWidth(
                                                20,
                                              ),
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        userData['email'] ?? '',
                                        style: TextStyle(
                                          fontSize:
                                              ResponsiveSize.getProportionateScreenWidth(
                                                14,
                                              ),
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              height:
                                  ResponsiveSize.getProportionateScreenHeight(
                                    16,
                                  ),
                            ),

                            // Stats Container
                            Container(
                              padding: EdgeInsets.all(
                                ResponsiveSize.getProportionateScreenWidth(16),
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
                                children: [
                                  _buildStatItem(
                                    Icons.monetization_on,
                                    translate('profile.coins'),
                                    (userData['coins'] ?? 0).toString(),
                                    Colors.amber,
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              height:
                                  ResponsiveSize.getProportionateScreenHeight(
                                    16,
                                  ),
                            ),

                            // Message Container
                            _buildMessageContainer(),
                            SizedBox(
                              height:
                                  ResponsiveSize.getProportionateScreenHeight(
                                    16,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            // Loading Indicator
            if (_isUploading)
              Container(
                color: Colors.black.withOpacity(0.5),
                child: const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
              ),
          ],
        ),
        bottomNavigationBar: const BottomNavigation(currentIndex: 4),
      ),
    );
  }

  Widget _buildStatItem(
    IconData icon,
    String label,
    String value,
    Color color,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: ResponsiveSize.getProportionateScreenHeight(8),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(
              ResponsiveSize.getProportionateScreenWidth(8),
            ),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color),
          ),
          SizedBox(width: ResponsiveSize.getProportionateScreenWidth(12)),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: ResponsiveSize.getProportionateScreenWidth(14),
                  color: Colors.grey[600],
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: ResponsiveSize.getProportionateScreenWidth(16),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMessageList() {
    return FutureBuilder<String>(
      future: FirebaseService().getUserEmail().then((email) => email ?? ''),
      builder: (context, userEmailSnapshot) {
        if (!userEmailSnapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.white),
          );
        }

        final userEmail = userEmailSnapshot.data!;

        return StreamBuilder<QuerySnapshot>(
          stream:
              FirebaseFirestore.instance
                  .collection('Messages')
                  .where('senderEmail', isEqualTo: userEmail)
                  .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return Container();
            }

            final messages = snapshot.data!.docs;

            // Group messages by seaName
            final Map<String, Map<String, List<QueryDocumentSnapshot>>>
            groupedMessages = {};
            for (var message in messages) {
              final seaName = message['seaName'] ?? 'Unknown';
              final isSent = message['senderEmail'] == userEmail;

              if (!groupedMessages.containsKey(seaName)) {
                groupedMessages[seaName] = {'Sent': [], 'Replied': []};
              }

              if (isSent) {
                groupedMessages[seaName]!['Sent']!.add(message);
              }
            }

            return StreamBuilder<QuerySnapshot>(
              stream:
                  FirebaseFirestore.instance
                      .collection('Notifications')
                      .where('senderEmail', isEqualTo: userEmail)
                      .snapshots(),
              builder: (context, notificationSnapshot) {
                if (!notificationSnapshot.hasData) {
                  return Container();
                }

                final notifications = notificationSnapshot.data!.docs;

                // Add replied messages to the groupedMessages map
                for (var notification in notifications) {
                  final seaName = notification['seaName'] ?? 'Unknown';

                  if (!groupedMessages.containsKey(seaName)) {
                    groupedMessages[seaName] = {'Sent': [], 'Replied': []};
                  }

                  final replyMessageId = notification.id;
                  final isAlreadyInReplied =
                      groupedMessages[seaName]!['Replied']!.any(
                        (msg) => msg.id == replyMessageId,
                      );

                  if (!isAlreadyInReplied) {
                    groupedMessages[seaName]!['Replied']!.add(notification);
                  }
                }

                if (messages.isEmpty && notifications.isEmpty) {
                  return Center(
                    child: Text(
                      translate(
                        'profile.no_messages',
                      ), // Translated: "No messages available."
                      style: TextStyle(color: Colors.grey),
                    ),
                  );
                } else {
                  return ListView(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children:
                        groupedMessages.entries.map((entry) {
                          final seaName = entry.key;
                          final sentMessages = entry.value['Sent']!;
                          final repliedMessages = entry.value['Replied']!;

                          return FutureBuilder<String>(
                            future: ProfileProvider().translateseaName(seaName),
                            builder: (context, translationSnapshot) {
                              final translatedseaName =
                                  translationSnapshot.data ?? seaName;

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Text(
                                      translatedseaName,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  if (sentMessages.isNotEmpty)
                                    _buildMessageSection(
                                      title: translate(
                                        'message.sent_messages',
                                      ), // Translated: "Sent Messages"
                                      messages: sentMessages,
                                      isReply: false,
                                    ),
                                  if (repliedMessages.isNotEmpty)
                                    _buildMessageSection(
                                      title: translate(
                                        'message.replied_messages',
                                      ), // Translated: "Replied Messages"
                                      messages: repliedMessages,
                                      isReply: true,
                                    ),
                                ],
                              );
                            },
                          );
                        }).toList(),
                  );
                }
              },
            );
          },
        );
      },
    );
  }

  Widget _buildMessageSection({
    required String title,
    required List<QueryDocumentSnapshot> messages,
    required bool isReply,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: messages.length,
          itemBuilder: (context, index) {
            final messageData = messages[index].data() as Map<String, dynamic>;
            final originalMessageId = messageData['originalMessageId'];
            final messageId = messageData['messageId'];

            // Format the time
            // final createTime =
            //     (messageData['createTime'] as Timestamp?)?.toDate();
            // final formattedTime = createTime != null
            //     ? "${createTime.month}/${createTime.day}/${createTime.year} ${createTime.hour}:${createTime.minute.toString().padLeft(2, '0')}"
            //     : "Unknown";

            if (isReply) {
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                child: Padding(
                  padding: const EdgeInsets.all(
                    12,
                  ), // Add padding for better spacing
                  child: Row(
                    mainAxisAlignment:
                        MainAxisAlignment
                            .spaceBetween, // Align items to the edges
                    children: [
                      // Message content
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              messageData['replyMessage'] ??
                                  translate(
                                    'message.no_reply',
                                  ), // Translated: "No reply"
                              style: const TextStyle(fontSize: 14),
                            ),
                            // const SizedBox(height: 8),
                            // Text(
                            //   "Thrown By: ${messageData['originalSenderName'] ?? 'Unknown'}",
                            //   style: const TextStyle(fontSize: 12, color: Colors.grey),
                            // ),
                          ],
                        ),
                      ),
                      // View Details button
                      ElevatedButton(
                        onPressed:
                            () => _viewReplyDetails(
                              context,
                              originalMessageId,
                              messageData,
                            ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          textStyle: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        child: Text(translate('button.view_details')),
                      ),
                    ],
                  ),
                ),
              );
            } else {
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                child: Padding(
                  padding: const EdgeInsets.all(
                    12,
                  ), // Add padding for better spacing
                  child: Row(
                    mainAxisAlignment:
                        MainAxisAlignment
                            .spaceBetween, // Align items to the edges
                    children: [
                      // Message content
                      Expanded(
                        child: Text(
                          messageData['message'] ??
                              translate(
                                'message.no_message',
                              ), // Translated: "No message"
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                      // View Details button
                      ElevatedButton(
                        onPressed:
                            () => _viewMessageDetails(context, messageId),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          textStyle: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        child: Text(
                          translate('button.view_details'),
                        ), // Translated: "View Details"
                      ),
                    ],
                  ),
                ),
              );
            }
          },
        ),
      ],
    );
  }

  void _viewMessageDetails(BuildContext context, String messageId) {
    if (_isDialogOpen) return; // Prevent multiple dialogs
    _isDialogOpen = true;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return FutureBuilder<QuerySnapshot>(
          future:
              FirebaseFirestore.instance
                  .collection('Messages')
                  .where('messageId', isEqualTo: messageId)
                  .get(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final queryDocs = snapshot.data!.docs;

            if (queryDocs.isEmpty) {
              return Center(child: Text(translate("profile.no_messages")));
            }

            final messageData = queryDocs.first.data() as Map<String, dynamic>;
            String displayedReply = messageData['replyMessage'] ?? '';
            bool isTranslated = false;

            return StatefulBuilder(
              builder: (context, setState) {
                return Dialog(
                  backgroundColor: Colors.transparent,
                  child: Container(
                    width: ResponsiveSize.getProportionateScreenWidth(320),
                    constraints: BoxConstraints(
                      maxHeight: ResponsiveSize.getProportionateScreenHeight(
                        500,
                      ),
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
                              const Icon(
                                Icons.message,
                                color: Colors.blue,
                                size: 24,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                translate(
                                  'message.details',
                                ), // Translated: "Message Details"
                                style: const TextStyle(
                                  color: Colors.blue,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Content
                        Flexible(
                          child: SingleChildScrollView(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Original Message
                                  Text(
                                    translate(
                                      'message.original_message',
                                    ), // Translated: "Original Message"
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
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
                                      messageData['message'] ??
                                          translate(
                                            'message.no_message',
                                          ), // Translated: "No message"
                                      style: const TextStyle(fontSize: 14),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  // Reply Message
                                  Text(
                                    translate(
                                      'message.replies',
                                    ), // Translated: "Reply Message"
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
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
                                      displayedReply.isNotEmpty
                                          ? displayedReply
                                          : translate(
                                            'message.no_reply',
                                          ), // Translated: "No reply"
                                      style: const TextStyle(fontSize: 14),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        // Action Buttons
                        Padding(
                          padding: const EdgeInsets.all(20),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              // Translate Button
                              OutlinedButton(
                                onPressed: () async {
                                  if (isTranslated) {
                                    // Revert to original reply
                                    setState(() {
                                      displayedReply =
                                          messageData['replyMessage'] ?? '';
                                      isTranslated = false;
                                    });
                                  } else {
                                    // Translate the reply
                                    try {
                                      final currentLocale =
                                          LocalizedApp.of(
                                            context,
                                          ).delegate.currentLocale.languageCode;

                                      final translatedReply =
                                          await MessageApiService()
                                              .translateMessage(
                                                messageData['replyMessage'] ??
                                                    '',
                                                currentLocale,
                                              );

                                      setState(() {
                                        displayedReply = translatedReply;
                                        isTranslated = true;
                                      });
                                    } catch (e) {
                                      print('Translation error: $e');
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
                                              .translate // Revert icon
                                          : Icons.translate, // Translate icon
                                      color: Colors.blue,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      isTranslated
                                          ? translate(
                                            'button.original',
                                          ) // "Original" button text
                                          : translate(
                                            'message.translate',
                                          ), // "Translate" button text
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
                );
              },
            );
          },
        );
      },
    ).then((_) {
      // Reset the flag when the dialog is closed
      _isDialogOpen = false;
    });
  }

  void _viewReplyDetails(
    BuildContext context,
    String originalMessageId,
    Map<String, dynamic> replyData,
  ) {
    if (_isDialogOpen) return; // Prevent multiple dialogs
    _isDialogOpen = true;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return FutureBuilder<QuerySnapshot>(
          future:
              FirebaseFirestore.instance
                  .collection('Messages')
                  .where('messageId', isEqualTo: originalMessageId)
                  .get(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final queryDocs = snapshot.data!.docs;

            if (queryDocs.isEmpty) {
              return Center(
                child: Text(translate('error.original_message_not_found')),
              );
            }

            final originalMessageData =
                queryDocs.first.data() as Map<String, dynamic>;
            String displayedOriginalMessage =
                originalMessageData['message'] ?? '';
            bool isOriginalMessageTranslated = false;

            return StatefulBuilder(
              builder: (context, setState) {
                return Dialog(
                  backgroundColor: Colors.transparent,
                  child: Container(
                    width: ResponsiveSize.getProportionateScreenWidth(320),
                    constraints: BoxConstraints(
                      maxHeight: ResponsiveSize.getProportionateScreenHeight(
                        500,
                      ),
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
                              const Icon(
                                Icons.reply,
                                color: Colors.blue,
                                size: 24,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                translate(
                                  'message.reply_details',
                                ), // Translated: "Reply Details"
                                style: const TextStyle(
                                  color: Colors.blue,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Content
                        Flexible(
                          child: SingleChildScrollView(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Original Message
                                  Text(
                                    translate(
                                      'message.original_message',
                                    ), // Translated: "Original Message"
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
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
                                      displayedOriginalMessage.isNotEmpty
                                          ? displayedOriginalMessage
                                          : translate(
                                            'message.no_message',
                                          ), // Translated: "No message"
                                      style: const TextStyle(fontSize: 14),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  // Reply Message
                                  Text(
                                    translate(
                                      'message.your_reply',
                                    ), // Translated: "Your Reply"
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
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
                                      replyData['replyMessage'] ??
                                          translate(
                                            'message.no_reply',
                                          ), // Translated: "No reply"
                                      style: const TextStyle(fontSize: 14),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        // Action Buttons
                        Padding(
                          padding: const EdgeInsets.all(20),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              // Translate Button for Original Message
                              OutlinedButton(
                                onPressed: () async {
                                  if (isOriginalMessageTranslated) {
                                    // Revert to original message
                                    setState(() {
                                      displayedOriginalMessage =
                                          originalMessageData['message'] ?? '';
                                      isOriginalMessageTranslated = false;
                                    });
                                  } else {
                                    // Translate the original message
                                    try {
                                      final currentLocale =
                                          LocalizedApp.of(
                                            context,
                                          ).delegate.currentLocale.languageCode;

                                      final translatedMessage =
                                          await MessageApiService()
                                              .translateMessage(
                                                originalMessageData['message'] ??
                                                    '',
                                                currentLocale,
                                              );

                                      setState(() {
                                        displayedOriginalMessage =
                                            translatedMessage;
                                        isOriginalMessageTranslated = true;
                                      });
                                    } catch (e) {
                                      print('Translation error: $e');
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
                                      isOriginalMessageTranslated
                                          ? Icons
                                              .translate // Revert icon
                                          : Icons.translate, // Translate icon
                                      color: Colors.blue,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      isOriginalMessageTranslated
                                          ? translate(
                                            'button.original',
                                          ) // "Original" button text
                                          : translate(
                                            'message.translate',
                                          ), // "Translate" button text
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
                );
              },
            );
          },
        );
      },
    ).then((_) {
      // Reset the flag when the dialog is closed
      _isDialogOpen = false;
    });
  }

  Widget _buildMessageContainer() {
    final messageList = _buildMessageList();

    // Check if the message list is empty or null
    if (messageList is SizedBox) {
      return const SizedBox.shrink(); // Return an invisible widget
    }

    return Container(
      padding: EdgeInsets.all(ResponsiveSize.getProportionateScreenWidth(16)),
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
      child: messageList,
    );
  }
}
