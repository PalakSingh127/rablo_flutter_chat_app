import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/error/failures.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class GetCurrentUserUseCase {
  const GetCurrentUserUseCase(this.repository);

  final AuthRepository repository;

  Stream<User?> authStateChanges() => repository.authStateChanges();

  Future<Result<UserEntity?>> call() => repository.getCurrentUser();
}
