import 'dart:io';

const Set<String> allowedExtensions = {
  '.js', '.ts', '.jsx', '.tsx', // Node.js / React / TypeScript
  '.dart', // Flutter / Dart
  '.php', // PHP backend
  '.py', // Python (если нужно)
};

enum PathType { file, directory, notFound, unknown }

class FsService {
  /// Проверяет, что находится по указанному пути: файл, папка или ничего.
  static PathType checkUserDropPathType(String path) {
    if (path.isEmpty) return PathType.notFound;

    // Получаем тип сущности в файловой системе
    final FileSystemEntityType type = FileSystemEntity.typeSync(path);

    switch (type) {
      case FileSystemEntityType.file:
        return PathType.file;
      case FileSystemEntityType.directory:
        return PathType.directory;
      case FileSystemEntityType.notFound:
        return PathType.notFound;
      default:
        // На случай link (символических ссылок) или pipe/unix-sockets
        return PathType.unknown;
    }
  }
}
