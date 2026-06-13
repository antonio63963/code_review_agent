part of 'review_bloc.dart';

enum ReviewStatus {
  initial,
  ollamaInprocess, // Процесс генерации отчетов в Ollama
  modulesSuccess, // Отчеты по всем выбранным модулям готовы
  failure;

  bool get isOllamaInprocess => this == ReviewStatus.ollamaInprocess;
}

class ReviewState extends Equatable {
  final ReviewStatus status;
  final List<FileReviewReport> moduleReports;
  final Failure? failure;

  // Индикаторы прогресса для UI
  final String currentFileName;
  final int currentFileIndex;
  final int totalFiles;

  const ReviewState({
    this.status = ReviewStatus.initial,
    this.moduleReports = const [],
    this.failure,
    this.currentFileName = '',
    this.currentFileIndex = 0,
    this.totalFiles = 0,
  });

  ReviewState copyWith({
    ReviewStatus? status,
    List<FileReviewReport>? moduleReports,
    Failure? failure,
    String? currentFileName,
    int? currentFileIndex,
    int? totalFiles,
  }) {
    return ReviewState(
      status: status ?? this.status,
      moduleReports: moduleReports ?? this.moduleReports,
      failure: failure,
      currentFileName: currentFileName ?? this.currentFileName,
      currentFileIndex: currentFileIndex ?? this.currentFileIndex,
      totalFiles: totalFiles ?? this.totalFiles,
    );
  }

  @override
  List<Object?> get props => [
    status,
    moduleReports,
    failure,
    currentFileName,
    currentFileIndex,
    totalFiles,
  ];
}
