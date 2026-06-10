import 'package:code_review_agent/core/themes/my_colors.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

class MessagesList extends StatelessWidget {
  final List<Map<String, dynamic>> messages;
  const MessagesList({
    super.key,
    required this.messages,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: messages.isEmpty ? 1 : messages.length,
      itemBuilder: (context, index) {
        if (messages.isEmpty) {
          // Приветственное сообщение по умолчанию
          return Align(
            alignment: Alignment.centerLeft,
            child: Container(
              width: 600,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: MyColors.cardColor.withOpacity(0.5),
                border: Border.all(color: MyColors.borderColor),
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
              ),
              child: const Text(
                "Привет! Я твой AI-ассистент. Ты можешь перетащить сюда любой файл с кодом и я помогу тебе разобраться.",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
            ),
          );
        }

        final msg = messages[index];
        return Align(
          alignment: Alignment.centerRight,
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blueAccent.withOpacity(0.2),
              border: Border.all(color: Colors.blueAccent.withOpacity(0.4)),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (msg['text'].toString().isNotEmpty)
                  Text(
                    msg['text'],
                    style: const TextStyle(color: Colors.white),
                  ),
                if (msg['file'] != null) ...[
                  const SizedBox(height: 4),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        LucideIcons.fileText,
                        size: 14,
                        color: Colors.blueAccent,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        msg['file'],
                        style: const TextStyle(
                          color: Colors.blueAccent,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
