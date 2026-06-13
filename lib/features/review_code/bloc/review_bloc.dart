import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:code_review_agent/core/alerts_and_modals/models/failure.dart';
import 'package:code_review_agent/data/services/ollama_service/models/file_review_report.dart';
import 'package:code_review_agent/data/services/ollama_service/ollama_agent_service.dart';
import 'package:code_review_agent/features/review_code/prompts/module_level_prompt.dart';
import 'package:code_review_agent/features/review_code/repositories/review_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

part 'review_event.dart';
part 'review_state.dart';

class ReviewBloc extends Bloc<ReviewEvent, ReviewState> {
  final OllamaAgentService _ollamaAgentService;

  ReviewBloc({required OllamaAgentService ollamaAgentService})
    : _ollamaAgentService = ollamaAgentService,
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
        onReport: (FileReviewReport newReport) {
          // 🔥 Ловим каждый готовый отчет прямо "горяченьким" из Ollama!
          final List<FileReviewReport> updatedList = [
            ...state.moduleReports,
            newReport,
          ];
          print('RESULT:::: ${newReport.toString()}');
          // Делаем emit промежуточного состояния, UI тут же перерисуется!
          emit(
            state.copyWith(
              moduleReports: updatedList,
              // Мы можем одновременно держать статус ollamaInprocess (для прогресс-бара)
              // или уже частично переключаться на modulesSuccess для отображения готовых файлов
            ),
          );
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

// class ReviewBloc extends Bloc<ReviewEvent, ReviewState> {
//   final ReviewRepository _reviewRepository;
//   final OllamaAgentService _ollamaAgentService;
//   final Map<String, List<String>> _dependencyGraph = {};

//   ReviewBloc({
//     required ReviewRepository reviewRepository,
//     required OllamaAgentService ollamaAgentService,
//   }) : _reviewRepository = reviewRepository,
//        _ollamaAgentService = ollamaAgentService,
//        super(ReviewState()) {
//     on<UserDropPathReview>(_onUserDropPath);
//     on<ScanModuleLevel>(_onScanModuleLevel);
//   }

//   Future<void> _onUserDropPath(
//     UserDropPathReview event,
//     Emitter<ReviewState> emit,
//   ) async {
//     // 1. Сбрасываем стейт в начальную загрузку, чистим старые отчеты
//     emit(
//       ReviewState().copyWith(
//         status: ReviewStatus.loadingModules,
//         scannedFiles: [],
//       ),
//     );

//     _dependencyGraph.clear();

//     final resultFiles = await _reviewRepository.handleDropedPath(event.path);
//     resultFiles.fold(
//       (files) {
//         emit(
//           state.copyWith(
//             scannedFiles: [...state.scannedFiles, ...files],
//             status: ReviewStatus.readyProject,
//           ),
//         );
//       },
//       (f) {
//         emit(
//           state.copyWith(
//             status: ReviewStatus.failure,
//             failure: f,
//           ),
//         );
//       },
//     );

//     if (state.scannedFiles.isEmpty) {
//       emit(
//         state.copyWith(
//           status: ReviewStatus.failure,
//           failure: Failure(
//             message:
//                 "В указанном пути нет поддерживаемых файлов кода (Dart, JS, TS, PHP)",
//           ),
//         ),
//       );
//       return;
//     }
//   }

//   Future<void> _onScanModuleLevel(
//     ScanModuleLevel event,
//     Emitter<ReviewState> emit,
//   ) async {
//     // Если список подготовленных файлов пуст, прерываем выполнение
//     if (state.scannedFiles.isEmpty) {
//       emit(
//         state.copyWith(
//           status: ReviewStatus.failure,
//           failure: Failure(
//             message:
//                 "Нет подготовленных файлов для сканирования. Сначала выберите папку.",
//           ),
//         ),
//       );
//       return;
//     }

//     // 1. Переводим статус в состояние "в процессе"
//     emit(
//       state.copyWith(
//         status: ReviewStatus.ollamaInprocess,
//         totalFiles: state.scannedFiles.length,
//       ),
//     );

//     try {


//       // 2. Вызываем метод нашего сервиса OllamaAgentService
//       final Map<String, String> reports = await _ollamaAgentService
//           .runFirstPassReview(
//             files: state.scannedFiles,
//             systemPrompt: moduleLevelPrompt,
//             // 🔥 Внедряем выбранный тобой в Canvas колбэк onProgress:
//             onProgress: (String fileName, int currentIndex) {
//               // На каждом новом файле сервис дергает этот колбэк,
//               // а мы мгновенно обновляем UI-индикаторы через emit()
//               emit(
//                 state.copyWith(
//                   currentFileName: fileName,
//        class ReviewBloc extends Bloc<ReviewEvent, ReviewState> {
//   final ReviewRepository _reviewRepository;
//   final OllamaAgentService _ollamaAgentService;
//   final Map<String, List<String>> _dependencyGraph = {};

//   ReviewBloc({
//     required ReviewRepository reviewRepository,
//     required OllamaAgentService ollamaAgentService,
//   }) : _reviewRepository = reviewRepository,
//        _ollamaAgentService = ollamaAgentService,
//        super(ReviewState()) {
//     on<UserDropPathReview>(_onUserDropPath);
//     on<ScanModuleLevel>(_onScanModuleLevel);
//   }

//   Future<void> _onUserDropPath(
//     UserDropPathReview event,
//     Emitter<ReviewState> emit,
//   ) async {
//     // 1. Сбрасываем стейт в начальную загрузку, чистим старые отчеты
//     emit(
//       ReviewState().copyWith(
//         status: ReviewStatus.loadingModules,
//         scannedFiles: [],
//       ),
//     );

//     _dependencyGraph.clear();

//     final resultFiles = await _reviewRepository.handleDropedPath(event.path);
//     resultFiles.fold(
//       (files) {
//         emit(
//           state.copyWith(
//             scannedFiles: [...state.scannedFiles, ...files],
//             status: ReviewStatus.readyProject,
//           ),
//         );
//       },
//       (f) {
//         emit(
//           state.copyWith(
//             status: ReviewStatus.failure,
//             failure: f,
//           ),
//         );
//       },
//     );

//     if (state.scannedFiles.isEmpty) {
//       emit(
//         state.copyWith(
//           status: ReviewStatus.failure,
//           failure: Failure(
//             message:
//                 "В указанном пути нет поддерживаемых файлов кода (Dart, JS, TS, PHP)",
//           ),
//         ),
//       );
//       return;
//     }
//   }

//   Future<void> _onScanModuleLevel(
//     ScanModuleLevel event,
//     Emitter<ReviewState> emit,
//   ) async {
//     // Если список подготовленных файлов пуст, прерываем выполнение
//     if (state.scannedFiles.isEmpty) {
//       emit(
//         state.copyWith(
//           status: ReviewStatus.failure,
//           failure: Failure(
//             message:
//                 "Нет подготовленных файлов для сканирования. Сначала выберите папку.",
//           ),
//         ),
//       );
//       return;
//     }

//     // 1. Переводим статус в состояние "в процессе"
//     emit(
//       state.copyWith(
//         status: ReviewStatus.ollamaInprocess,
//         totalFiles: state.scannedFiles.length,
//       ),
//     );

//     try {


//       // 2. Вызываем метод нашего сервиса OllamaAgentService
//       final Map<String, String> reports = await _ollamaAgentService
//           .runFirstPassReview(
//             files: state.scannedFiles,
//             systemPrompt: moduleLevelPrompt,
//             // 🔥 Внедряем выбранный тобой в Canvas колбэк onProgress:
//             onProgress: (String fileName, int currentIndex) {
//               // На каждом новом файле сервис дергает этот колбэк,
//               // а мы мгновенно обновляем UI-индикаторы через emit()
//               emit(
//                 state.copyWith(
//                   currentFileName: fileName,
//                   currentFileIndex: currentIndex,
//                 ),
//               );
//             },
//           );

//       // 3. Успешный финал первого прохода модульного ревью
//       emit(
//         state.copyWith(
//           status: ReviewStatus.modulesSuccess,
//           moduleReports: reports,
//         ),
//       );
//     } catch (e) {
//       // Обработка критической ошибки (например, если Ollama отключена)
//       emit(
//         state.copyWith(
//           status: ReviewStatus.failure,
//           failure: Failure(
//             message: "Ошибка в ходе модульного анализа проекта. $e",
//           ),
//         ),
//       );
//     }
//   }
// }
          //  currentFileIndex: currentIndex,
//                 ),
//               );
//             },
//           );

//       // 3. Успешный финал первого прохода модульного ревью
//       emit(
//         state.copyWith(
//           status: ReviewStatus.modulesSuccess,
//           moduleReports: reports,
//         ),
//       );
//     } catch (e) {
//       // Обработка критической ошибки (например, если Ollama отключена)
//       emit(
//         state.copyWith(
//           status: ReviewStatus.failure,
//           failure: Failure(
//             message: "Ошибка в ходе модульного анализа проекта. $e",
//           ),
//         ),
//       );
//     }
//   }
// }
