// import 'package:flutter/material.dart';

// class SettingButtonWidget extends StatelessWidget {
//   final bool isFakeGpsActive;
//   final VoidCallback? onTap;

//   const SettingButtonWidget({
//     super.key,
//     required this.isFakeGpsActive,
//     this.onTap,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         padding: const EdgeInsets.all(8),
//         decoration: BoxDecoration(
//           shape: BoxShape.circle,
//           color: Colors.white,
//           boxShadow: const [
//             BoxShadow(
//               color: Colors.black12,
//               blurRadius: 4,
//             ),
//           ],
//         ),
//         child: Icon(
//           Icons.power_settings_new_rounded,
//           size: 35,
//           color: isFakeGpsActive ? Colors.teal : Colors.red,
//         ),
//       ),
//     );
//   }
// }