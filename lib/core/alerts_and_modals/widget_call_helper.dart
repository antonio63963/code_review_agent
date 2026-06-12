// import 'dart:async';

// import 'package:flutter/material.dart';
// import 'models/failure.dart';
// import 'models/my_alert_dialog.dart';

// class WidgetCallHelper {
//   // to avoid overlay keyboard on inputs
//   static void scrollTo(GlobalKey itemKey) async {
//     if (itemKey.currentContext == null) return;
//     final context = itemKey.currentContext!;
//     Timer(const Duration(milliseconds: 300), () async {
//       await Scrollable.ensureVisible(context);
//     });
//   }

//   static void showAlertMessage({
//     required BuildContext context,
//     required String title,
//     required String message,
//     Function()? onClose,
//     Function()? onSubmit,
//     String? submitText,
//     String? cancelText,
//   }) async {
//     await showDialog(
//       context: context,
//       builder: (_) => MyAlertDialog(
//         message: message,
//         onClose: onClose,
//         onSubmit: onSubmit,
//         submitText: submitText,
//         cancelText: cancelText,
//         title: title,
//       ),
//     );
//   }

//   static void onFailure(
//     BuildContext context,
//     Failure failure, {
//     Function()? onSubmit,
//   }) async {
//     await showDialog(
//       context: context,
//       builder: (ctx) => MyAlertDialog(
//         title: failure.title ?? 'Щось пiшло не так...',
//         message: failure.message,
//         onClose: () => Navigator.pop(context),
//         onSubmit: onSubmit,
//       ),
//     );
//     return;
//   }

//   static Future<Widget?> showBottomModal({
//     required BuildContext context,
//     required Widget contentWidget,
//     Function()? onDismiss,
//   }) async {
//     return showModalBottomSheet<Widget>(
//       backgroundColor: Colors.white,
//       constraints: const BoxConstraints(
//         maxWidth: double.infinity,
//       ),
//       context: context,
//       isScrollControlled: true,
//       useSafeArea: true,
//       builder: (_) {
//         return GestureDetector(
//           onTap: () {},
//           behavior: HitTestBehavior.opaque,
//           child: SingleChildScrollView(
//             child: contentWidget,
//           ),
//         );
//       },
//     ).then((value) {
//       if (onDismiss != null) {
//         onDismiss();
//       }
//       return null;
//     });
//   }

//   static showBottomM({
//     required BuildContext context,
//     required Widget contentWidget,
//     Function()? onDismiss,
//   }) {
//     showGeneralDialog(
//       context: context,
//       barrierDismissible: true,
//       barrierLabel: 'VendingModal',
//       // Жестко задаем цвет фона. Он встает сразу, без fade-анимации
//       // и без насилия над старой встроенной графикой Intel
//       barrierColor: Colors.black.withOpacity(0.5),
//       transitionDuration: const Duration(milliseconds: 300),

//       // Анимируем только саму шторку (выезд снизу)
//       transitionBuilder: (context, animation, secondaryAnimation, child) {
//         return SlideTransition(
//           position:
//               Tween<Offset>(
//                 begin: const Offset(0, 1),
//                 end: Offset.zero,
//               ).animate(
//                 CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
//               ),
//           child: child,
//         );
//       },
//       pageBuilder: (context, animation, secondaryAnimation) {
//         return Align(
//           alignment: Alignment.bottomCenter,
//           child: Material(
//             color: Colors.white,
//             child: contentWidget,
//           ),
//         );
//       },
//     ).then((value) {
//       if (onDismiss != null) {
//         onDismiss();
//       }
//       return null;
//     });
//   }
// }
