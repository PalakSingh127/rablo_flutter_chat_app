import '../../../../core/error/failures.dart';
import '../entities/message_entity.dart';
import '../repositories/chat_repository.dart';

class GetMessagesUseCase {
  const GetMessagesUseCase(this.repository);

  final ChatRepository repository;

  Stream<Result<List<MessageEntity>>> call({
    required String currentUserId,
    required String otherUserId,
  }) {
    return repository.watchMessages(
      currentUserId: currentUserId,
      otherUserId: otherUserId,
    );
  }
}
