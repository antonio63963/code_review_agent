import 'package:code_review_agent/core/themes/my_colors.dart';
import 'package:code_review_agent/core/ui/exports.dart';
import 'package:code_review_agent/screens/widgets/input_panel.dart';
import 'package:code_review_agent/screens/widgets/messages_list.dart';

import 'package:flutter/material.dart';
import 'package:desktop_drop/desktop_drop.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:cross_file/cross_file.dart'; // Идет вместе с desktop_drop

class AiChatScreen extends StatefulWidget {
  const AiChatScreen({super.key});

  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {
  final TextEditingController _textController = TextEditingController();
  final List<Map<String, dynamic>> _messages = []; // Для теста
  XFile? _attachedFile; // Сюда сохраняем перетащенный файл
  bool _isDragging = false; // Флаг для подсветки экрана

  void _onFileDropped(XFile file) {
    setState(() {
      _attachedFile = file;
      print("FILE: ${file.path}");
    });
  }

  void _removeFile() {
    setState(() {
      _attachedFile = null;
    });
  }

  void _sendMessage() {
    if (_textController.text.trim().isEmpty && _attachedFile == null) return;

    setState(() {
      // Добавляем сообщение в локальный стейт (просто для симуляции)
      _messages.add({
        'text': _textController.text,
        'file': _attachedFile?.name,
        'isSender': true,
      });
      _textController.clear();
      _attachedFile = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MyColors.cardColor,
      body: DropTarget(
        onDragEntered: (details) => setState(() => _isDragging = true),
        onDragExited: (details) => setState(() => _isDragging = false),
        onDragDone: (details) {
          setState(() => _isDragging = false);
          if (details.files.isNotEmpty) {
            _onFileDropped(details.files.first);
          }
        },
        child: Stack(
          children: [
            // --- Основной интерфейс чата ---
            Column(
              children: [
                AppHeader(
                  borderColor: MyColors.borderColor,
                ),

                // Зона сообщений
                Expanded(
                  child: MessagesList(messages: _messages),
                ),

                // Нижняя панель ввода
                InputPanel(
                  attachedFile: _attachedFile,
                  sendMessage: _sendMessage,
                  removeFile: _removeFile,
                ),
              ],
            ),

            // --- Оверлей при перетаскивании (Blur + Текст) ---
            if (_isDragging)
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
                          "Бросьте файл сюда, чтобы прикрепить",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          "Поддерживаются изображения, логи и код",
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

  // Вджет Хедера
  // Widget _buildHeader(Color borderColor) {
  //   return Container(
  //     padding: const EdgeInsets.all(16),
  //     decoration: BoxDecoration(
  //       border: Border(bottom: BorderSide(color: borderColor)),
  //     ),
  //     child: SafeArea(
  //       bottom: false,
  //       child: Row(
  //         children: [
  //           Container(
  //             width: 10,
  //             height: 10,
  //             decoration: const BoxDecoration(
  //               color: Colors.indigo,
  //               shape: BoxShape.circle,
  //             ),
  //           ),
  //           const SizedBox(width: 12),
  //           Expanded(
  //             child: Column(
  //               crossAxisAlignment: CrossAxisAlignment.start,
  //               children: const [
  //                 Text(
  //                   "Помощник разработчика",
  //                   style: TextStyle(
  //                     color: Colors.white,
  //                     fontWeight: FontWeight.bold,
  //                     fontSize: 14,
  //                   ),
  //                 ),
  //                 Text(
  //                   "Local Model • Готов к анализу файлов",
  //                   style: TextStyle(color: Colors.grey, fontSize: 12),
  //                 ),
  //               ],
  //             ),
  //           ),
  //           IconButton(
  //             icon: const Icon(
  //               LucideIcons.settings,
  //               color: Colors.grey,
  //               size: 20,
  //             ),
  //             onPressed: () {},
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  // Список сообщений
  // Widget _buildMessageList(Color cardColor, Color borderColor) {
  //   return ;
  // }

  // Панель ввода данных
  // Widget _buildInputPanel(
  //   Color cardColor,
  //   Color borderColor,
  //   Color inputBgColor,
  // ) {
  //   return
  // }
}
