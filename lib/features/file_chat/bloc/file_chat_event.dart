part of 'file_chat_bloc.dart';

sealed class FileChatEvent extends Equatable {
  const FileChatEvent();

  @override
  List<Object> get props => [];
}

// Вызывается когда ReviewBloc закончил первый проход и имеет 1 файл завершенным
final class AddReportToHistory extends FileChatEvent {
  final FileReviewReport report;
  const AddReportToHistory(this.report);
}



final class AddTextMessageToHistory extends FileChatEvent {
  final ChatFileMessage message;
  const AddTextMessageToHistory(this.message);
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
