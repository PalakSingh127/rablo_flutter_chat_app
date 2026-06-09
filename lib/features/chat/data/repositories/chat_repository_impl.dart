import '../../../../core/error/error_handler.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/message_entity.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasource/chat_remote_data_source.dart';

class ChatRepositoryImpl implements ChatRepository {
  const ChatRepositoryImpl(this.remoteDataSource);

  final ChatRemoteDataSource remoteDataSource;

  @override
  Future<Result<void>> sendMessage({
    required String senderId,
    required String receiverId,
    required String text,
  }) async {
    try {
      await remoteDataSource.sendMessage(
        senderId: senderId,
        receiverId: receiverId,
        text: text,
      );
      return const Right(null);
    } catch (error) {
      return Left(mapExceptionToFailure(error));
    }
  }

  @override
  Stream<Result<List<MessageEntity>>> watchMessages({
    required String currentUserId,
    required String otherUserId,
  }) async* {
    try {
      await for (final messages in remoteDataSource.watchMessages(
        currentUserId: currentUserId,
        otherUserId: otherUserId,
      )) {
        yield Right(messages);
      }
    } catch (error) {
      yield Left(mapExceptionToFailure(error));
    }
  }

  @override
  Future<Result<void>> updateMessage({
    required String currentUserId,
    required String otherUserId,
    required String messageId,
    required String text,
  }) async {
    try {
      await remoteDataSource.updateMessage(
        currentUserId: currentUserId,
        otherUserId: otherUserId,
        messageId: messageId,
        text: text,
      );
      return const Right(null);
    } catch (error) {
      return Left(mapExceptionToFailure(error));
    }
  }

  @override
  Future<Result<void>> deleteMessage({
    required String currentUserId,
    required String otherUserId,
    required String messageId,
  }) async {
    try {
      await remoteDataSource.deleteMessage(
        currentUserId: currentUserId,
        otherUserId: otherUserId,
        messageId: messageId,
      );
      return const Right(null);
    } catch (error) {
      return Left(mapExceptionToFailure(error));
    }
  }

  @override
  Future<Result<void>> markMessagesAsRead({
    required String currentUserId,
    required String otherUserId,
  }) async {
    try {
      await remoteDataSource.markMessagesAsRead(
        currentUserId: currentUserId,
        otherUserId: otherUserId,
      );
      return const Right(null);
    } catch (error) {
      return Left(mapExceptionToFailure(error));
    }
  }
}
