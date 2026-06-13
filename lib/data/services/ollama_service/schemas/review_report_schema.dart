class OllamaReportSchemas {
  static const Map<String, dynamic> review = {
    "type": "object",
    "properties": {
      "basic": {
        "type": "string",
        "description":
            "Общее описание и краткий обзор модуля кода на русском языке.",
      },
      "problems": {
        "type": "array",
        "items": {"type": "string"},
        "description":
            "Список найденных проблем. Каждая строка должна указывать конкретную строку кода, например: 'Строка №X: Описание проблемы.'",
      },
      "decision": {
        "type": "string",
        "description":
            "Полностью исправленный, чистый и безопасный вариант кода без markdown разметки.",
      },
    },
    "required": ["basic", "problems", "decision"],
  };
}
