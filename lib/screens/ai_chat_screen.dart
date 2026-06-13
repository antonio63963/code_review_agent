import 'dart:io';
import 'package:code_review_agent/core/ui/widgets/left_files_sidebar/left_files_sidebar.dart';
import 'package:code_review_agent/core/ui/widgets/right_sidebar_reports/right_sidebar_reports.dart';
import 'package:code_review_agent/features/chat_content/bloc/chat_content_bloc.dart';
import 'package:code_review_agent/features/get_files/bloc/get_files_bloc.dart';
import 'package:code_review_agent/features/review_code/bloc/review_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:desktop_drop/desktop_drop.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:cross_file/cross_file.dart';

import 'package:code_review_agent/core/themes/my_colors.dart';
import 'package:code_review_agent/core/ui/exports.dart';
import 'package:code_review_agent/screens/widgets/input_panel.dart';
import 'package:code_review_agent/screens/widgets/messages_list.dart';

class AiChatScreen extends StatefulWidget {
  const AiChatScreen({super.key});

  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {
  final TextEditingController _textController = TextEditingController();
  final List<Map<String, dynamic>> _messages = []; // Для теста
  XFile? _attachedFile; // Сюда сохраняем перетащенный файл/папку для отправки
  bool _isDraggingFile = false; // Флаг для подсветки чата при перетаскивании

  void _onFileDropped(XFile file) {
    setState(() {
      _attachedFile = file;
      print("ATTACHED PATH: ${file.path}");
    });
  }

  void _removeFile() {
    setState(() {
      _attachedFile = null;
    });
  }

  /// Отправка сообщения или подтверждение подготовки папки
  void _sendMessage() {
    if (_textController.text.trim().isEmpty && _attachedFile == null) return;

    // Если прикреплен файл или папка, и пользователь отправляет форму —
    // мы инициализируем подготовку проекта в GetFilesBloc
    if (_attachedFile != null) {
      final path = _attachedFile!.path;
      context.read<GetFilesBloc>().add(PrepareProject(path));

      setState(() {
        _messages.add({
          'text': "📁 Направлен запрос на подготовку проекта по пути: $path",
          'isSender': true,
        });
        _attachedFile = null;
      });
      return;
    }

    setState(() {
      _messages.add({
        'text': _textController.text,
        'isSender': true,
      });
      _textController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final getFileBloc = context.read<GetFilesBloc>();
    // final selectedReport = context.select(
    //   (ReviewBloc bloc) => bloc.state.moduleReports,
    // );
    final reportDetail = context.select(
      (ChatContentBloc bloc) => bloc.state.reportDetail,
    );
    print("REPORT: $reportDetail");
    return Scaffold(
      backgroundColor: MyColors.cardColor,
      body: DropTarget(
        onDragEntered: (details) => setState(() => _isDraggingFile = true),
        onDragExited: (details) => setState(() => _isDraggingFile = false),
        onDragDone: (details) {
          setState(() => _isDraggingFile = false);
          if (details.files.isNotEmpty) {
            _onFileDropped(details.files.first);
          }
        },
        child: Stack(
          children: [
            Column(
              children: [
                AppHeader(
                  borderColor: MyColors.borderColor,
                ),

                // Зона сообщений
                Expanded(
                  child: Row(
                    children: [
                      LeftFilesSidebar(
                        onRunScan: (List<File> selectedFiles) {
                          final selectedFiles = getFileBloc.state.selectedFiles;
                          context.read<ReviewBloc>().add(
                            ScanModuleLevel(
                              filesToAnalyze: selectedFiles,
                            ),
                          );
                          setState(() {
                            _messages.add({
                              'text':
                                  "🤖 Запущен автоматический ИИ-анализ для ${selectedFiles.length} выбранных файлов...",
                              'isSender': false,
                            });
                          });
                        },
                        sendSelectFileToInput: (path) {
                          // Клик по файлу позволяет вставить путь в чат или подготовить к анализу
                          _textController.text = "Проверь этот файл: $path";
                        },
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            Expanded(
                              child: reportDetail != null
                                  ? Text(
                                      reportDetail,
                                      style: TextStyle(
                                        color: MyColors.white,
                                      ),
                                    )
                                  : MessagesList(
                                      messages: _messages,
                                    ),
                            ),
                            // Нижняя панель ввода (Принимает файлы, имеет кнопку подтверждения)
                            InputPanel(
                              attachedFile: _attachedFile,
                              sendMessage: _sendMessage,
                              removeFile: _removeFile,
                            ),
                          ],
                        ),
                      ),
                      RightSidebarReports(),
                    ],
                  ),
                ),
              ],
            ),

            // Оверлей при перетаскивании папки/файла в зону чата
            if (_isDraggingFile)
              Positioned.fill(
                child: Container(
                  color: Colors.black.withOpacity(0.85),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.1),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.blueAccent,
                              width: 2,
                            ),
                          ),
                          child: const Icon(
                            LucideIcons.uploadCloud,
                            size: 48,
                            color: Colors.blueAccent,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          "Бросьте папку или файл сюда для отправки в чат",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          "После прикрепления нажмите кнопку отправки для анализа",
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
