import 'package:equatable/equatable.dart';

import '../../../../auth/domain/entities/user_entity.dart';

abstract class UsersEvent extends Equatable {
  const UsersEvent();

  @override
  List<Object?> get props => [];
}

class UsersRequested extends UsersEvent {
  const UsersRequested(this.currentUserId);

  final String currentUserId;

  @override
  List<Object?> get props => [currentUserId];
}

class UsersSearchChanged extends UsersEvent {
  const UsersSearchChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

class UsersUpdated extends UsersEvent {
  const UsersUpdated(this.users);

  final List<UserEntity> users;

  @override
  List<Object?> get props => [users];
}

class UserUnreadCountsUpdated extends UsersEvent {
  const UserUnreadCountsUpdated(this.unreadCounts);

  final Map<String, int> unreadCounts;

  @override
  List<Object?> get props => [unreadCounts];
}

class UsersFailed extends UsersEvent {
  const UsersFailed(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
