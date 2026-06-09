import '../../../../core/error/failures.dart';
import '../repositories/chat_repository.dart';

class UpdateMessageUseCase {
  const UpdateMessageUseCase(this.repository);

  final ChatRepository repository;

  Future<Result<void>> call({
    required String currentUserId,
    required String otherUserId,
    required String messageId,
    required String text,
  }) {
    return repository.updateMessage(
      currentUserId: currentUserId,
      otherUserId: otherUserId,
      messageId: messageId,
      text: text,
    );
  }
}
