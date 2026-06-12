import 'dart:convert';

class FileReviewReport {
  final String fileName; // Полный путь к файлу (например, 'lib/main.dart')
  final String basic;
  final List<String> problems;
  final String decision;
  final bool isSuccess;
  final String? errorMessage;

  const FileReviewReport({
    required this.fileName,
    required this.basic,
    required this.problems,
    required this.decision,
    this.isSuccess = true,
    this.errorMessage,
  });

  /// Геттер для получения только имени файла без папок (например, 'main.dart')
  String get shortName => fileName.split('/').last;

  /// Создает пустой/дефолтный отчет в случае критической ошибки
  factory FileReviewReport.failure(String message, String fileName) {
    return FileReviewReport(
      fileName: fileName,
      basic: "Ошибка при анализе файла",
      problems: [message],
      decision: "",
      isSuccess: false,
      errorMessage: message,
    );
  }

  /// Безопасная десериализация JSON-ответа от Ollama
  factory FileReviewReport.fromJson(String rawJson, String fileName) {
    try {
      final Map<String, dynamic> parsed =
          jsonDecode(rawJson) as Map<String, dynamic>;

      // Обрабатываем список проблем
      final List<String> parsedProblems = [];
      if (parsed['problems'] is List) {
        for (var item in (parsed['problems'] as List)) {
          parsedProblems.add(item.toString());
        }
      }

      // Безопасно вытаскиваем решение (с поддержкой обоих вариантов написания)
      final String parsedDecision =
          parsed['dessision'] as String? ?? parsed['decision'] as String? ?? '';

      return FileReviewReport(
        fileName: fileName,
        basic: parsed['basic'] as String? ?? 'Описание отсутствует.',
        problems: parsedProblems,
        decision: parsedDecision,
        isSuccess: true,
      );
    } catch (e) {
      // Если Ollama прислала битый JSON, возвращаем отчет с сырыми данными в описании
      return FileReviewReport(
        fileName: fileName,
        basic:
            "Не удалось распарсить структурированный JSON от модели. Вывод сырых данных:\n\n$rawJson",
        problems: const [],
        decision: "",
        isSuccess: false,
        errorMessage: e.toString(),
      );
    }
  }

  /// Сериализация отчета (полезно для локального хранения истории в JSON/базе)
  Map<String, dynamic> toJson() => {
    'fileName': fileName,
    'basic': basic,
    'problems': problems,
    'decision': decision,
    'isSuccess': isSuccess,
    'errorMessage': errorMessage,
  };
}
