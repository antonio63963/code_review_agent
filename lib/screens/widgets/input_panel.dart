import 'package:code_review_agent/core/themes/my_colors.dart';
import 'package:code_review_agent/screens/widgets/file_preview.dart';
import 'package:code_review_agent/screens/widgets/input.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:cross_file/cross_file.dart';

class InputPanel extends StatelessWidget {
  final XFile? attachedFile;
  final Function() sendMessage;
  final Function() removeFile;
  final TextEditingController textController;

  const InputPanel({
    super.key,
    required this.attachedFile,
    required this.sendMessage,
    required this.removeFile,
    required this.textController,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: MyColors.cardColor.withOpacity(0.8),
        border: Border(top: BorderSide(color: MyColors.borderColor)),
      ),
      child: SafeArea(
        top: false,
        child: Container(
          width: 800,
          decoration: BoxDecoration(
            color: MyColors.inputBgColor,
            border: Border.all(color: MyColors.borderColor),
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Виджет превью прикрепленного файла
              if (attachedFile != null)
                FilePreview(
                  attachedFile: attachedFile!,
                  removeFile: removeFile,
                ),

              // Поле ввода и кнопки
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  IconButton(
                    icon: const Icon(LucideIcons.paperclip, color: Colors.grey),
                    onPressed: () {
                      // Тут можно прикрутить file_picker для клика по скрепке
                    },
                  ),
                  Input(
                    value: '',
                    textController: textController,
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(LucideIcons.arrowUp, color: Colors.white),
                    onPressed: (attachedFile != null) ? sendMessage : null,
                    style: IconButton.styleFrom(
                      disabledBackgroundColor: Colors.grey.withOpacity(0.1),
                      backgroundColor: Colors.indigo,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
