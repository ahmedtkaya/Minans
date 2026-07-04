import 'package:flutter/material.dart';
import '../../pages/add_asset_page.dart';
import '../../theme/app_colors.dart';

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
          color: AppColors.accent,
        ),
      ),
      centerTitle: true,
      actions: [
        IconButton(
          icon: Icon(
            Icons.notifications_outlined,
            size: 22,
            color: context.colors.textPrimary,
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
                color: AppColors.accent,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.accent),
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
