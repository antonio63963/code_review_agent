import 'package:flutter/material.dart';

class Input extends StatefulWidget {
  final String? value;
  final TextEditingController textController;
  const Input({
    super.key,
    required this.value,
    required this.textController,
  });

  @override
  State<Input> createState() => _InputState();
}

class _InputState extends State<Input> {
  // final _textController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: TextField(
        readOnly: true,
        controller: widget.textController,
        maxLines: 4,
        minLines: 1,

        style: const TextStyle(color: Colors.white, fontSize: 14),
        decoration: const InputDecoration(
          hintText: "Перетащите файл...",
          hintStyle: TextStyle(color: Colors.grey),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 10,
          ),
        ),
      ),
    );
  }
}
