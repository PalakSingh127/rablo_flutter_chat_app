import '../../domain/entities/message_entity.dart';

abstract class ChatRemoteDataSource {
  Future<void> sendMessage({
    required String senderId,
    required String receiverId,
    required String text,
  });

  Stream<List<MessageEntity>> watchMessages({
    required String currentUserId,
    required String otherUserId,
  });

  Future<void> updateMessage({
    required String currentUserId,
    required String otherUserId,
    required String messageId,
    required String text,
  });

  Future<void> deleteMessage({
    required String currentUserId,
    required String otherUserId,
    required String messageId,
  });

  Future<void> markMessagesAsRead({
    required String currentUserId,
    required String otherUserId,
  });
}
