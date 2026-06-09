import '../../../../core/error/failures.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../repositories/users_repository.dart';

class GetUsersUseCase {
  const GetUsersUseCase(this.repository);

  final UsersRepository repository;

  Stream<Result<List<UserEntity>>> call(String currentUserId) {
    return repository.watchUsersExcept(currentUserId);
  }
}
