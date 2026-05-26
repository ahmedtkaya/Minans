import 'package:flutter/material.dart';

class Header extends StatelessWidget {
  final VoidCallback onClose;

  const Header({super.key, required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          GestureDetector(
            onTap: onClose,
            child: const Icon(Icons.close),
          ),
          const Spacer(),
        ],
      ),
    );
  }
}