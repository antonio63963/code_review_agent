import 'dart:convert';
import 'dart:io';
import 'package:code_review_agent/data/services/ollama_service/schemas/review_report_schema.dart';
import 'package:http/http.dart' as http;

import 'models/chat_message.dart';
import 'models/file_review_report.dart';

/// Сервис для работы с локальной Ollama API
class OllamaAgentService {
  final String modelName;
  final String ollamaApiUrl;

  OllamaAgentService({
    this.modelName = "qwen2.5-coder:7b",
    this.ollamaApiUrl = "http://127.0.0.1:11434/api/chat",
  });

  /// Выполняет первый последовательный проход анализа по списку файлов
  Future<void> runFirstPassReview({
    required List<File> files,
    required String systemPrompt,
    required void Function(String fileName, int currentIndex) onProgress,
    required void Function(FileReviewReport report) onReport,
  }) async {
    for (int i = 0; i < files.length; i++) {
      final File file = files[i];
      final String fileName = file.path.split('/').last;

      // Уведомляем UI о начале прогресса по конкретному файлу
      onProgress(fileName, i + 1);

      try {
        final String codeContent = await file.readAsString();

        final List<ChatMessage> messages = [
          ChatMessage(role: "system", content: systemPrompt),
          ChatMessage(
            role: "user",
            content:
                "Проанализируй файл ${file.path}. Вот его исходный код:\n\n$codeContent",
          ),
        ];

        // Отправляем запрос к локальной Ollama
        final String? responseContent = await _ollamaChat(messages);

        if (responseContent != null && responseContent.isNotEmpty) {
          // Парсим отчет и мгновенно отправляем его наружу в Блок
          onReport(FileReviewReport.fromJson(responseContent, file.path));
        } else {
          onReport(
            FileReviewReport.failure("Модель вернула пустой ответ.", file.path),
          );
        }
      } catch (e) {
        // Если один файл сломался, отправляем отчет-ошибку, не прерывая общую очередь
        onReport(FileReviewReport.failure("Критический сбой: $e", file.path));
      }
    }
  }

  /// Отправляет POST-запрос к API Ollama
  Future<String?> _ollamaChat(List<ChatMessage> messages) async {
    final response = await http.post(
      Uri.parse(ollamaApiUrl),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "model": modelName,
        "messages": messages.map((m) => m.toJson()).toList(),
        "format": OllamaReportSchemas.review,
        "stream": false,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception(
        "Ollama API Error (${response.statusCode}): ${response.body}",
      );
    }

    final Map<String, dynamic> data =
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    final Map<String, dynamic>? message =
        data["message"] as Map<String, dynamic>?;
    return message?["content"] as String?;
  }

  /// Безопасный парсер для извлечения JSON из текста ответа
  // Map<String, dynamic>? _extractJsonFromText(String? text) {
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
}
