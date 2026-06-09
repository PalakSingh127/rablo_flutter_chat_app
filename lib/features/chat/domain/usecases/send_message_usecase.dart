import '../../../../core/error/failures.dart';
import '../repositories/chat_repository.dart';

class SendMessageUseCase {
  const SendMessageUseCase(this.repository);

  final ChatRepository repository;

  Future<Result<void>> call({
    required String senderId,
    required String receiverId,
    required String text,
  }) {
    return repository.sendMessage(
      senderId: senderId,
      receiverId: receiverId,
      text: text,
    );
  }
}
