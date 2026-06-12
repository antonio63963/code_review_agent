// import 'package:flutter/material.dart';


// class MyAlertDialog extends StatelessWidget {
//   final String title;
//   final String message;
//   final Function()? onClose;
//   final Function()? onSubmit;
//   final String? submitText;
//   final String? cancelText;

//   const MyAlertDialog({
//     required this.title,
//     required this.message,
//     this.onClose,
//     this.onSubmit,
//     this.submitText,
//     this.cancelText,
//     super.key,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return AlertDialog(
//       content: Padding(
//         padding: const EdgeInsets.only(top: 8.0),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           spacing: 24,
//           children: [
//             Text(
//               title,
//               style: MyTextTheme.h1,
//               textAlign: TextAlign.center,
//             ),
//             Flexible(
//               child: Text(
//                 message,
//                 style: MyTextTheme.h2,
//                 textAlign: TextAlign.center,
//               ),
//             ),
//             const SizedBox(),
//           ],
//         ),
//       ),
//       actions: <Widget>[
//         OutlinedButton(
//           onPressed: onClose ?? () => Navigator.pop(context),
//           child: Text(
//             'Скасувати',
//             style: TextStyle(
//               fontWeight: FontWeight.w600,
//               fontSize: MyStyles.h2,
//             ),
//           ),
//         ),
//         if (onSubmit != null)
//           FilledButton(
//             onPressed: onSubmit,
//             child: Text(
//               'Видалити все',
//               style: TextStyle(
//                 fontWeight: FontWeight.w600,
//                 fontSize: MyStyles.h2,
//                 backgroundColor: MyColors.red,
//                 color: MyColors.white,
//               ),
//             ),
//           ),
//       ],
//     );
//   }
// }
