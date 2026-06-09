import '../../../../core/error/error_handler.dart';
import '../../../../core/error/failures.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../domain/repositories/users_repository.dart';
import '../datasources/users_remote_data_source.dart';

class UsersRepositoryImpl implements UsersRepository {
  const UsersRepositoryImpl(this.remoteDataSource);

  final UsersRemoteDataSource remoteDataSource;

  @override
  Stream<Result<List<UserEntity>>> watchUsersExcept(
    String currentUserId,
  ) async* {
    try {
      await for (final users in remoteDataSource.watchUsersExcept(
        currentUserId,
      )) {
        yield Right(users);
      }
    } catch (error) {
      yield Left(mapExceptionToFailure(error));
    }
  }

  @override
  Stream<Result<Map<String, int>>> watchUnreadCounts(
    String currentUserId,
  ) async* {
    try {
      await for (final counts in remoteDataSource.watchUnreadCounts(
        currentUserId,
      )) {
        yield Right(counts);
      }
    } catch (error) {
      yield Left(mapExceptionToFailure(error));
    }
  }
}
