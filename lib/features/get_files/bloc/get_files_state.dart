part of 'get_files_bloc.dart';

enum GetFilesStatus {
  initial,
  loading,
  success,
  failure,
}

class GetFilesState extends Equatable {
  final GetFilesStatus status;
  final List<File> scannedFiles;
  final Set<String> selectedPaths;
  final Failure? failure;

  const GetFilesState({
    this.status = GetFilesStatus.initial,
    this.scannedFiles = const [],
    this.selectedPaths = const {},
    this.failure,
  });
  List<File> get selectedFiles => selectedPaths.map((p) => File(p)).toList();
  
  GetFilesState copyWith({
    GetFilesStatus? status,
    List<File>? scannedFiles,
    Set<String>? selectedPaths,
    Failure? failure,
  }) {
    return GetFilesState(
      status: status ?? this.status,
      scannedFiles: scannedFiles ?? this.scannedFiles,
      selectedPaths: selectedPaths ?? this.selectedPaths,
      failure: failure,
    );
  }

  @override
  List<Object?> get props => [
    status,
    scannedFiles,
    selectedPaths,
    failure,
  ];
}
