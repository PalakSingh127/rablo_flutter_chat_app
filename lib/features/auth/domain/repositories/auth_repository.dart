import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/error/failures.dart';
import '../entities/user_entity.dart';

abstract class AuthRepository {
  Stream<User?> authStateChanges();

  Future<Result<UserEntity?>> getCurrentUser();

  Future<Result<UserEntity>> signIn({
    required String email,
    required String password,
  });

  Future<Result<UserEntity>> signUp({
    required String name,
    required String mobileNumber,
    required String email,
    required String password,
  });

  Future<Result<void>> signOut();
}
