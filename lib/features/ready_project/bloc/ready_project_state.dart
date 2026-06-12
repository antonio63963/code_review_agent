part of 'ready_project_bloc.dart';

enum ReviewStatus {
  initial,        // Приложение открылось, ждем дропа
  readyProject,   // Папка отсканирована, файлы показаны юзеру, ждем аппрува
  loadingModules, // Запущен первый проход, Ollama молотит файлы по очереди
  modulesSuccess, // Первый проход завершен, отчеты готовы
  failure,        // Что-то пошло не так
}

sealed class ReadyProjectState extends Equatable {
  const ReadyProjectState();
  
  @override
  List<Object> get props => [];
}

final class ReadyProjectInitial extends ReadyProjectState {}
