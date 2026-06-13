part of 'chat_content_bloc.dart';

sealed class ChatContentEvent extends Equatable {
  const ChatContentEvent();

  @override
  List<Object> get props => [];
}

final class SetChatContent extends ChatContentEvent {
  final String reportDetail;

  const SetChatContent({required this.reportDetail});
}
