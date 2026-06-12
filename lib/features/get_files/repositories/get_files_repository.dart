import 'dart:io';

import 'package:code_review_agent/core/alerts_and_modals/models/failure.dart';
import 'package:code_review_agent/core/alerts_and_modals/models/result.dart';
import 'package:code_review_agent/data/services/fs_service.dart';
import 'package:path/path.dart' as p;

class GetFilesRepository {
  Future<Result<List<File>>> handleDropedPath(String droppedPath) async {
    final PathType type = FsService.checkUserDropPathType(droppedPath);

    switch (type) {
      case PathType.file:
        print("🎯 Это одиночный файл. Добавляем в очередь.");
        // final String ext = '.${droppedPath.split('.').last}';
        final String ext = p.extension(droppedPath);
        if (allowedExtensions.contains(ext)) {
          return Result.success([File(droppedPath)]);
        }
        return Result.error(
          Failure(message: 'Расширение файла не поддерживается'),
        );

      case PathType.directory:
        print("📁 Это папка. Запускаем рекурсивное сканирование.");
        try {
          final List<File> files = [];
          final Stream<FileSystemEntity> entities = Directory(
            droppedPath,
          ).list(recursive: true);
          print('DIRECTORY ENTITIES: $entities');
          await for (var entity in entities) {
            print('ENTITY: ${entity.path}');
            if (entity is! File) {
              // Игнорируем мусор и системные папки
              continue;
            }
            if (entity.path.contains('.git') ||
                entity.path.contains('node_modules')) {
              continue;
            } else {
              final String ext = p.extension(entity.path);
              if (allowedExtensions.contains(ext)) {
                files.add(entity);
              }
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
}
