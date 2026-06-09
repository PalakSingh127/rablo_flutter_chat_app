import '../../../../core/error/failures.dart';
import '../repositories/chat_repository.dart';

class DeleteMessageUseCase {
  const DeleteMessageUseCase(this.repository);

  final ChatRepository repository;

  Future<Result<void>> call({
    required String currentUserId,
    required String otherUserId,
    required String messageId,
  }) {
    return repository.deleteMessage(
      currentUserId: currentUserId,
      otherUserId: otherUserId,
      messageId: messageId,
    );
  }
}
