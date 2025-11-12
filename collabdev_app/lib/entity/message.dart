import 'package:cloud_firestore/cloud_firestore.dart';

class Message {
  final String messageId;
  final String message;
  final String seaName;
  final String senderEmail;
  final String senderName;
  final String? receiverEmail;
  final String? replyMessage;
  final List<String> thrownBackBy;
  final String status;
  final DateTime? createTime;

  Message({
    required this.messageId,
    required this.message,
    required this.seaName,
    required this.senderEmail,
    required this.senderName,
    this.receiverEmail,
    this.replyMessage,
    this.thrownBackBy = const [],
    this.status = 'available',
    this.createTime,
  });

  // Convert Message to Firestore-compatible map
  Map<String, dynamic> toMap() {
    return {
      'messageId': messageId,
      'message': message,
      'seaName': seaName,
      'senderEmail': senderEmail,
      'senderName': senderName,
      'receiverEmail': receiverEmail,
      'replyMessage': replyMessage,
      'thrownBackBy': thrownBackBy,
      'status': status,
      'createTime':
          createTime != null
              ? createTime!.toUtc()
              : FieldValue.serverTimestamp(),
    };
  }
}
