import '../../../auth/domain/entities/user_entity.dart';

abstract class UsersRemoteDataSource {
  Stream<List<UserEntity>> watchUsersExcept(String currentUserId);

  Stream<Map<String, int>> watchUnreadCounts(String currentUserId);
}
