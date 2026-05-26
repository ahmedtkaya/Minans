// import 'package:flutter/material.dart';
// import '../../pages/add_transaction_page.dart';

// class DashboardHeader extends StatelessWidget {
//   const DashboardHeader({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
//       child: Row(
//         children: [
//           // Avatar
//           Container(
//             width: 40,
//             height: 40,
//             decoration: BoxDecoration(
//               shape: BoxShape.circle,
//               border: Border.all(color: Colors.blue, width: 2),
//             ),
//             child: const Icon(Icons.person, size: 20),
//           ),

//           const Spacer(),

//           const Text(
//             "Minans",
//             style: TextStyle(
//               fontSize: 18,
//               fontWeight: FontWeight.bold,
//               color: Color(0xFFACCFA3),
//             ),
//           ),

//           const Spacer(),

//           const Icon(Icons.notifications_none),

//           const SizedBox(width: 12),

//           GestureDetector(
//             onTap: () {
//               Navigator.push(
//                 context,
//                 MaterialPageRoute(builder: (_) => const AddTransactionPage()),
//               );
//             },
//             child: Container(
//               width: 36,
//               height: 36,
//               decoration: const BoxDecoration(
//                 color: Color(0xFFACCFA3),
//                 shape: BoxShape.circle,
//               ),
//               child: const Icon(Icons.add, color: Colors.white, size: 20),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import '../../pages/add_transaction_page.dart';

class DashboardHeader extends StatelessWidget {
  /// Varsayılan davranış: AddTransactionPage'e gider.
  /// Farklı bir yönlendirme için [onAddTap] geçilir.
  final VoidCallback? onAddTap;

  const DashboardHeader({super.key, this.onAddTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.blue, width: 2),
            ),
            child: const Icon(Icons.person, size: 20),
          ),

          const Spacer(),

          const Text(
            "Minans",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFFACCFA3),
            ),
          ),

          const Spacer(),

          const Icon(Icons.notifications_none),

          const SizedBox(width: 12),

          GestureDetector(
            onTap:
                onAddTap ??
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddTransactionPage()),
                ),
            child: Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                color: Color(0xFFACCFA3),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.add, color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}
