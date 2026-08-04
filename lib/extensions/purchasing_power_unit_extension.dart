import 'package:flutter/material.dart';
import '../models/enums/purchasing_power_unit.dart';

extension PurchasingPowerUnitExtension on PurchasingPowerUnit {
  /// API yanıtındaki (`units`, `series`, `insight.texts`) alan anahtarı.
  String get apiKey {
    switch (this) {
      case PurchasingPowerUnit.tl:
        return 'try';
      case PurchasingPowerUnit.usd:
        return 'usd';
      case PurchasingPowerUnit.gold:
        return 'gold';
    }
  }

  String get label {
    switch (this) {
      case PurchasingPowerUnit.tl:
        return 'TL';
      case PurchasingPowerUnit.usd:
        return 'Dolar';
      case PurchasingPowerUnit.gold:
        return 'Altın';
    }
  }

  String get symbol {
    switch (this) {
      case PurchasingPowerUnit.tl:
        return '₺';
      case PurchasingPowerUnit.usd:
        return '\$';
      case PurchasingPowerUnit.gold:
        return 'gr';
    }
  }

  /// Gösterim hane sayısı: gram 1 hane, TL ve USD 0 hane.
  int get decimals {
    switch (this) {
      case PurchasingPowerUnit.tl:
        return 0;
      case PurchasingPowerUnit.usd:
        return 0;
      case PurchasingPowerUnit.gold:
        return 1;
    }
  }

  IconData get icon {
    switch (this) {
      case PurchasingPowerUnit.tl:
        return Icons.currency_lira;
      case PurchasingPowerUnit.usd:
        return Icons.attach_money;
      case PurchasingPowerUnit.gold:
        return Icons.circle_outlined;
    }
  }

  /// tr-TR biçiminde değer — "142.500 ₺", "2.940 $", "≈29,8 gr".
  ///
  /// Gram altın piyasa/külçe makası nedeniyle yaklaşık olduğundan
  /// işaretsiz gösterimde başına "≈" konur. [sign] delta gösterimi içindir
  /// ("+8", "−4,3") ve "≈" eklenmez.
  String format(num value, {bool sign = false}) {
    final neg = value < 0;
    final abs = value.abs();
    final fixed = abs.toStringAsFixed(decimals);
    final parts = fixed.split('.');

    final intDigits = parts[0];
    final buf = StringBuffer();
    for (var i = 0; i < intDigits.length; i++) {
      if (i > 0 && (intDigits.length - i) % 3 == 0) buf.write('.');
      buf.write(intDigits[i]);
    }
    var out = buf.toString();
    if (parts.length > 1) out += ',${parts[1]}';

    final approx = !sign && this == PurchasingPowerUnit.gold ? '≈' : '';
    final prefix = sign ? (neg ? '−' : '+') : (neg ? '−' : '');
    return '$approx$prefix$out $symbol';
  }
}
