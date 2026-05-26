// import 'package:flutter/material.dart';
// import '../../models/enums/category_enum.dart';
// import '../../extensions/category_extension.dart';

// class CategoryField extends StatelessWidget {
//   final Category selectedCategory;
//   final Function(Category) onSelect;

//   const CategoryField({
//     super.key,
//     required this.selectedCategory,
//     required this.onSelect,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16),
//       child: GestureDetector(
//         onTap: () => _openPicker(context),
//         child: Container(
//           padding: const EdgeInsets.all(16),
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(20),
//             border: Border.all(color: Colors.grey.shade200),
//           ),
//           child: Row(
//             children: [
//               const Icon(Icons.category, color: Color(0xFF72BAA9)),
//               const SizedBox(width: 12),
//               const Text("Kategori", style: TextStyle(color: Colors.grey)),
//               const Spacer(),
//               Text(
//                 selectedCategory.label,
//                 style: const TextStyle(fontWeight: FontWeight.w600),
//               ),
//               const Icon(Icons.keyboard_arrow_down),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   void _openPicker(BuildContext context) {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true, // 🔥 ÖNEMLİ
//       backgroundColor: Colors.transparent,
//       builder: (_) {
//         return DraggableScrollableSheet(
//           expand: false,
//           initialChildSize: 0.5,
//           maxChildSize: 0.8,
//           minChildSize: 0.3,
//           builder: (context, scrollController) {
//             return Container(
//               padding: const EdgeInsets.all(16),
//               decoration: const BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
//               ),
//               child: ListView(
//                 controller: scrollController, // 🔥 KRİTİK
//                 children: [
//                   // HANDLE
//                   Center(
//                     child: Container(
//                       width: 40,
//                       height: 4,
//                       margin: const EdgeInsets.only(bottom: 16),
//                       decoration: BoxDecoration(
//                         color: Colors.grey[300],
//                         borderRadius: BorderRadius.circular(2),
//                       ),
//                     ),
//                   ),

//                   ...Category.values.map((cat) {
//                     return ListTile(
//                       leading: Icon(cat.icon),
//                       title: Text(cat.label),
//                       trailing: selectedCategory == cat
//                           ? const Icon(Icons.check, color: Colors.green)
//                           : null,
//                       onTap: () {
//                         onSelect(cat);
//                         Navigator.pop(context);
//                       },
//                     );
//                   }).toList(),

//                   const SizedBox(height: 20),
//                 ],
//               ),
//             );
//           },
//         );
//       },
//     );
//   }
// }
import 'package:flutter/material.dart';

import '../../models/enums/category_enum.dart';
import '../../extensions/category_extension.dart';

class CategoryField extends StatelessWidget {
  final Category selectedCategory;
  final Function(Category) onSelect;

  const CategoryField({
    super.key,
    required this.selectedCategory,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 122,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: Category.values.length,
        separatorBuilder: (_, __) => const SizedBox(width: 14),
        itemBuilder: (context, index) {
          final category = Category.values[index];
          final isSelected = selectedCategory == category;

          return GestureDetector(
            onTap: () => onSelect(category),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 110,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(26),
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFFACCFA3)
                      : Colors.grey.shade200,
                  width: isSelected ? 2 : 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: _getCategoryColor(category).withOpacity(0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      category.icon,
                      size: 28,
                      color: _getCategoryColor(category),
                    ),
                  ),

                  const SizedBox(height: 14),

                  Text(
                    category.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: Colors.black.withOpacity(0.78),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Color _getCategoryColor(Category category) {
    switch (category) {
      case Category.food:
        return const Color(0xFFE24B4A);

      case Category.transport:
        return const Color(0xFF0F8B6D);

      case Category.shopping:
        return const Color(0xFFB56A1E);

      case Category.health:
        return const Color(0xFFE53935);

      case Category.entertainment:
        return const Color(0xFF8E3AF7);

      default:
        return Colors.grey;
    }
  }
}
