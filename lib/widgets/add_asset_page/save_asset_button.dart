import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

class SaveAssetButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const SaveAssetButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SizedBox(
        width: double.infinity,
        height: 56,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: context.colors.accent,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppColors.radiusL),
            ),
          ),
          onPressed: onPressed,
          child: Text(
            "Kaydet",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: context.colors.onAccent,
            ),
          ),
        ),
      ),
    );
  }
}
