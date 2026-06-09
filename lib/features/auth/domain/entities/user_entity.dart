import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  const UserEntity({
    required this.uid,
    required this.name,
    required this.mobileNumber,
    required this.email,
    required this.createdAt,
  });

  final String uid;
  final String name;
  final String mobileNumber;
  final String email;
  final DateTime createdAt;

  @override
  List<Object?> get props => [uid, name, mobileNumber, email, createdAt];
}
