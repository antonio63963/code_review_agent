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
    required void Function(FileReviewReport report, bool isLast) onReport,
  }) async {
    bool isLast;

    for (int i = 0; i < files.length; i++) {
      // ⏱️ Засекаем время старта агента через Stopwatch
      final Stopwatch stopwatch = Stopwatch()..start();

      isLast = (i + 1) == files.length;

      final File file = files[i];
      final String fileName = file.path.split('/').last;

      // Уведомляем UI о начале прогресса по конкретному файлу
      onProgress(fileName, i + 1);

      try {
        final String codeContent = await file.readAsString();
        print('FILE IS READY $fileName....');
        final List<ChatMessage> messages = [
          ChatMessage(role: "system", content: systemPrompt),
          ChatMessage(
            role: "user",
            content:
                "Проанализируй файл ${file.path}. Вот его исходный код:\n\n$codeContent",
          ),
        ];

        // Отправляем запрос к локальной Ollama
        final String? responseContent = await _ollamaChatMarkdown(messages);
        // final String? responseContent = await _ollamaChat(messages);
        print('RESPONSE RAW: $responseContent');
        // ⏱️ Считаем и выводим итоговое время работы в консоль ПОСЛЕ завершения цикла
        stopwatch.stop();
        final double totalDurationSec = stopwatch.elapsedMilliseconds / 1000.0;
        print(
          "\n⏱️ [System]: Общее время работы агента: ${totalDurationSec.toStringAsFixed(2)} сек.\n",
        );

        if (responseContent != null && responseContent.isNotEmpty) {
          // Парсим отчет и мгновенно отправляем его наружу в Блок
          // onReport(
          //   FileReviewReport.fromJson(
          //     responseContent,
          //     file.path,
          //     totalDurationSec.toInt(),
          //   ),
          //   isLast,
          // );
          onReport(
            FileReviewReport(
              fileName: fileName,
              basic: '',
              problems: [],
              decision: responseContent,
              totalDurationSec: totalDurationSec.toInt(),
            ),
            isLast,
          );
        } else {
          onReport(
            FileReviewReport.failure(
              "Модель вернула пустой ответ.",
              file.path,
              0,
            ),
            isLast,
          );
        }
      } catch (e) {
        // Если один файл сломался, отправляем отчет-ошибку, не прерывая общую очередь
        onReport(
          FileReviewReport.failure(
            "Критический сбой: $e",
            file.path,
            0,
          ),
          isLast,
        );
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
        // "options": {
        //   "temperature":
        //       0.0, // Убираем случайность для максимальной точности следования структуре
        // },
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

  //return markdown
  Future<String?> _ollamaChatMarkdown(List<ChatMessage> messages) async {
    final response = await http.post(
      Uri.parse(ollamaApiUrl),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "model": modelName,
        "messages": messages.map((m) => m.toJson()).toList(),
        
        // "format": OllamaReportSchemas.review,
        "options": {
          "temperature":
              0.2, // Убираем случайность для максимальной точности следования структуре
        },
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
}
