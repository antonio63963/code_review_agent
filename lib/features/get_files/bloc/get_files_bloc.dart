import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:code_review_agent/core/alerts_and_modals/models/failure.dart';
import 'package:code_review_agent/features/get_files/repositories/get_files_repository.dart';
import 'package:equatable/equatable.dart';

part 'get_files_event.dart';
part 'get_files_state.dart';

class GetFilesBloc extends Bloc<GetFilesEvent, GetFilesState> {
  final GetFilesRepository _getFilesRepository;
  GetFilesBloc({
    required GetFilesRepository getFilesRepository,
  }) : _getFilesRepository = getFilesRepository,
       super(const GetFilesState()) {
    on<PrepareProject>(_onPrepareProject);
    on<ToggleFileSelection>(_onToggleFileSelection);
    on<ToggleAllFiles>(_onToggleAllFiles);
  }

  Future<void> _onPrepareProject(
    PrepareProject event,
    Emitter<GetFilesState> emit,
  ) async {
    emit(state.copyWith(status: GetFilesStatus.loading));

    final resultFiles = await _getFilesRepository.handleDropedPath(event.path);
    resultFiles.fold(
      (files) {
        final Set<String> initialSelected = files.map((f) => f.path).toSet();
        emit(
          state.copyWith(
            scannedFiles: [...state.scannedFiles, ...files],
            status: GetFilesStatus.success,
            selectedPaths: initialSelected,
          ),
        );
      },
      (f) {
        emit(
          state.copyWith(
            status: GetFilesStatus.failure,
            failure: f,
          ),
        );
      },
    );

    if (state.scannedFiles.isEmpty) {
      emit(
        state.copyWith(
          status: GetFilesStatus.failure,
          failure: Failure(
            message:
                "В указанном пути нет поддерживаемых файлов кода (Dart, JS, TS, PHP)",
          ),
        ),
      );
      return;
    }
  }

  void _onToggleFileSelection(
    ToggleFileSelection event,
    Emitter<GetFilesState> emit,
  ) {
    final Set<String> updated = Set<String>.from(state.selectedPaths);
    final String targetPath = event.path;

    // Проверяем, является ли путь реальным файлом
    final bool isRealFile = state.scannedFiles.any((f) => f.path == targetPath);

    if (isRealFile) {
      if (updated.contains(targetPath)) {
        updated.remove(targetPath);
      } else {
        updated.add(targetPath);
      }
    } else {
      // Переключаем всю папку и ее содержимое каскадно
      final List<String> nestedFiles = state.scannedFiles
          .map((f) => f.path)
          .where((path) => path.startsWith('$targetPath/'))
          .toList();

      final bool allNestedSelected = nestedFiles.every(
        (path) => updated.contains(path),
      );

      if (allNestedSelected) {
        for (var path in nestedFiles) {
          updated.remove(path);
        }
      } else {
        for (var path in nestedFiles) {
          updated.add(path);
        }
      }
    }

    emit(state.copyWith(selectedPaths: updated));
  }

  void _onToggleAllFiles(ToggleAllFiles event, Emitter<GetFilesState> emit) {
    if (event.selectAll) {
      final Set<String> allPaths = state.scannedFiles
          .map((f) => f.path)
          .toSet();
      emit(state.copyWith(selectedPaths: allPaths));
    } else {
      emit(state.copyWith(selectedPaths: const {}));
    }
  }
}
