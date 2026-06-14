import 'package:code_review_agent/core/themes/my_colors.dart';
import 'package:code_review_agent/data/services/ollama_service/models/file_review_report.dart';
import 'package:code_review_agent/features/file_chat/models/chat_file_message.dart';
import 'package:code_review_agent/screens/widgets/markdown_message_bubble.dart';
import 'package:code_review_agent/screens/widgets/messages_list.dart'
    show MessagesList;
import 'package:flutter/material.dart';
import 'package:flutter_highlighter/flutter_highlighter.dart';
import 'package:flutter_highlighter/themes/darcula.dart';

class ChatContentViews extends StatelessWidget {
  final List<Map<String, dynamic>> startMessages;
  final List<ChatFileMessage> fileChatMessages;
  const ChatContentViews({
    super.key,
    required this.startMessages,
    required this.fileChatMessages,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: ListView.builder(
        padding: const EdgeInsets.all(24),
        itemCount: fileChatMessages.length,
        itemBuilder: (context, index) {
          final msg = fileChatMessages[index];
          return MarkdownMessageBubble(
            text: msg.text,
            isCurrentUser: msg.role.isUser,
          );
          // return Align(
          //   alignment: msg.role.isAssistent
          //       ? Alignment.centerLeft
          //       : Alignment.centerRight,
          //   child: Container(
          //     margin: const EdgeInsets.only(bottom: 12),
          //     padding: const EdgeInsets.all(12),
          //     decoration: BoxDecoration(
          //       color: Colors.blueAccent.withOpacity(0.2),
          //       border: Border.all(
          //         color: Colors.blueAccent.withOpacity(0.4),
          //       ),
          //       borderRadius: BorderRadius.circular(12),
          //     ),
          //     child: switch (msg) {
          //       FileReviewReport() => Column(
          //         mainAxisSize: MainAxisSize.min,
          //         spacing: 32,
          //         children: [
          //           SelectableText(
          //             msg.basic,
          //             style: const TextStyle(
          //               color: Colors.white,
          //               fontSize: 18,
          //               fontWeight: FontWeight.w600,
          //             ),
          //           ),
          //           Column(
          //             crossAxisAlignment: CrossAxisAlignment.start,
          //             mainAxisSize: MainAxisSize.min,
          //             spacing: 24,
          //             children: msg.problems.map((problem) {
          //               return SelectableText(
          //                 problem,
          //                 style: const TextStyle(
          //                   color: Colors.white,
          //                   fontWeight: FontWeight.w400,
          //                 ),
          //               );
          //             }).toList(),
          //           ),
          //           Container(
          //             width: double.infinity,
          //             padding: const EdgeInsets.all(16),
          //             decoration: BoxDecoration(
          //               borderRadius: BorderRadius.circular(24),
          //               color: const Color.fromARGB(255, 39, 39, 43),
          //             ),
          //             child: HighlightView(
          //               msg.decision,
          //               language: 'dart',
          //               theme: darculaTheme,
          //             ),
          //             //  SelectableText(
          //             //   msg.decision,
          //             //   style: TextStyle(
          //             //     color: MyColors.grey,
          //             //     fontFamily: 'iaWriter',
          //             //     height: 1.5,
          //             //   ),
          //             // ),
          //           ),
          //         ],
          //       ),
          //       _ => SelectableText(
          //         msg.text,
          //         style: const TextStyle(
          //           color: Colors.white,
          //           fontWeight: FontWeight.w400,
          //           fontFamily: 'iaWriter',
          //         ),
          //       ),
          //     },
          //   ),
          // );
        },
      ),
    );
  }
}
