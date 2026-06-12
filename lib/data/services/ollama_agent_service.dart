import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

/// Модель сообщения для локального общения с ИИ
class ChatMessage {
  final String role;
  final String content;

  const ChatMessage({required this.role, required this.content});

  Map<String, dynamic> toJson() => {
        'role': role,
        'content': content,
      };
}

/// Сервис для работы с локальной Ollama API
class OllamaAgentService {
  final String modelName;
  final String ollamaApiUrl;

  OllamaAgentService({
    this.modelName = "qwen2.5-coder:7b",
    this.ollamaApiUrl = "http://127.0.0.1:11434/api/chat",
  });

  /// Выполняет первый последовательный проход анализа по списку файлов
  Future<Map<String, String>> runFirstPassReview({
    required List<File> files,
    required String systemPrompt,
    required void Function(String fileName, int currentIndex) onProgress,
  }) async {
    final Map<String, String> reports = {};

    for (int i = 0; i < files.length; i++) {
      final File file = files[i];
      final String fileName = file.path.split('/').last;

      // Уведомляем UI через колбэк о начале обработки нового файла
      onProgress(fileName, i + 1);

      try {
        final String codeContent = await file.readAsString();
        
        final List<ChatMessage> messages = [
          ChatMessage(role: "system", content: systemPrompt),
          ChatMessage(
            role: "user", 
            content: "Проанализируй файл ${file.path}. Вот его исходный код:\n\n$codeContent",
          ),
        ];

        // Отправляем запрос к локальной Ollama
        final String? responseContent = await _ollamaChat(messages);

        if (responseContent != null) {
          // Проверяем, не вернула ли модель JSON-команду вместо обычного текста
          final Map<String, dynamic>? extracted = _extractJsonFromText(responseContent);
          if (extracted != null && extracted["arguments"] != null) {
            final Map<String, dynamic> args = extracted["arguments"] is String
                ? jsonDecode(extracted["arguments"] as String) as Map<String, dynamic>
                : Map<String, dynamic>.from(extracted["arguments"] as Map);
            
            reports[file.path] = args["content"] as String? ?? responseContent;
            continue;
          }
        }

        reports[file.path] = responseContent ?? "Модель вернула пустой ответ.";

      } catch (e) {
        // Записываем ошибку в отчет конкретного файла, чтобы не ломать весь процесс
        reports[file.path] = "⚠️ Не удалось проанализировать файл: $e";
      }
    }

    return reports;
  }

  /// Отправляет POST-запрос к API Ollama
  Future<String?> _ollamaChat(List<ChatMessage> messages) async {
    final response = await http.post(
      Uri.parse(ollamaApiUrl),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "model": modelName,
        "messages": messages.map((m) => m.toJson()).toList(),
        "stream": false,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception("Ollama API Error (${response.statusCode}): ${response.body}");
    }

    final Map<String, dynamic> data = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    final Map<String, dynamic>? message = data["message"] as Map<String, dynamic>?;
    return message?["content"] as String?;
  }

  /// Безопасный парсер для извлечения JSON из текста ответа
  Map<String, dynamic>? _extractJsonFromText(String? text) {
    if (text == null || text.isEmpty) return null;

    // 🔥 ИСПРАВЛЕНО: Безопасный паттерн для поиска ```json ... ``` блоков без конфликтов рендеринга
    final RegExp markdownRegex = RegExp(
      r'`{3}json\s*([\s\S]*?)\s*`{3}',
      caseSensitive: false,
    );
    
    final Match? match = markdownRegex.firstMatch(text);
    String potentialJson = '';

    if (match != null && match.group(1) != null) {
      potentialJson = match.group(1)!.trim();
    } else {
      // Фолбек: ищем границы по фигурным скобкам {}
      final int firstBrace = text.indexOf("{");
      final int lastBrace = text.lastIndexOf("}");
      if (firstBrace != -1 && lastBrace != -1 && lastBrace > firstBrace) {
        potentialJson = text.substring(firstBrace, lastBrace + 1).trim();
      }
    }

    if (potentialJson.isEmpty) return null;

    try {
      // Пробуем прямой парсинг валидного JSON
      return jsonDecode(potentialJson) as Map<String, dynamic>;
    } catch (_) {
      try {
        // Фолбек авто-закрытия кавычек и скобок при обрыве генерации Ollama
        String fixedJson = potentialJson;
        if (!fixedJson.endsWith('}')) {
          if (!fixedJson.endsWith('"') && fixedJson.contains('"')) {
            fixedJson += '"';
          }
          fixedJson += '}}';
        }
        return jsonDecode(fixedJson) as Map<String, dynamic>;
      } catch (_) {
        return null;
      }
    }
  }
}