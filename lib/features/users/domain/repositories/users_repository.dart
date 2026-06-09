import '../../../../core/error/failures.dart';
import '../../../auth/domain/entities/user_entity.dart';

abstract class UsersRepository {
  Stream<Result<List<UserEntity>>> watchUsersExcept(String currentUserId);

  Stream<Result<Map<String, int>>> watchUnreadCounts(String currentUserId);
}
