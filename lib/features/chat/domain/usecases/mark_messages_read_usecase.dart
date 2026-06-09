import '../../../../core/error/failures.dart';
import '../repositories/chat_repository.dart';

class MarkMessagesReadUseCase {
  const MarkMessagesReadUseCase(this.repository);

  final ChatRepository repository;

  Future<Result<void>> call({
    required String currentUserId,
    required String otherUserId,
  }) {
    return repository.markMessagesAsRead(
      currentUserId: currentUserId,
      otherUserId: otherUserId,
    );
  }
}
