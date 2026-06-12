import 'package:code_review_agent/core/themes/my_colors.dart';
import 'package:code_review_agent/features/get_files/bloc/get_files_bloc.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

// Кнопка ревью выбранных файлов
class ReviewSelectedFiles extends StatelessWidget {
  final GetFilesState filesState;
  final Function() onRunScan;
  const ReviewSelectedFiles({
    super.key,
    required this.filesState,
    required this.onRunScan,
  });

  @override
  Widget build(BuildContext context) {
    final int count = filesState.selectedPaths.length;
    final bool hasSelection = count > 0;

    return Container(
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: MyColors.cardColor,
        border: Border(top: BorderSide(color: MyColors.borderColor, width: 1)),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 40,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: hasSelection
                ? Colors.blueAccent
                : Colors.grey[800],
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
            elevation: 0,
          ),
          onPressed: hasSelection
              ? () {
                  final selectedFiles = filesState.scannedFiles
                      .where(
                        (file) => filesState.selectedPaths.contains(file.path),
                      )
                      .toList();

                  // Запускаем Ollama ревью по выбранным элементам
                  onRunScan();

                  // Выводим системный лог в чат для информирования пользователя
                  // setState(() {
                  //   _messages.add({
                  //     'text':
                  //         "🤖 Запущен автоматический ИИ-анализ для $count выбранных файлов...",
                  //     'isSender': false,
                  //   });
                  // });
                }
              : null,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(LucideIcons.sparkles, size: 14),
              const SizedBox(width: 8),
              Text(
                hasSelection ? "Проверить файлы ($count)" : "Выберите файлы",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
