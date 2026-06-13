import 'package:equatable/equatable.dart';

enum ChatFileRole {
  user,
  assistant;

  bool get isUser => this == ChatFileRole.user;
  bool get isAssistent => this == ChatFileRole.assistant;
}

class ChatFileMessage extends Equatable {
  final ChatFileRole role;
  final String text;

  const ChatFileMessage({
    required this.role,
    required this.text,
  });

  @override
  List<Object?> get props => [
    role,
    text,
  ];
}
