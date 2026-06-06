// import 'package:flutter/material.dart';
// import '../screens/expires_screen.dart';
// class HomeAppBar extends StatelessWidget implements PreferredSizeWidget {
//   final bool isDarkMode;
//   final VoidCallback toggleTheme;
//
//   const HomeAppBar({
//     super.key,
//     required this.isDarkMode,
//     required this.toggleTheme,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return AppBar(
//       automaticallyImplyLeading: false,
//       title: const Text('Salama Foundation'),
//       actions: [
//         // Theme toggle button
//         IconButton(
//           icon: Icon(isDarkMode ? Icons.dark_mode : Icons.light_mode),
//           onPressed: toggleTheme, // Call the toggleTheme function
//         ),
//         // Notifications button
//         IconButton(
//           icon: const Icon(Icons.notifications),
//           onPressed: () {
//             Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (context) => const ExpiringClientsScreen(),
//               ),
//             );
//           },
//         ),
//       ],
//     );
//   }
//
//   @override
//   Size get preferredSize => const Size.fromHeight(kToolbarHeight);
// }
