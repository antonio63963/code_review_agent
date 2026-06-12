import 'package:flutter/material.dart';

class ErrorAlert {
  final String title;
  final String message;
  final Function() onClose;
  const ErrorAlert({
    required this.title,
    required this.message,
    required this.onClose,
  });
}

class InfoAlert {
  final String title;
  final String message;
  final Function()? onOk;
  const InfoAlert({
    required this.title,
    required this.message,
    this.onOk,
  });
}

class WarningAlert {
  final String title;
  final String message;
  final Function()? onClose;
  final Function() onSubmit;
  const WarningAlert({
    required this.title,
    required this.message,
    this.onClose,
    required this.onSubmit,
  });
}

class SelectAlert {
  final String title;
  final String message;
  final Function() onSecondaryButton;
  final Function() onPrimaryButton;
  final String secondaryButtonText;
  final String primaryButtonText;
  final IconData secondaryIcon;
  final IconData primaryIcon;
  final Color? primaryBg;
  final Color? secondaryBorderColor;

  const SelectAlert({
    required this.title,
    required this.message,
    required this.onSecondaryButton,
    required this.onPrimaryButton,
    required this.secondaryButtonText,
    required this.primaryButtonText,
    required this.secondaryIcon,
    required this.primaryIcon,
    this.primaryBg,
    this.secondaryBorderColor,
  });
}
