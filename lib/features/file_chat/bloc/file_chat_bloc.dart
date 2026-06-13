import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:code_review_agent/core/alerts_and_modals/models/failure.dart';
import 'package:code_review_agent/data/services/ollama_service/models/file_review_report.dart';
import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../models/chat_file_message.dart';

part 'file_chat_event.dart';
part 'file_chat_state.dart';

class FileChatBloc extends Bloc<FileChatEvent, FileChatState> {
  FileChatBloc() : super(const FileChatState()) {
    on<AddReportToHistory>(_onAddReport);
    on<SelectRoomEvent>(_onSelectRoom);
    on<SendQuestionEvent>(_onSendQuestion);
    on<ResetChatsEvent>(_onResetChats);
    on<AddTextMessageToHistory>(_onAddTextMessage);
  }

  // 1. Инициализация комнат первичными отчетами Ollama
  void _onAddReport(
    AddReportToHistory event,
    Emitter<FileChatState> emit,
  ) {
    Map<String, List<ChatFileMessage>> rooms = state.rooms;

    if (rooms[event.report.fileName] != null) {
      rooms[event.report.fileName]!.add(event.report);
    } else {
      rooms = {
        ...state.rooms,
        event.report.fileName: [event.report],
      };
    }

    emit(
      state.copyWith(
        rooms: rooms,
        selectedRoomKey: state.selectedRoomKey ?? event.report.fileName,
      ),
    );
  }

  void _onAddTextMessage(
    AddTextMessageToHistory event,
    Emitter<FileChatState> emit,
  ) {
    print('TEZXT: ${event.message.toString()}');

    final room = state.rooms[state.selectedRoomKey];
    if (room == null) return;
    final mutableList = List<ChatFileMessage>.from(room)..add(event.message);
    print('MUTABLE: ${mutableList.toString()}');
    final updatedRooms = Map<String, List<ChatFileMessage>>.from(state.rooms)
      ..[state.selectedRoomKey] = mutableList;

    emit(
      state.copyWith(
        rooms: updatedRooms,
      ),
    );
  }

  // 2. Переключение темы/файла
  void _onSelectRoom(
    SelectRoomEvent event,
    Emitter<FileChatState> emit,
  ) {
    emit(state.copyWith(selectedRoomKey: event.roomKey));
  }

  // 3. Отправка сообщения в текущий контекст
  Future<void> _onSendQuestion(
    SendQuestionEvent event,
    Emitter<FileChatState> emit,
  ) async {
    final String activeRoom = state.selectedRoomKey!;
    if (event.text.trim().isEmpty || state.isGenerating) {
      return;
    }

    // Шаг A: Копируем историю текущей комнаты и добавляем сообщение юзера
    final List<ChatFileMessage> currentHistory = List.from(
      state.rooms[activeRoom] ?? [],
    );
    currentHistory.add(
      ChatFileMessage(role: ChatFileRole.user, text: event.text),
    );

    // Обновляем карту комнат в стейте, чтобы юзер мгновенно увидел свой вопрос на UI
    final Map<String, List<ChatFileMessage>> updatedRooms = Map.from(
      state.rooms,
    );
    updatedRooms[activeRoom] = currentHistory;

    emit(
      state.copyWith(
        rooms: updatedRooms,
        isGenerating: true,
      ),
    );

    try {
      // Шаг B: Собираем полный промпт для Олламы (Код файла + История диалога)
      final StringBuffer promptBuilder = StringBuffer();

      // Если это обычный файл (а не глобальный отчет), подмешиваем его свежий исходный код
      if (activeRoom != '__ARCHITECTURE__' && File(activeRoom).existsSync()) {
        final String fileCode = await File(activeRoom).readAsString();
        promptBuilder.writeln(
          "Контекст исходного кода файла ($activeRoom):\n```\n$fileCode\n```\n",
        );
      }

      promptBuilder.writeln(
        "История твоего обсуждения этого контекста с разработчиком:",
      );
      for (var msg in currentHistory) {
        final roleLabel = msg.role == ChatFileRole.user
            ? "Пользователь"
            : "ИИ-Ассистент (Ты)";
        promptBuilder.writeln("$roleLabel: ${msg.text}");
      }
      promptBuilder.writeln(
        "ИИ-Ассистент (Ты): Ответь на последнюю реплику пользователя строго на русском языке.",
      );

      // Шаг C: Запрос в Ollama
      final String aiResponse = await _callOllama(promptBuilder.toString());

      // Шаг D: Добавляем ответ ИИ в историю и пушим в UI
      final List<ChatFileMessage> finalHistory = List.from(currentHistory)
        ..add(ChatFileMessage(role: ChatFileRole.assistant, text: aiResponse));

      final Map<String, List<ChatFileMessage>> finalRooms = Map.from(
        state.rooms,
      );
      finalRooms[activeRoom] = finalHistory;

      emit(
        state.copyWith(
          rooms: finalRooms,
          isGenerating: false,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isGenerating: false,
          failure: Failure(message: "Не удалось получить ответ от Ollama: $e"),
        ),
      );
    }
  }

  // 4. Сброс чатов
  void _onResetChats(ResetChatsEvent event, Emitter<FileChatState> emit) {
    emit(const FileChatState());
  }

  // Заглушка вызова API
  Future<String> _callOllama(String prompt) async {
    await Future.delayed(const Duration(seconds: 2));
    return "Ответ на твой вопрос по коду от Qwen 2.5 Coder.";
  }
}
