import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

/// Minans marka logosu — assets/logo.png, yuvarlatılmış beyaz döşeme üzerinde
/// (uygulama simgesi görünümü; hem açık hem koyu temada aynı durur).
class BrandMark extends StatelessWidget {
  final double size;
  const BrandMark({super.key, this.size = 108});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.08),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size * 0.24),
        border: Border.all(color: context.colors.cardBorder),
      ),
      child: Image.asset('assets/logo.png', fit: BoxFit.contain),
    );
  }
}
