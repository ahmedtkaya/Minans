import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

class NoteField extends StatelessWidget {
  final TextEditingController controller;

  const NoteField({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(AppColors.radiusM),
          border: Border.all(color: c.cardBorder),
        ),
        child: TextField(
          controller: controller,
          cursorColor: c.accent,
          style: TextStyle(fontSize: 14, color: c.textPrimary),
          decoration: InputDecoration(
            icon: Icon(Icons.notes_rounded, size: 20, color: c.textTertiary),
            hintText: 'Not ekle (opsiyonel)',
            hintStyle: TextStyle(fontSize: 14, color: c.textTertiary),
            border: InputBorder.none,
          ),
        ),
      ),
    );
  }
}
