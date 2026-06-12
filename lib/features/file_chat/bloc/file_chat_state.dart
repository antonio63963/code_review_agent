part of 'file_chat_bloc.dart';

@immutable
class FileChatState extends Equatable {
  // Уникальный ключ — полный путь к файлу (или константа '__ARCHITECTURE__')
  final Map<String, List<ChatMessage>> rooms;

  // Путь к файлу, который сейчас открыт на экране
  final String selectedRoomKey;

  // Флаг для индикатора загрузки, пока Ollama генерирует ответ в текущий чат
  final bool isGenerating;

  final Failure? failure;

  const FileChatState({
    this.rooms = const {},
    this.selectedRoomKey = '',
    this.isGenerating = false,
    this.failure,
  });

  // Вспомогательный геттер, чтобы UI мог легко получить сообщения активного чата
  List<ChatMessage> get activeMessages => rooms[selectedRoomKey] ?? const [];

  FileChatState copyWith({
    Map<String, List<ChatMessage>>? rooms,
    String? selectedRoomKey,
    bool? isGenerating,
    Failure? failure,
  }) {
    return FileChatState(
      rooms: rooms ?? this.rooms,
      selectedRoomKey: selectedRoomKey ?? this.selectedRoomKey,
      isGenerating: isGenerating ?? this.isGenerating,
      failure: failure ?? this.failure,
    );
  }

  @override
  List<Object?> get props => [
    rooms,
    selectedRoomKey,
    isGenerating,
    failure,
  ];
}
