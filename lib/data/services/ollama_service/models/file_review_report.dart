import 'dart:convert';
import 'package:path/path.dart' as p;

import 'package:code_review_agent/features/file_chat/models/chat_file_message.dart';

class FileReviewReport extends ChatFileMessage {
  final String fileName; // Полный путь к файлу (например, 'lib/main.dart')
  final String basic;
  final List<String> problems;
  final String decision;
  final bool isSuccess;
  final String? errorMessage;
  final int totalDurationSec;

  const FileReviewReport({
    required this.fileName,
    required this.basic,
    required this.problems,
    required this.decision,
    this.isSuccess = true,
    this.errorMessage,
    required this.totalDurationSec,
  }) : super(text: decision, role: ChatFileRole.assistant);

  /// Геттер для получения только имени файла без папок (например, 'main.dart')
  String get shortName => p.basename(fileName);

  /// Создает пустой/дефолтный отчет в случае критической ошибки
  factory FileReviewReport.failure(
    String message,
    String fileName,
    int totalDurationSec,
  ) {
    return FileReviewReport(
      fileName: fileName,
      basic: "Ошибка при анализе файла",
      problems: [message],
      decision: "",
      isSuccess: false,
      errorMessage: message,
      totalDurationSec: totalDurationSec,
    );
  }

  /// Безопасная десериализация JSON-ответа от Ollama
  /// Ультра-адаптивная десериализация JSON-ответа от Ollama.
  /// Умеет парсить как плоские структуры, так и любые варианты вложенности от локальных моделей.
  factory FileReviewReport.fromJson(
    String rawJson,
    String fileName,
    int totalDurationSec,
  ) {
    try {
      final Map<String, dynamic> parsed =
          jsonDecode(rawJson) as Map<String, dynamic>;

      Map<String, dynamic> targetMap = parsed;

      // 1. Избавляемся от внешней обертки 'response', если она есть
      if (parsed.containsKey('response') && parsed['response'] is Map) {
        targetMap = parsed['response'] as Map<String, dynamic>;
      }

      // 2. Проверяем, завернут ли ответ во вложенную структуру 'files' -> 'path' -> ...
      if (targetMap.containsKey('files') && targetMap['files'] is Map) {
        final Map<String, dynamic> filesMap =
            targetMap['files'] as Map<String, dynamic>;
        String? matchingKey;

        if (filesMap.containsKey(fileName)) {
          matchingKey = fileName;
        } else if (filesMap.isNotEmpty) {
          matchingKey = filesMap.keys.first;
        }

        if (matchingKey != null && filesMap[matchingKey] is Map) {
          targetMap = filesMap[matchingKey] as Map<String, dynamic>;
        }
      }

      // 3. Извлекаем общее описание (General Description)
      // Поддерживаем: 'basic', 'description', 'general_description', 'generalDescription'
      final String parsedBasic =
          targetMap['basic'] as String? ??
          targetMap['description'] as String? ??
          targetMap['general_description'] as String? ??
          targetMap['generalDescription'] as String? ??
          'Описание отсутствует.';

      // 4. Извлекаем проблемы и рекомендации (Problems & Recommendations)
      // Поддерживаем ключи: 'problems', 'problems_and_recommendations', 'problemsAndRecommendations'
      final List<String> parsedProblems = [];

      final dynamic rawProblems =
          targetMap['problems'] ??
          targetMap['problems_and_recommendations'] ??
          targetMap['problemsAndRecommendations'];

      if (rawProblems is List) {
        for (var item in rawProblems) {
          if (item is Map) {
            // Если пришел сложный объект проблемы
            // Поддерживаем ключи строк: 'line', 'line_number', 'lineNumber'
            final line =
                item['line'] ?? item['line_number'] ?? item['lineNumber'];

            // Поддерживаем тело проблемы: 'description', 'problem', 'desc'
            final problemText =
                item['problem'] ?? item['description'] ?? item['desc'] ?? '';

            // Поддерживаем рекомендацию: 'recommendation', 'rec'
            final recommendationText =
                item['recommendation'] ?? item['rec'] ?? '';

            final StringBuffer sb = StringBuffer();
            if (line != null) {
              sb.write("Строка №$line: ");
            }
            sb.write(problemText);

            if (recommendationText.toString().trim().isNotEmpty) {
              sb.write(" Рекомендация: $recommendationText");
            }

            parsedProblems.add(sb.toString().trim());
          } else {
            // Если пришла обычная строка
            parsedProblems.add(item.toString());
          }
        }
      }

      // 5. Извлекаем решение (Solution)
      // Поддерживаем: 'dessision' (твоя опечатка), 'decision' (исправленный), 'solution', 'code'
      final String parsedDecision =
          targetMap['dessision'] as String? ??
          targetMap['decision'] as String? ??
          targetMap['solution'] as String? ??
          targetMap['code'] as String? ??
          '';

      return FileReviewReport(
        fileName: fileName,
        basic: parsedBasic,
        problems: parsedProblems,
        decision: parsedDecision,
        isSuccess: true,
        totalDurationSec: totalDurationSec,
      );
    } catch (e) {
      // Экстренный фолбек при критической ошибке парсинга
      return FileReviewReport(
        fileName: fileName,
        basic:
            "Не удалось распарсить структурированный JSON от модели. Вывод сырых данных:\n\n$rawJson",
        problems: const [],
        decision: "",
        isSuccess: false,
        errorMessage: e.toString(),
        totalDurationSec: totalDurationSec,
      );
    }
  }

  // static Map<String, dynamic>? _extractJsonFromText(String? text) {
  //   if (text == null || text.isEmpty) return null;

  //   // 🔥 ИСПРАВЛЕНО: Безопасный паттерн для поиска ```json ... ``` блоков без конфликтов рендеринга
  //   final RegExp markdownRegex = RegExp(
  //     r'`{3}json\s*([\s\S]*?)\s*`{3}',
  //     caseSensitive: false,
  //   );

  //   final Match? match = markdownRegex.firstMatch(text);
  //   String potentialJson = '';

  //   if (match != null && match.group(1) != null) {
  //     potentialJson = match.group(1)!.trim();
  //   } else {
  //     // Фолбек: ищем границы по фигурным скобкам {}
  //     final int firstBrace = text.indexOf("{");
  //     final int lastBrace = text.lastIndexOf("}");
  //     if (firstBrace != -1 && lastBrace != -1 && lastBrace > firstBrace) {
  //       potentialJson = text.substring(firstBrace, lastBrace + 1).trim();
  //     }
  //   }

  //   if (potentialJson.isEmpty) return null;

  //   try {
  //     // Пробуем прямой парсинг валидного JSON
  //     return jsonDecode(potentialJson) as Map<String, dynamic>;
  //   } catch (_) {
  //     try {
  //       // Фолбек авто-закрытия кавычек и скобок при обрыве генерации Ollama
  //       String fixedJson = potentialJson;
  //       if (!fixedJson.endsWith('}')) {
  //         if (!fixedJson.endsWith('"') && fixedJson.contains('"')) {
  //           fixedJson += '"';
  //         }
  //         fixedJson += '}}';
  //       }
  //       return jsonDecode(fixedJson) as Map<String, dynamic>;
  //     } catch (_) {
  //       return null;
  //     }
  //   }
  // }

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
