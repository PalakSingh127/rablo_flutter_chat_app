import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthStatusRequested extends AuthEvent {
  const AuthStatusRequested();
}

class SignInRequested extends AuthEvent {
  const SignInRequested({required this.email, required this.password});

  final String email;
  final String password;

  @override
  List<Object?> get props => [email, password];
}

class SignUpRequested extends AuthEvent {
  const SignUpRequested({
    required this.name,
    required this.mobileNumber,
    required this.email,
    required this.password,
  });

  final String name;
  final String mobileNumber;
  final String email;
  final String password;

  @override
  List<Object?> get props => [name, mobileNumber, email, password];
}

class SignOutRequested extends AuthEvent {
  const SignOutRequested();
}
