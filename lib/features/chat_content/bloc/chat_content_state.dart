part of 'chat_content_bloc.dart';

class ChatContentState extends Equatable {
  final String? reportDetail;
  const ChatContentState({this.reportDetail});

  @override
  List<Object?> get props => [reportDetail];
}
