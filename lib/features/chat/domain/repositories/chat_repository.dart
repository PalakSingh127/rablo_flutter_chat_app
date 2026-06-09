import '../../../../core/error/failures.dart';
import '../entities/message_entity.dart';

abstract class ChatRepository {
  Future<Result<void>> sendMessage({
    required String senderId,
    required String receiverId,
    required String text,
  });

  Stream<Result<List<MessageEntity>>> watchMessages({
    required String currentUserId,
    required String otherUserId,
  });

  Future<Result<void>> updateMessage({
    required String currentUserId,
    required String otherUserId,
    required String messageId,
    required String text,
  });

  Future<Result<void>> deleteMessage({
    required String currentUserId,
    required String otherUserId,
    required String messageId,
  });

  Future<Result<void>> markMessagesAsRead({
    required String currentUserId,
    required String otherUserId,
  });
}
