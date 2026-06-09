import 'package:equatable/equatable.dart';

import '../../../domain/entities/message_entity.dart';

abstract class ChatEvent extends Equatable {
  const ChatEvent();

  @override
  List<Object?> get props => [];
}

class MessagesRequested extends ChatEvent {
  const MessagesRequested({
    required this.currentUserId,
    required this.otherUserId,
  });

  final String currentUserId;
  final String otherUserId;

  @override
  List<Object?> get props => [currentUserId, otherUserId];
}

class MessageSendRequested extends ChatEvent {
  const MessageSendRequested({
    required this.senderId,
    required this.receiverId,
    required this.text,
  });

  final String senderId;
  final String receiverId;
  final String text;

  @override
  List<Object?> get props => [senderId, receiverId, text];
}

class MessageUpdateRequested extends ChatEvent {
  const MessageUpdateRequested({
    required this.currentUserId,
    required this.otherUserId,
    required this.messageId,
    required this.text,
  });

  final String currentUserId;
  final String otherUserId;
  final String messageId;
  final String text;

  @override
  List<Object?> get props => [currentUserId, otherUserId, messageId, text];
}

class MessageDeleteRequested extends ChatEvent {
  const MessageDeleteRequested({
    required this.currentUserId,
    required this.otherUserId,
    required this.messageId,
  });

  final String currentUserId;
  final String otherUserId;
  final String messageId;

  @override
  List<Object?> get props => [currentUserId, otherUserId, messageId];
}

class MessagesReadRequested extends ChatEvent {
  const MessagesReadRequested({
    required this.currentUserId,
    required this.otherUserId,
  });

  final String currentUserId;
  final String otherUserId;

  @override
  List<Object?> get props => [currentUserId, otherUserId];
}

class MessagesUpdated extends ChatEvent {
  const MessagesUpdated({required this.messages, required this.requestId});

  final List<MessageEntity> messages;
  final int requestId;

  @override
  List<Object?> get props => [messages, requestId];
}

class MessagesFailed extends ChatEvent {
  const MessagesFailed({required this.message, required this.requestId});

  final String message;
  final int requestId;

  @override
  List<Object?> get props => [message, requestId];
}
