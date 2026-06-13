import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'chat_content_event.dart';
part 'chat_content_state.dart';

class ChatContentBloc extends Bloc<ChatContentEvent, ChatContentState> {
  ChatContentBloc() : super(ChatContentState()) {
    on<SetChatContent>(_onSetContent);
  }

  void _onSetContent(
    SetChatContent event,
    Emitter<ChatContentState> emit,
  ) {
    emit(ChatContentState(reportDetail: event.reportDetail));
  }
}
