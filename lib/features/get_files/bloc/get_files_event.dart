part of 'get_files_bloc.dart';

sealed class GetFilesEvent extends Equatable {
  const GetFilesEvent();

  @override
  List<Object> get props => [];
}

/// Событие для подготовки проекта и сканирования папки
class PrepareProject extends GetFilesEvent {
  final String path;
  const PrepareProject(this.path);
}

/// Событие для переключения состояния чекбокса (файл или папка)
class ToggleFileSelection extends GetFilesEvent {
  final String path;
  const ToggleFileSelection(this.path);
}

/// Событие "Выбрать все" или "Снять выделение"
class ToggleAllFiles extends GetFilesEvent {
  final bool selectAll;
  const ToggleAllFiles(this.selectAll);
}
