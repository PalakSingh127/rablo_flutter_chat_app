import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../auth/domain/entities/user_entity.dart';
import '../../../domain/usecases/get_unread_counts_usecase.dart';
import '../../../domain/usecases/get_users_usecase.dart';
import '../event/users_event.dart';
import '../state/users_state.dart';

class UsersBloc extends Bloc<UsersEvent, UsersState> {
  UsersBloc({
    required GetUsersUseCase getUsersUseCase,
    required GetUnreadCountsUseCase getUnreadCountsUseCase,
  }) : _getUsersUseCase = getUsersUseCase,
       _getUnreadCountsUseCase = getUnreadCountsUseCase,
       super(const UsersInitial()) {
    on<UsersRequested>(_onUsersRequested);
    on<UsersSearchChanged>(_onUsersSearchChanged);
    on<UsersUpdated>(_onUsersUpdated);
    on<UserUnreadCountsUpdated>(_onUserUnreadCountsUpdated);
    on<UsersFailed>(_onUsersFailed);
  }

  final GetUsersUseCase _getUsersUseCase;
  final GetUnreadCountsUseCase _getUnreadCountsUseCase;
  StreamSubscription? _usersSubscription;
  StreamSubscription? _unreadCountsSubscription;
  List<UserEntity> _users = const [];
  Map<String, int> _unreadCounts = const {};
  String _query = '';

  Future<void> _onUsersRequested(
    UsersRequested event,
    Emitter<UsersState> emit,
  ) async {
    if (state is! UsersLoaded) {
      emit(const UsersLoading());
    }

    final previousUsersSubscription = _usersSubscription;
    final previousUnreadCountsSubscription = _unreadCountsSubscription;
    _usersSubscription = null;
    _unreadCountsSubscription = null;
    unawaited(previousUsersSubscription?.cancel() ?? Future<void>.value());
    unawaited(
      previousUnreadCountsSubscription?.cancel() ?? Future<void>.value(),
    );

    _usersSubscription = _getUsersUseCase(event.currentUserId).listen((result) {
      result.fold(
        (failure) => add(UsersFailed(failure.message)),
        (users) => add(UsersUpdated(users)),
      );
    }, onError: (Object error) => add(UsersFailed(error.toString())));
    _unreadCountsSubscription = _getUnreadCountsUseCase(event.currentUserId)
        .listen((result) {
          result.fold(
            (_) => add(const UserUnreadCountsUpdated({})),
            (counts) => add(UserUnreadCountsUpdated(counts)),
          );
        }, onError: (_) => add(const UserUnreadCountsUpdated({})));
  }

  void _onUsersSearchChanged(
    UsersSearchChanged event,
    Emitter<UsersState> emit,
  ) {
    _query = event.query;
    emit(_loadedState());
  }

  void _onUsersUpdated(UsersUpdated event, Emitter<UsersState> emit) {
    _users = event.users;
    emit(_loadedState());
  }

  void _onUserUnreadCountsUpdated(
    UserUnreadCountsUpdated event,
    Emitter<UsersState> emit,
  ) {
    _unreadCounts = event.unreadCounts;
    emit(_loadedState());
  }

  void _onUsersFailed(UsersFailed event, Emitter<UsersState> emit) {
    emit(UsersError(event.message));
  }

  UsersLoaded _loadedState() {
    final normalized = _query.trim().toLowerCase();
    final filtered = normalized.isEmpty
        ? _users
        : _users.where((user) {
            return user.name.toLowerCase().contains(normalized) ||
                user.email.toLowerCase().contains(normalized) ||
                user.mobileNumber.contains(normalized);
          }).toList();

    return UsersLoaded(
      users: _users,
      filteredUsers: filtered,
      query: _query,
      unreadCounts: _unreadCounts,
    );
  }

  @override
  Future<void> close() async {
    await _usersSubscription?.cancel();
    await _unreadCountsSubscription?.cancel();
    return super.close();
  }
}
