import '../../../../core/error/error_handler.dart';
import '../../../../core/error/failures.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../data/datasource/auth_remote_data_source.dart';
import '../entities/user_entity.dart';
import 'auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this.remoteDataSource);

  final AuthRemoteDataSource remoteDataSource;

  @override
  Stream<User?> authStateChanges() => remoteDataSource.authStateChanges();

  @override
  Future<Result<UserEntity?>> getCurrentUser() async {
    try {
      return Right(await remoteDataSource.getCurrentUser());
    } catch (error) {
      return Left(mapExceptionToFailure(error));
    }
  }

  @override
  Future<Result<UserEntity>> signIn({
    required String email,
    required String password,
  }) async {
    try {
      return Right(
        await remoteDataSource.signIn(email: email, password: password),
      );
    } catch (error) {
      return Left(mapExceptionToFailure(error));
    }
  }

  @override
  Future<Result<UserEntity>> signUp({
    required String name,
    required String mobileNumber,
    required String email,
    required String password,
  }) async {
    try {
      return Right(
        await remoteDataSource.signUp(
          name: name,
          mobileNumber: mobileNumber,
          email: email,
          password: password,
        ),
      );
    } catch (error) {
      return Left(mapExceptionToFailure(error));
    }
  }

  @override
  Future<Result<void>> signOut() async {
    try {
      await remoteDataSource.signOut();
      return const Right(null);
    } catch (error) {
      return Left(mapExceptionToFailure(error));
    }
  }
}
