import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/message_entity.dart';

class MessageModel extends MessageEntity {
  const MessageModel({
    required super.id,
    required super.senderId,
    required super.receiverId,
    required super.text,
    required super.timestamp,
    required super.isEdited,
    required super.readBy,
  });

  factory MessageModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    final timestamp = data['timestamp'];
    return MessageModel(
      id: doc.id,
      senderId: (data['senderId'] ?? '') as String,
      receiverId: (data['receiverId'] ?? '') as String,
      text: (data['text'] ?? data['message'] ?? '') as String,
      timestamp: timestamp is Timestamp ? timestamp.toDate() : DateTime.now(),
      isEdited: (data['isEdited'] ?? false) as bool,
      readBy: List<String>.from(data['readBy'] ?? const <String>[]),
    );
  }
}
