import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:code_review_agent/core/alerts_and_modals/models/failure.dart';
import 'package:code_review_agent/data/services/ollama_service/models/file_review_report.dart';
import 'package:code_review_agent/data/services/ollama_service/ollama_agent_service.dart';
import 'package:code_review_agent/features/file_chat/bloc/file_chat_bloc.dart';
import 'package:code_review_agent/data/services/ollama_service/prompts/module_level_prompt.dart';
import 'package:code_review_agent/features/review_code/repositories/review_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

part 'review_event.dart';
part 'review_state.dart';

class ReviewBloc extends Bloc<ReviewEvent, ReviewState> {
  final OllamaAgentService _ollamaAgentService;
  final FileChatBloc _fileChatBloc;

  ReviewBloc({
    required OllamaAgentService ollamaAgentService,
    required FileChatBloc fileChatBloc,
  }) : _ollamaAgentService = ollamaAgentService,
       _fileChatBloc = fileChatBloc,
       super(const ReviewState()) {
    on<ScanModuleLevel>(_onScanModuleLevel);
  }

  Future<void> _onScanModuleLevel(
    ScanModuleLevel event,
    Emitter<ReviewState> emit,
  ) async {
    print('REVIEW BLOC SELECTED: ${event.filesToAnalyze}');
    if (event.filesToAnalyze.isEmpty) {
      emit(
        state.copyWith(
          status: ReviewStatus.failure,
          failure: Failure(message: "Не выбрано ни одного файла для анализа!"),
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: ReviewStatus.ollamaInprocess,
        totalFiles: event.filesToAnalyze.length,
      ),
    );

    try {
      await _ollamaAgentService.runFirstPassReview(
        files: event.filesToAnalyze,
        systemPrompt: moduleLevelPrompt,
        onProgress: (String fileName, int currentIndex) {
          emit(
            state.copyWith(
              currentFileName: fileName,
              currentFileIndex: currentIndex,
            ),
          );
        },
        onReport: (FileReviewReport newReport, bool isLast) {
          // 🔥 Ловим каждый готовый отчет прямо "горяченьким" из Ollama!
          final List<FileReviewReport> updatedList = [
            ...state.moduleReports,
            newReport,
          ];

          // Делаем emit промежуточного состояния, UI тут же перерисуется!
          emit(
            state.copyWith(
              moduleReports: updatedList,
              status: isLast
                  ? ReviewStatus.modulesSuccess
                  : ReviewStatus.ollamaInprocess,
              // Мы можем одновременно держать статус ollamaInprocess (для прогресс-бара)
              // или уже частично переключаться на modulesSuccess для отображения готовых файлов
            ),
          );
          //передаю в чат по файлу репорт
          _fileChatBloc.add(AddReportToHistory(newReport));
        },
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: ReviewStatus.failure,
          failure: Failure(
            message: "Ошибка в ходе модульного анализа проекта $e",
          ),
        ),
      );
    }
  }
}
