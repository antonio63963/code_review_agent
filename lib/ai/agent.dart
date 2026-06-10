import 'dart:convert';
import 'package:http/http.dart' as http;

// Импортируем наши инструменты и системный промпт
import 'system_prompt.dart'; // Предполагается наличие переменной String systemPrompt
import 'tools.dart'; // Подтягивает toolsDefinitions и toolsMap из предыдущего шага

const String modelName = "qwen2.5-coder:7b";
const String ollamaApiUrl = "http://127.0.0.1:11434/api/chat";

/// Наш сетевой клиент для Ollama
Future<Map<String, dynamic>> ollamaChat(
  List<Map<String, dynamic>> messages,
  List<Map<String, dynamic>> tools,
) async {
  try {
    final response = await http.post(
      Uri.parse(ollamaApiUrl),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "model": modelName,
        "messages": messages,
        "tools": tools,
        "stream": false,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception(
        "Ollama API Error (${response.statusCode}): ${response.body}",
      );
    }

    final Map<String, dynamic> data = jsonDecode(
      utf8.decode(response.bodyBytes),
    );
    return data["message"] as Map<String, dynamic>;
  } catch (e) {
    rethrow;
  }
}

/// Вспомогательная функция для хирургического извлечения JSON из любого текста
Map<String, dynamic>? extractJsonFromText(String? text) {
  if (text == null || text.isEmpty) return null;

  // 1. Ищем маркдаун блок ```json ... ```
  final RegExp markdownRegex = RegExp(
    r'```json\s*([\s\S]*?)\s*```',
    caseSensitive: false,
  );
  final Match? match = markdownRegex.firstMatch(text);
  String potentialJson = '';

  if (match != null && match.group(1) != null) {
    potentialJson = match.group(1)!.trim();
  } else {
    // 2. Фолбек: ищем по границам фигурных скобок
    final int firstBrace = text.indexOf("{");
    final int lastBrace = text.lastIndexOf("}");
    if (firstBrace != -1 && lastBrace != -1 && lastBrace > firstBrace) {
      potentialJson = text.substring(firstBrace, lastBrace + 1).trim();
    }
  }

  if (potentialJson.isEmpty) return null;

  try {
    // Чистим сырые переносы строк внутри потенциального JSON, заменяя их на \n
    // Это лечит капризы jsonDecode в Dart
    final String sanitizedJson = potentialJson
        .replaceAll('\n', '\\n')
        .replaceAll('\r', '\\r');

    // Но так как replaceAll сломает структуру самого JSON (переносы между ключами тоже заэкранируются),
    // давай сначала попробуем починить только явные обрывы строк, либо подстрахуемся:
    return jsonDecode(sanitizedJson) as Map<String, dynamic>;
  } catch (_) {
    // Если упало — значит модель точно выдала битый/незавершенный JSON.
    // Давай попробуем «закрыть» его искусственно для экстренного спасения данных.
    try {
      String fixedJson = potentialJson;
      if (!fixedJson.endsWith('}')) {
        if (!fixedJson.endsWith('"') && fixedJson.contains('"'))
          fixedJson += '"';
        fixedJson += '}}'; // закрываем аргументы и сам вызов
      }
      return jsonDecode(fixedJson) as Map<String, dynamic>;
    } catch (_) {
      // Если и это не помогло, не падаем со StateError, а возвращаем null,
      // чтобы агент подумал, что это был обычный текст, и вывел его как финал.
      return null;
    }
  }
}

/// Основной цикл работы агента
Future<void> runAgent(String userPrompt) async {
  print("\n🚀 [User]: $userPrompt");

  // ⏱️ Засекаем время старта агента через Stopwatch
  final Stopwatch stopwatch = Stopwatch()..start();

  final List<Map<String, dynamic>> messages = [
    {"role": "system", "content": systemPrompt},
    {"role": "user", "content": userPrompt},
  ];

  bool processing = true;
  int steps = 0;
  const int maxSteps = 5;

  while (processing && steps < maxSteps) {
    steps++;
    print("\n🔄 --- [Шаг цикла #$steps] ---");

    try {
      final Map<String, dynamic> responseMessage = await ollamaChat(
        messages,
        toolsDefinitions,
      );
      messages.add(responseMessage);

      final String? content = responseMessage["content"] as String?;
      print(
        "📥 [Ollama Response]: Модель вернула текст (длина: ${content?.length ?? 0} симв.)",
      );
      print('++++TOOOLLLSS::: $responseMessage');
      // --- ПРОВЕРКА 1: Нативный вызов инструментов ---
      final List<dynamic>? toolCalls =
          responseMessage["tool_calls"] as List<dynamic>?;
      bool hasToolCalls = toolCalls != null && toolCalls.isNotEmpty;
      List<dynamic> toolsToExecute = hasToolCalls ? toolCalls : [];

      // --- ПРОВЕРКА 2: Хирургический Фолбек ---
      if (!hasToolCalls && content != null) {
        final Map<String, dynamic>? extracted = extractJsonFromText(content);
        if (extracted != null &&
            extracted["name"] != null &&
            extracted["arguments"] != null) {
          print(
            "⚠️ [System]: Нашли команду внутри текста! Парсим хирургически...",
          );
          toolsToExecute = [
            {"function": extracted},
          ];
          hasToolCalls = true;
        }
      }

      // --- ВЫПОЛНЕНИЕ ИНСТРУМЕНТОВ ---
      if (hasToolCalls) {
        for (final dynamic toolCall in toolsToExecute) {
          final Map<String, dynamic> functionData =
              toolCall["function"] as Map<String, dynamic>;
          final String name = functionData["name"] as String;

          // Параметры могут быть строкой (если из фолбека) или Map (если нативно от Ollama)
          Map<String, dynamic> args = {};
          if (functionData["arguments"] is String) {
            args =
                jsonDecode(functionData["arguments"] as String)
                    as Map<String, dynamic>;
          } else if (functionData["arguments"] is Map) {
            args = Map<String, dynamic>.from(functionData["arguments"] as Map);
          }

          print("🤖 [Agent]: Вызываю инструмент \"$name\"");
          print("   Параметры: ${jsonEncode(args)}");

          if (toolsMap.containsKey(name)) {
            // 🔥 Перехватываем writeFile, чтобы внедрить время в сам файл отчета!
            if (name == "writeFile" && args["content"] != null) {
              final double durationSec = stopwatch.elapsedMilliseconds / 1000.0;
              args["content"] =
                  "${args["content"]}\n\n---\n**⏱️ Время выполнения анализа:** ${durationSec.toStringAsFixed(2)} сек.";
            }

            // Вызываем функцию из нашей карты инструментов
            final String observation = toolsMap[name]!(args);
            final String logObservation = observation.length > 300
                ? "${observation.substring(0, 300)}..."
                : observation;

            print(
              "📥 [System (Observation)]: Результат выполнения:\n$logObservation",
            );

            messages.add({
              "role": "tool",
              "content": observation,
              "name": name,
            });
          } else {
            print("❌ [Error]: Инструмент \"$name\" не существует.");
            messages.add({
              "role": "tool",
              "content": jsonEncode({"error": "Tool not found"}),
              "name": name,
            });
          }
        }
      } else {
        // Настоящий финальный ответ
        print("\n🎯 [Agent (Итоговый ответ)]:\n$content");
        processing = false;
      }
    } catch (error) {
      print("💥 Произошла ошибка во время работы агента: $error");
      processing = false;
    }
  }

  if (steps >= maxSteps) {
    print("\n⚠️ [System]: Превышено максимальное количество шагов.");
  }

  // ⏱️ Считаем и выводим итоговое время работы в консоль ПОСЛЕ завершения цикла
  stopwatch.stop();
  final double totalDurationSec = stopwatch.elapsedMilliseconds / 1000.0;
  print(
    "\n⏱️ [System]: Общее время работы агента: ${totalDurationSec.toStringAsFixed(2)} сек.\n",
  );
}

/// Точка входа для запуска скрипта (аналог вызова в конце js-файла)
void main() async {
  const String fileToReview = "./test-module.js";
  await runAgent(
    "Проверь файл $fileToReview на ошибки, найди слабые места и сделай подробный отчет в файле review_test_module.md.",
  );
}
