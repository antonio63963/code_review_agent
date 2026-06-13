import 'dart:io';

import 'package:code_review_agent/core/alerts_and_modals/models/failure.dart';
import 'package:code_review_agent/core/alerts_and_modals/models/result.dart';
import 'package:code_review_agent/data/services/fs_service.dart';
import 'package:code_review_agent/features/file_chat/bloc/file_chat_bloc.dart';
import 'package:code_review_agent/features/file_chat/models/chat_file_message.dart';
import 'package:path/path.dart' as p;

class ReviewRepository {
  final FileChatBloc _fileChatBloc;
  const ReviewRepository({required FileChatBloc fileChatBloc})
    : _fileChatBloc = fileChatBloc;

  Future<Result<List<File>>> handleDropedPath(String droppedPath) async {
    final PathType type = FsService.checkUserDropPathType(droppedPath);

    switch (type) {
      case PathType.file:
        print("🎯 Это одиночный файл. Добавляем в очередь.");
        
        _fileChatBloc.add(AddTextMessageToHistory(
            ChatFileMessage(
              role: ChatFileRole.assistant,
              text: "🎯 Это одиночный файл. Добавляем в очередь.",
            ),
          ),
        );

        final String ext = p.extension(droppedPath);
        if (allowedExtensions.contains(ext)) {
          return Result.success([File(droppedPath)]);
        }
        return Result.error(
          Failure(message: 'Расширение файла не поддерживается'),
        );

      case PathType.directory:
        print("📁 Это папка. Запускаем рекурсивное сканирование.");

         _fileChatBloc.add(AddTextMessageToHistory(
            ChatFileMessage(
              role: ChatFileRole.assistant,
              text: "📁 Это папка. Запускаем рекурсивное сканирование.",
            ),
          ),
        );
        
        try {
          final List<File> files = [];
          final Stream<FileSystemEntity> entities = Directory(
            droppedPath,
          ).list(recursive: true);

          await for (var entity in entities) {
            if (entity is! File) {
              // Игнорируем мусор и системные папки
              continue;
            }
            if (entity.path.contains('.git') ||
                entity.path.contains('node_modules')) {
              final String ext = p.extension(entity.path);
              if (allowedExtensions.contains(ext)) {
                files.add(entity);
              } else {
                continue;
              }
            } else {
              continue;
            }
          }
          return Result.success(files);
        } catch (e) {
          return Result.error(
            Failure(message: 'Не удалось прочитать директорию: $e'),
          );
        }

      case PathType.notFound:
        print("❌ Ошибка: Путь не существует или недоступен: $droppedPath");
        return Result.error(
          Failure(
            message:
                "❌ Ошибка: Путь не существует или недоступен: $droppedPath",
          ),
        );

      case PathType.unknown:
        print("⚠️ Неподдерживаемый тип объекта (например, ссылка или сокет).");
        return Result.error(
          Failure(
            message:
                "⚠️ Неподдерживаемый тип объекта (например, ссылка или сокет).",
          ),
        );
    }
  }

  List<String> extractDependencies(String code) {
    final List<String> dependencies = [];

    // 1. Создаем регулярное выражение (RegExp)
    final RegExp regExp = RegExp(r'''(import|require)\s+['"]([^'"]+)['"]''');

    // 2. Ищем все совпадения в тексте кода
    for (final Match match in regExp.allMatches(code)) {
      if (match.group(2) != null) {
        // 3. Добавляем чистый путь во внутренний список
        dependencies.add(match.group(2)!);
      }
    }
    return dependencies;
  }
}
