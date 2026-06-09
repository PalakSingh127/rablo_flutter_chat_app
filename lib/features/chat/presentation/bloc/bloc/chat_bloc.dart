import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/usecases/delete_message_usecase.dart';
import '../../../domain/usecases/get_messages_usecase.dart';
import '../../../domain/usecases/mark_messages_read_usecase.dart';
import '../../../domain/usecases/send_message_usecase.dart';
import '../../../domain/usecases/update_message_usecase.dart';
import '../event/chat_event.dart';
import '../state/chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  ChatBloc({
    required SendMessageUseCase sendMessageUseCase,
    required GetMessagesUseCase getMessagesUseCase,
    required UpdateMessageUseCase updateMessageUseCase,
    required DeleteMessageUseCase deleteMessageUseCase,
    required MarkMessagesReadUseCase markMessagesReadUseCase,
  }) : _sendMessageUseCase = sendMessageUseCase,
       _getMessagesUseCase = getMessagesUseCase,
       _updateMessageUseCase = updateMessageUseCase,
       _deleteMessageUseCase = deleteMessageUseCase,
       _markMessagesReadUseCase = markMessagesReadUseCase,
       super(const ChatInitial()) {
    on<MessagesRequested>(_onMessagesRequested);
    on<MessagesUpdated>(_onMessagesUpdated);
    on<MessagesFailed>(_onMessagesFailed);
    on<MessageSendRequested>(_onMessageSendRequested);
    on<MessageUpdateRequested>(_onMessageUpdateRequested);
    on<MessageDeleteRequested>(_onMessageDeleteRequested);
    on<MessagesReadRequested>(_onMessagesReadRequested);
  }

  final SendMessageUseCase _sendMessageUseCase;
  final GetMessagesUseCase _getMessagesUseCase;
  final UpdateMessageUseCase _updateMessageUseCase;
  final DeleteMessageUseCase _deleteMessageUseCase;
  final MarkMessagesReadUseCase _markMessagesReadUseCase;
  StreamSubscription? _messagesSubscription;

  Future<void> _onMessagesRequested(
    MessagesRequested event,
    Emitter<ChatState> emit,
  ) async {
    emit(const ChatLoading());
    await _messagesSubscription?.cancel();
    _messagesSubscription =
        _getMessagesUseCase(
          currentUserId: event.currentUserId,
          otherUserId: event.otherUserId,
        ).listen((result) {
          result.fold(
            (failure) => add(MessagesFailed(failure.message)),
            (messages) => add(MessagesUpdated(messages)),
          );
        });
  }

  void _onMessagesUpdated(MessagesUpdated event, Emitter<ChatState> emit) {
    emit(ChatLoaded(messages: event.messages));
  }

  void _onMessagesFailed(MessagesFailed event, Emitter<ChatState> emit) {
    emit(ChatError(event.message));
  }

  Future<void> _onMessageSendRequested(
    MessageSendRequested event,
    Emitter<ChatState> emit,
  ) async {
    final currentState = state;
    if (event.text.trim().isEmpty) return;
    if (currentState is ChatLoaded) {
      emit(currentState.copyWith(isSending: true));
    }
    final result = await _sendMessageUseCase(
      senderId: event.senderId,
      receiverId: event.receiverId,
      text: event.text.trim(),
    );
    result.fold((failure) => emit(ChatError(failure.message)), (_) {
      if (state is ChatLoaded) {
        emit((state as ChatLoaded).copyWith(isSending: false));
      }
    });
  }

  Future<void> _onMessageUpdateRequested(
    MessageUpdateRequested event,
    Emitter<ChatState> emit,
  ) async {
    if (event.text.trim().isEmpty) return;
    final result = await _updateMessageUseCase(
      currentUserId: event.currentUserId,
      otherUserId: event.otherUserId,
      messageId: event.messageId,
      text: event.text.trim(),
    );
    result.fold((failure) => emit(ChatError(failure.message)), (_) {});
  }

  Future<void> _onMessageDeleteRequested(
    MessageDeleteRequested event,
    Emitter<ChatState> emit,
  ) async {
    final result = await _deleteMessageUseCase(
      currentUserId: event.currentUserId,
      otherUserId: event.otherUserId,
      messageId: event.messageId,
    );
    result.fold((failure) => emit(ChatError(failure.message)), (_) {});
  }

  Future<void> _onMessagesReadRequested(
    MessagesReadRequested event,
    Emitter<ChatState> emit,
  ) async {
    final result = await _markMessagesReadUseCase(
      currentUserId: event.currentUserId,
      otherUserId: event.otherUserId,
    );
    result.fold((failure) => emit(ChatError(failure.message)), (_) {});
  }

  @override
  Future<void> close() async {
    await _messagesSubscription?.cancel();
    return super.close();
  }
}
