import 'package:flutter/material.dart';

class Input extends StatefulWidget {
  final String? value;
  const Input({super.key, required this.value});

  @override
  State<Input> createState() => _InputState();
}

class _InputState extends State<Input> {
  final _textController = TextEditingController();

  @override
  void didUpdateWidget(covariant Input oldWidget) {
    if (oldWidget.value != widget.value) {
      setState(() {
        _textController.text = widget.value ?? '';
      });
    }

    super.didUpdateWidget(oldWidget);
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: TextField(
        readOnly: true,
        controller: _textController,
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
