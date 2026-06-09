import '../../../../core/error/failures.dart';
import '../repositories/users_repository.dart';

class GetUnreadCountsUseCase {
  const GetUnreadCountsUseCase(this.repository);

  final UsersRepository repository;

  Stream<Result<Map<String, int>>> call(String currentUserId) {
    return repository.watchUnreadCounts(currentUserId);
  }
}
