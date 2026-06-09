import 'package:equatable/equatable.dart';

import '../../../../auth/domain/entities/user_entity.dart';

abstract class UsersState extends Equatable {
  const UsersState();

  @override
  List<Object?> get props => [];
}

class UsersInitial extends UsersState {
  const UsersInitial();
}

class UsersLoading extends UsersState {
  const UsersLoading();
}

class UsersLoaded extends UsersState {
  const UsersLoaded({
    required this.users,
    required this.filteredUsers,
    required this.query,
    required this.unreadCounts,
  });

  final List<UserEntity> users;
  final List<UserEntity> filteredUsers;
  final String query;
  final Map<String, int> unreadCounts;

  @override
  List<Object?> get props => [users, filteredUsers, query, unreadCounts];
}

class UsersError extends UsersState {
  const UsersError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
