import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/empty_view.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../domain/entities/message_entity.dart';
import '../bloc/bloc/chat_bloc.dart';
import '../bloc/event/chat_event.dart';
import '../bloc/state/chat_state.dart';
import '../widgets/chat_bubble.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    required this.currentUserId,
    required this.otherUser,
  });

  final String currentUserId;
  final UserEntity otherUser;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    context.read<ChatBloc>().add(
      MessagesRequested(
        currentUserId: widget.currentUserId,
        otherUserId: widget.otherUser.uid,
      ),
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ChatBloc, ChatState>(
      listener: (context, state) {
        if (state is ChatError) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        }
        if (state is ChatLoaded) {
          WidgetsBinding.instance.addPostFrameCallback(
            (_) => _scrollToBottom(),
          );
          final hasUnreadMessages = state.messages.any(
            (message) =>
                message.senderId == widget.otherUser.uid &&
                !message.readBy.contains(widget.currentUserId),
          );
          if (hasUnreadMessages) {
            context.read<ChatBloc>().add(
              MessagesReadRequested(
                currentUserId: widget.currentUserId,
                otherUserId: widget.otherUser.uid,
              ),
            );
          }
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.otherUser.name.isEmpty
                ? widget.otherUser.email
                : widget.otherUser.name,
          ),
        ),
        body: Column(
          children: [
            Expanded(
              child: BlocBuilder<ChatBloc, ChatState>(
                builder: (context, state) {
                  if (state is ChatLoading || state is ChatInitial) {
                    return const LoadingView();
                  }
                  if (state is ChatError) {
                    return _RefreshableChatView(
                      onRefresh: _refreshMessages,
                      child: ErrorView(
                        message: state.message,
                        onRetry: () => context.read<ChatBloc>().add(
                          MessagesRequested(
                            currentUserId: widget.currentUserId,
                            otherUserId: widget.otherUser.uid,
                          ),
                        ),
                      ),
                    );
                  }
                  if (state is ChatLoaded) {
                    if (state.messages.isEmpty) {
                      return _RefreshableChatView(
                        onRefresh: _refreshMessages,
                        child: const EmptyView(
                          title: 'No messages yet',
                          message: 'Send the first message to start the chat.',
                        ),
                      );
                    }
                    return RefreshIndicator(
                      onRefresh: _refreshMessages,
                      child: ListView.builder(
                        controller: _scrollController,
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(16),
                        itemCount: state.messages.length,
                        itemBuilder: (context, index) {
                          final message = state.messages[index];
                          return ChatBubble(
                            message: message,
                            isMine: message.senderId == widget.currentUserId,
                            onEdit: () => _showEditDialog(message),
                            onDelete: () => _deleteMessage(message),
                          );
                        },
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _messageController,
                        minLines: 1,
                        maxLines: 4,
                        textInputAction: TextInputAction.newline,
                        decoration: const InputDecoration(hintText: 'Message'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      tooltip: 'Send',
                      onPressed: _sendMessage,
                      icon: const Icon(Icons.send),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;
    context.read<ChatBloc>().add(
      MessageSendRequested(
        senderId: widget.currentUserId,
        receiverId: widget.otherUser.uid,
        text: text,
      ),
    );
    _messageController.clear();
  }

  Future<void> _refreshMessages() async {
    context.read<ChatBloc>().add(
      MessagesRequested(
        currentUserId: widget.currentUserId,
        otherUserId: widget.otherUser.uid,
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 300));
  }

  Future<void> _showEditDialog(MessageEntity message) async {
    final controller = TextEditingController(text: message.text);
    final updatedText = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit message'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: null,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (updatedText == null || updatedText.trim() == message.text) return;
    if (!mounted) return;
    context.read<ChatBloc>().add(
      MessageUpdateRequested(
        currentUserId: widget.currentUserId,
        otherUserId: widget.otherUser.uid,
        messageId: message.id,
        text: updatedText,
      ),
    );
  }

  void _deleteMessage(MessageEntity message) {
    context.read<ChatBloc>().add(
      MessageDeleteRequested(
        currentUserId: widget.currentUserId,
        otherUserId: widget.otherUser.uid,
        messageId: message.id,
      ),
    );
  }

  void _scrollToBottom() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      _scrollController.position.maxScrollExtent,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }
}

class _RefreshableChatView extends StatelessWidget {
  const _RefreshableChatView({required this.onRefresh, required this.child});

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
