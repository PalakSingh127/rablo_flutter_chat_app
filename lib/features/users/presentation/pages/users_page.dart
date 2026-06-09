import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/empty_view.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/presentation/bloc/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/event/auth_event.dart';
import '../../../auth/presentation/bloc/state/auth_state.dart';
import '../../../chat/presentation/pages/chat_screen.dart';
import '../bloc/bloc/users_bloc.dart';
import '../bloc/event/users_event.dart';
import '../bloc/state/users_state.dart';

class UsersPage extends StatefulWidget {
  const UsersPage({super.key});

  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  String? _currentUserId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final authState = context.watch<AuthBloc>().state;
    if (authState is Authenticated && authState.user.uid != _currentUserId) {
      _currentUserId = authState.user.uid;
      context.read<UsersBloc>().add(UsersRequested(authState.user.uid));
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    if (authState is! Authenticated) {
      return const Scaffold(body: LoadingView());
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Users'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            onPressed: () =>
                context.read<AuthBloc>().add(const SignOutRequested()),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                labelText: 'Search users',
              ),
              onChanged: (value) =>
                  context.read<UsersBloc>().add(UsersSearchChanged(value)),
            ),
          ),
          Expanded(
            child: BlocBuilder<UsersBloc, UsersState>(
              builder: (context, state) {
                if (state is UsersLoading || state is UsersInitial) {
                  return const LoadingView();
                }
                if (state is UsersError) {
                  return _RefreshableUsersView(
                    onRefresh: () => _refreshUsers(authState.user.uid),
                    child: ErrorView(
                      message: state.message,
                      onRetry: () => context.read<UsersBloc>().add(
                        UsersRequested(authState.user.uid),
                      ),
                    ),
                  );
                }
                if (state is UsersLoaded) {
                  if (state.users.isEmpty) {
                    return _RefreshableUsersView(
                      onRefresh: () => _refreshUsers(authState.user.uid),
                      child: const EmptyView(
                        title: 'No users yet',
                        message: 'Create another account to start a chat.',
                      ),
                    );
                  }
                  if (state.filteredUsers.isEmpty) {
                    return _RefreshableUsersView(
                      onRefresh: () => _refreshUsers(authState.user.uid),
                      child: const EmptyView(
                        title: 'No matches',
                        message:
                            'Try a different name, email, or mobile number.',
                      ),
                    );
                  }
                  return RefreshIndicator(
                    onRefresh: () => _refreshUsers(authState.user.uid),
                    child: ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      itemCount: state.filteredUsers.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        return _UserTile(
                          user: state.filteredUsers[index],
                          currentUserId: authState.user.uid,
                          unreadCount:
                              state.unreadCounts[state
                                  .filteredUsers[index]
                                  .uid] ??
                              0,
                        );
                      },
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _refreshUsers(String currentUserId) async {
    context.read<UsersBloc>().add(UsersRequested(currentUserId));
    await Future<void>.delayed(const Duration(milliseconds: 300));
  }
}

class _RefreshableUsersView extends StatelessWidget {
  const _RefreshableUsersView({required this.onRefresh, required this.child});

  final RefreshCallback onRefresh;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: child,
            ),
          );
        },
      ),
    );
  }
}

class _UserTile extends StatelessWidget {
  const _UserTile({
    required this.user,
    required this.currentUserId,
    required this.unreadCount,
  });

  final UserEntity user;
  final String currentUserId;
  final int unreadCount;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        leading: CircleAvatar(
          child: Text(
            user.name.isEmpty ? '?' : user.name.characters.first.toUpperCase(),
          ),
        ),
        title: Text(user.name.isEmpty ? user.email : user.name),
        subtitle: Text(user.email),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (unreadCount > 0) ...[
              _UnreadBadge(count: unreadCount),
              const SizedBox(width: 8),
            ],
            const Icon(Icons.chevron_right),
          ],
        ),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) =>
                  ChatScreen(currentUserId: currentUserId, otherUser: user),
            ),
          );
        },
      ),
    );
  }
}

class _UnreadBadge extends StatelessWidget {
  const _UnreadBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      constraints: const BoxConstraints(minWidth: 22, minHeight: 22),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: colorScheme.primary,
        borderRadius: BorderRadius.circular(11),
      ),
      alignment: Alignment.center,
      child: Text(
        count > 99 ? '99+' : '$count',
        style: TextStyle(
          color: colorScheme.onPrimary,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
