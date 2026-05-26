import 'package:flutter/material.dart';
import '../../pages/add_asset_page.dart';

class AssetsAppBar extends StatelessWidget implements PreferredSizeWidget {
  const AssetsAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,

      title: const Text(
        'Minans',
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: Color(0xFFACCFA3),
        ),
      ),
      centerTitle: true,
      actions: [
        IconButton(
          icon: const Icon(
            Icons.notifications_outlined,
            size: 22,
            color: Colors.black,
          ),
          onPressed: () {},
        ),
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: IconButton(
            icon: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Color(0xFFACCFA3),
                shape: BoxShape.circle,
                border: Border.all(color: Color(0xFFACCFA3)),
              ),
              child: const Icon(Icons.add, size: 20, color: Colors.white),
            ),
            onPressed: () => Navigator.pushNamed(context, '/add_asset_page'),
          ),
        ),
      ],
    );
  }
}
