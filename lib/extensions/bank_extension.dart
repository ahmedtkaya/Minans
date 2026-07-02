import 'package:flutter/material.dart';
import '../models/enums/bank_enum.dart';

extension BankTypeExtension on BankType {
  String get label {
    switch (this) {
      case BankType.garantiBbva:
        return 'Garanti BBVA';
      case BankType.vakifbank:
        return 'VakıfBank';
      case BankType.halkbank:
        return 'Halkbank';
      case BankType.isbank:
        return 'İş Bankası';
      case BankType.yapikredi:
        return 'Yapı Kredi';
      case BankType.akbank:
        return 'Akbank';
      case BankType.ziraatbank:
        return 'Ziraat Bankası';
      case BankType.denizbank:
        return 'Denizbank';
      case BankType.finansbank:
        return 'QNB';
      case BankType.teb:
        return 'TEB';
      case BankType.sekerbank:
        return 'Şekerbank';
      case BankType.ingbank:
        return 'ING Bank';
      case BankType.hsbc:
        return 'HSBC';
      case BankType.kuveytturk:
        return 'Kuveyt Türk';
      case BankType.albaraka:
        return 'Albaraka Türk';
      case BankType.other:
        return 'Diğer';
    }
  }

  Color get color {
    switch (this) {
      case BankType.garantiBbva:
        return const Color(0xFF00A650);
      case BankType.vakifbank:
        return const Color(0xFF005CA9);
      case BankType.halkbank:
        return const Color(0xFF00529B);
      case BankType.isbank:
        return const Color(0xFF005DAA);
      case BankType.yapikredi:
        return const Color(0xFF003087);
      case BankType.akbank:
        return const Color(0xFFE2001A);
      case BankType.ziraatbank:
        return const Color(0xFF009A44);
      case BankType.denizbank:
        return const Color(0xFF005BAA);
      case BankType.finansbank:
        return const Color(0xFF5C2D82);
      case BankType.teb:
        return const Color(0xFF002F6C);
      case BankType.sekerbank:
        return const Color(0xFFF7A800);
      case BankType.ingbank:
        return const Color(0xFFFF6200);
      case BankType.hsbc:
        return const Color(0xFFDB0011);
      case BankType.kuveytturk:
        return const Color(0xFF00693E);
      case BankType.albaraka:
        return const Color(0xFF005A32);
      case BankType.other:
        return const Color(0xFF888780);
    }
  }

  /// Banka logosu asset yolu; logosu olmayan banka (Diğer) için null döner.
  String? get logoAsset {
    switch (this) {
      case BankType.garantiBbva:
        return 'assets/garanti.png';
      case BankType.vakifbank:
        return 'assets/vakif.png';
      case BankType.halkbank:
        return 'assets/halkbank.png';
      case BankType.isbank:
        return 'assets/isbank.png';
      case BankType.yapikredi:
        return 'assets/yapikredi.png';
      case BankType.akbank:
        return 'assets/akbank.png';
      case BankType.ziraatbank:
        return 'assets/ziraat.png';
      case BankType.denizbank:
        return 'assets/denizbank.png';
      case BankType.finansbank:
        return 'assets/qnb.png';
      case BankType.teb:
        return 'assets/teb.png';
      case BankType.sekerbank:
        return 'assets/sekerbank.png';
      case BankType.ingbank:
        return 'assets/ing.png';
      case BankType.hsbc:
        return 'assets/hsbc.png';
      case BankType.kuveytturk:
        return 'assets/kuveytturk.png';
      case BankType.albaraka:
        return 'assets/albarakaturk.png';
      case BankType.other:
        return null;
    }
  }
}
