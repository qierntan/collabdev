import 'package:cloud_firestore/cloud_firestore.dart';

class Notifications {
  final String senderName;
  final String senderEmail;
  final String receiverEmail;
  final String originalMessage;
  final String originalSenderName;
  final String replyMessage;
  final String seaName;
  final String originalMessageId;
  final bool isRead;
  final DateTime? createTime;

  Notifications({
    required this.senderName,
    required this.senderEmail,
    required this.receiverEmail,
    required this.originalMessage,
    required this.originalSenderName,
    required this.replyMessage,
    required this.seaName,
    required this.originalMessageId,
    this.isRead = false,
    this.createTime,
  });

  // Convert Notification to Firestore-compatible map
  Map<String, dynamic> toMap() {
    return {
      'senderName': senderName,
      'senderEmail': senderEmail,
      'receiverEmail': receiverEmail,
      'originalMessage': originalMessage,
      'originalSenderName': originalSenderName,
      'replyMessage': replyMessage,
      'seaName': seaName,
      'originalMessageId': originalMessageId,
      'isRead': isRead,
      'createTime':
          createTime != null
              ? createTime!.toUtc()
              : FieldValue.serverTimestamp(),
    };
  }
}
