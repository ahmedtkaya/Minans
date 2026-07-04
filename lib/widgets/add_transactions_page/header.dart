import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

/// İşlem Ekle üst başlığı — kapat butonu + ortada başlık.
class Header extends StatelessWidget {
  final VoidCallback onClose;
  final String title;

  const Header({super.key, required this.onClose, this.title = 'İşlem Ekle'});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      child: Row(
        children: [
          GestureDetector(
            onTap: onClose,
            child: Container(
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: c.surface,
                shape: BoxShape.circle,
                border: Border.all(color: c.cardBorder),
              ),
              child: Icon(Icons.close_rounded, size: 20, color: c.textSecondary),
            ),
          ),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
                color: c.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 38),
        ],
      ),
    );
  }
}
