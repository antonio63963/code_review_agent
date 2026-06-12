import 'dart:io';

import 'package:code_review_agent/core/themes/my_colors.dart';
import 'package:code_review_agent/core/ui/widgets/left_files_sidebar/widgets/review_selected_files.dart';
import 'package:code_review_agent/features/get_files/bloc/get_files_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons/lucide_icons.dart';

import 'widgets/file_tree_view.dart';

class LeftFilesSidebar extends StatelessWidget {
  final Function(List<File> selectedFiles) onRunScan;
  final Function(String) sendSelectFileToInput;
  const LeftFilesSidebar({
    super.key,
    required this.onRunScan,
    required this.sendSelectFileToInput,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 300,
      decoration: BoxDecoration(
        color: MyColors.cardColor,
        border: Border(
          right: BorderSide(color: MyColors.borderColor, width: 1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Шапка проводника (Без кнопки добавления файлов, только заголовок)
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Row(
              children: [
                Icon(LucideIcons.folder, size: 18, color: Colors.blueAccent),
                SizedBox(width: 8),
                Text(
                  "Проводник проекта",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Divider(color: MyColors.borderColor, height: 1),

          // Контент проводника
          Expanded(
            child: BlocBuilder<GetFilesBloc, GetFilesState>(
              builder: (context, filesState) {
                if (filesState.status == GetFilesStatus.initial) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20.0),
                      child: Text(
                        "Перетащите проект в чат, чтобы проанализировать структуру",
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                if (filesState.status == GetFilesStatus.loading) {
                  return const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Colors.blueAccent,
                      ),
                    ),
                  );
                }

                if (filesState.status == GetFilesStatus.failure) {
                  return _buildErrorPlaceholder(
                    filesState.failure?.message ?? "Ошибка сканирования",
                  );
                }

                return Column(
                  children: [
                    // Кнопки быстрого выделения файлов
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12.0,
                        vertical: 8.0,
                      ),
                      child: Row(
                        children: [
                          TextButton.icon(
                            icon: const Icon(LucideIcons.checkSquare, size: 14),
                            label: const Text(
                              "Все",
                              style: TextStyle(fontSize: 11),
                            ),
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.grey[400],
                            ),
                            onPressed: () => context.read<GetFilesBloc>().add(
                              const ToggleAllFiles(true),
                            ),
                          ),
                          TextButton.icon(
                            icon: const Icon(LucideIcons.minusSquare, size: 14),
                            label: const Text(
                              "Снять",
                              style: TextStyle(fontSize: 11),
                            ),
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.grey[400],
                            ),
                            onPressed: () => context.read<GetFilesBloc>().add(
                              const ToggleAllFiles(false),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Divider(color: MyColors.borderColor, height: 1),

                    // Дерево файлов
                    Expanded(
                      child: FileTreeView(
                        files: filesState.scannedFiles,
                        selectedPaths: filesState.selectedPaths,
                        onToggle: (path) {
                          context.read<GetFilesBloc>().add(
                            ToggleFileSelection(path),
                          );
                        },
                        onFileSelectedForView: sendSelectFileToInput,
                      ),
                    ),

                    // Панель триггера ревью
                    ReviewSelectedFiles(
                      filesState: filesState,
                      onRunScan: () {
                        onRunScan(filesState.selectedFiles);
                      },
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

Widget _buildErrorPlaceholder(String message) {
  return Padding(
    padding: const EdgeInsets.all(20.0),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(LucideIcons.alertCircle, color: Colors.redAccent, size: 28),
        const SizedBox(height: 8),
        Text(
          message,
          style: const TextStyle(color: Colors.redAccent, fontSize: 12),
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}
