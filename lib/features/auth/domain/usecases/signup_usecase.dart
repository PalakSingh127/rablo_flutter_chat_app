import '../../../../core/error/failures.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class SignUpUseCase {
  const SignUpUseCase(this.repository);

  final AuthRepository repository;

  Future<Result<UserEntity>> call({
    required String name,
    required String mobileNumber,
    required String email,
    required String password,
  }) {
    return repository.signUp(
      name: name,
      mobileNumber: mobileNumber,
      email: email,
      password: password,
    );
  }
}
