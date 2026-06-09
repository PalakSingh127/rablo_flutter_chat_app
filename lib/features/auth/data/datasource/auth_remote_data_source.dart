import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/user_entity.dart';

abstract class AuthRemoteDataSource {
  Stream<User?> authStateChanges();

  User? getCurrentFirebaseUser();

  Future<UserEntity?> getCurrentUser();

  Future<UserEntity> signIn({required String email, required String password});

  Future<UserEntity> signUp({
    required String name,
    required String mobileNumber,
    required String email,
    required String password,
  });

  Future<void> signOut();
}
