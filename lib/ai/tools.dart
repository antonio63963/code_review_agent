import 'dart:convert';
import 'dart:io';
import 'package:path/path.dart' as p; // Изменено для бесконфликтного импорта

// Задаем базовую директорию (аналог process.cwd())
final String safeDir = Directory.current.path;

/// Карта инструментов для вызова функций
final Map<String, Function(Map<String, dynamic>)> toolsMap = {
  // Инструмент для чтения файла
  'readFile': (Map<String, dynamic> args) {
    try {
      final String relativePath = args['relativePath'] as String;

      // Получаем путь к текущему исполняемому файлу (эквивалент __filename)
      final currentFile = Platform.script.toFilePath();

      // Получаем папку, в которой лежит этот файл (эквивалент __dirname)
      final dirname = Directory(currentFile).parent.path;
      final String fullPath = p.normalize(p.join(dirname, relativePath));
      final File file = File(fullPath);

      // Читаем контент как строку в кодировке UTF-8
      final String content = file.readAsStringSync();

      // Разбиваем на строки и нумеруем их
      final List<String> lines = content.split('\n');
      final String numberedContent = lines
          .asMap()
          .entries
          .map((entry) => '[Строка ${entry.key + 1}]: ${entry.value}')
          .join('\n');

      return jsonEncode({
        'success': true,
        'relativePath': relativePath,
        'content': numberedContent,
      });
    } catch (error) {
      return jsonEncode({'success': false, 'error': error.toString()});
    }
  },

  // Инструмент для записи отчетов или исправленного кода
  'writeFile': (Map<String, dynamic> args) {
    try {
      final String relativePath = args['relativePath'] as String;
      final String content = args['content'] as String;

      // Безопасный путь относительно safeDir
      final String safePath = p.normalize(
        p.join(
          safeDir,
          'app_refactoring_result',
          relativePath,
        ),
      );
      final File file = File(safePath);
      if (!file.existsSync()) {
        file.parent.createSync(recursive: true);
      }

      // Записываем контент в файл
      file.writeAsStringSync(content);

      return jsonEncode({
        'success': true,
        'message': 'Файл $relativePath успешно сохранен.',
      });
    } catch (err) {
      return jsonEncode({'error': 'Ошибка записи файла: ${err.toString()}'});
    }
  },
};

/// Описание инструментов для модели Ollama
final List<Map<String, dynamic>> toolsDefinitions = [
  {
    'type': 'function',
    'function': {
      'name': 'readFile',
      'description':
          'Читает содержимое текстового файла или файла с кодом по указанному пути.',
      'parameters': {
        'type': 'object',
        'properties': {
          'relativePath': {
            'type': 'string',
            'description':
                'Относительный путь к файлу (например: "./src/index.js")',
          },
        },
        'required': ['relativePath'],
      },
    },
  },
  {
    'type': 'function',
    'function': {
      'name': 'writeFile',
      'description':
          'Создает новый файл или перезаписывает существующий, сохраняя туда контент (отчеты, код).',
      'parameters': {
        'type': 'object',
        'properties': {
          'relativePath': {
            'type': 'string',
            'description': 'Относительный путь к файлу для сохранения.',
          },
          'content': {
            'type': 'string',
            'description': 'Текстовое содержимое файла.',
          },
        },
        'required': ['relativePath', 'content'],
      },
    },
  },
];
