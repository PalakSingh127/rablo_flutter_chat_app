import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/firestore_collections.dart';
import '../models/message_model.dart';
import '../../domain/entities/message_entity.dart';
import 'chat_remote_data_source.dart';

class ChatRemoteDataSourceImpl implements ChatRemoteDataSource {
  const ChatRemoteDataSourceImpl(this.firestore);

  final FirebaseFirestore firestore;

  @override
  Future<void> sendMessage({
    required String senderId,
    required String receiverId,
    required String text,
  }) async {
    final chatId = buildChatId(senderId, receiverId);
    final chatRef = firestore
        .collection(FirestoreCollections.chats)
        .doc(chatId);

    await chatRef.set({
      'participants': [senderId, receiverId]..sort(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    await chatRef.collection(FirestoreCollections.messages).add({
      'senderId': senderId,
      'receiverId': receiverId,
      'text': text,
      'timestamp': FieldValue.serverTimestamp(),
      'isEdited': false,
      'readBy': [senderId],
    });
  }

  @override
  Stream<List<MessageEntity>> watchMessages({
    required String currentUserId,
    required String otherUserId,
  }) async* {
    final chatId = buildChatId(currentUserId, otherUserId);
    final chatRef = firestore
        .collection(FirestoreCollections.chats)
        .doc(chatId);

    await chatRef.set({
      'participants': [currentUserId, otherUserId]..sort(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    yield* chatRef
        .collection(FirestoreCollections.messages)
        .orderBy('timestamp')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.map(MessageModel.fromFirestore).toList(),
        );
  }

  @override
  Future<void> updateMessage({
    required String currentUserId,
    required String otherUserId,
    required String messageId,
    required String text,
  }) {
    return _messageRef(
      currentUserId,
      otherUserId,
      messageId,
    ).update({'text': text, 'isEdited': true});
  }

  @override
  Future<void> deleteMessage({
    required String currentUserId,
    required String otherUserId,
    required String messageId,
  }) {
    return _messageRef(currentUserId, otherUserId, messageId).delete();
  }

  @override
  Future<void> markMessagesAsRead({
    required String currentUserId,
    required String otherUserId,
  }) async {
    final chatId = buildChatId(currentUserId, otherUserId);
    final unreadMessages = await firestore
        .collection(FirestoreCollections.chats)
        .doc(chatId)
        .collection(FirestoreCollections.messages)
        .where('senderId', isEqualTo: otherUserId)
        .where('receiverId', isEqualTo: currentUserId)
        .get();

    final batch = firestore.batch();
    for (final message in unreadMessages.docs) {
      final readBy = List<String>.from(message.data()['readBy'] ?? const []);
      if (!readBy.contains(currentUserId)) {
        batch.update(message.reference, {
          'readBy': FieldValue.arrayUnion([currentUserId]),
        });
      }
    }
    await batch.commit();
  }

  DocumentReference<Map<String, dynamic>> _messageRef(
    String currentUserId,
    String otherUserId,
    String messageId,
  ) {
    return firestore
        .collection(FirestoreCollections.chats)
        .doc(buildChatId(currentUserId, otherUserId))
        .collection(FirestoreCollections.messages)
        .doc(messageId);
  }

  static String buildChatId(String user1, String user2) {
    final ids = [user1, user2]..sort();
    return ids.join('_');
  }
}
