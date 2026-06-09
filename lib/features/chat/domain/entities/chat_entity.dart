import 'package:equatable/equatable.dart';

class ChatEntity extends Equatable {
  const ChatEntity({required this.id, required this.participants});

  final String id;
  final List<String> participants;

  @override
  List<Object?> get props => [id, participants];
}
