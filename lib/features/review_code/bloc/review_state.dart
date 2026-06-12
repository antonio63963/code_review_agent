part of 'review_bloc.dart';

enum ReviewStatus {
  initial,
  readyProject,
  loadingModules,
  modulesSuccess,
  ollamaInprocess,
  loadingCross,
  fullSuccess,
  failure,
}

@immutable
class ReviewState extends Equatable {
  final ReviewStatus status;
  // Передаем файлы в стейт, чтобы UI мог построить дерево
  final List<File> scannedFiles;
  final String currentFileName;
  final int currentFileIndex;
  final Map<String, String> moduleReports;
  final String crossModuleReport;
  final Failure? failure;

  const ReviewState({
    this.status = ReviewStatus.initial,
    this.scannedFiles = const [], // По умолчанию пусто
    this.currentFileName = '',
    this.currentFileIndex = 0,
    this.moduleReports = const {},
    this.crossModuleReport = '',
    this.failure,
  });

  int get totalFiles => scannedFiles.length;

  ReviewState copyWith({
    ReviewStatus? status,
    List<File>? scannedFiles,
    String? currentFileName,
    int? currentFileIndex,
    int? totalFiles,
    Map<String, String>? moduleReports,
    String? crossModuleReport,
    Failure? failure,
  }) {
    return ReviewState(
      status: status ?? this.status,
      scannedFiles: scannedFiles ?? this.scannedFiles,
      currentFileName: currentFileName ?? this.currentFileName,
      currentFileIndex: currentFileIndex ?? this.currentFileIndex,
      moduleReports: moduleReports ?? this.moduleReports,
      crossModuleReport: crossModuleReport ?? this.crossModuleReport,
      failure: failure,
    );
  }

  @override
  List<Object?> get props => [
    status,
    scannedFiles, // Не забываем добавить в props для Equatable
    currentFileName,
    currentFileIndex,
    moduleReports,
    crossModuleReport,
    failure,
  ];
}
