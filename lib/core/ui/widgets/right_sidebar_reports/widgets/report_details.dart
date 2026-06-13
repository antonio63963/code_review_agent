import 'package:code_review_agent/core/themes/my_colors.dart';
import 'package:flutter/material.dart';

class ReportDetails extends StatelessWidget {
  final Function() onTap;
  final String text;
  final Color? color;
  const ReportDetails({
    super.key,
    required this.onTap,
    required this.text,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color ?? MyColors.cardColor,
      child: InkWell(
        hoverColor: const Color.fromARGB(255, 37, 37, 42),
        onTap: onTap,
        child: Ink(
          // color: color ?? MyColors.cardColor,
          padding: const EdgeInsets.all(16),
          child: Text(text, style: TextStyle(color: MyColors.white,),),
        ),
      ),
    );
  }
}
