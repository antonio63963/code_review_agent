part of 'file_chat_bloc.dart';

sealed class FileChatEvent extends Equatable {
  const FileChatEvent();

  @override
  List<Object> get props => [];
}

// Вызывается через BlocListener, когда ReviewBloc закончил первый проход
final class InitializeChatsEvent extends FileChatEvent {
  final Map<String, String> initialReports;
  const InitializeChatsEvent(this.initialReports);
}

// Юзер кликнул на файл в дереве папок
final class SelectRoomEvent extends FileChatEvent {
  final String roomKey;
  const SelectRoomEvent(this.roomKey);
}

// Юзер отправил вопрос в текстовое поле снизу
final class SendQuestionEvent extends FileChatEvent {
  final String text;
  const SendQuestionEvent(this.text);
}

// Очистить всё при загрузке нового проекта
final class ResetChatsEvent extends FileChatEvent {}
