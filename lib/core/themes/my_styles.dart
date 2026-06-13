import 'package:code_review_agent/core/themes/my_colors.dart';
import 'package:flutter/material.dart';

class MyStyles {
  static BorderRadius borderRadiusS = BorderRadius.all(Radius.circular(16));
  static BoxDecoration containerBorder = BoxDecoration(
    border: Border.all(
      color: MyColors.borderColor,
      width: 1,
    ),
    borderRadius: BorderRadius.all(Radius.circular(16)),
    color: MyColors.cardColor,
  );
}
