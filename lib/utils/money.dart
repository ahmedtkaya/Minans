/// Türkçe para biçimlendirme yardımcıları.
///
/// Binlik ayıracı `.`, ondalık ayıracı `,` (tr-TR). Kuruş yalnızca sıfırdan
/// farklıysa gösterilir — prototipin `fmt()` davranışıyla aynı.
String formatTRY(num value, {bool symbol = true, bool sign = false}) {
  final neg = value < 0;
  final abs = value.abs();
  final hasFrac = (abs * 100).round() % 100 != 0;
  final fixed = abs.toStringAsFixed(hasFrac ? 2 : 0);
  final parts = fixed.split('.');

  final intDigits = parts[0];
  final buf = StringBuffer();
  for (var i = 0; i < intDigits.length; i++) {
    if (i > 0 && (intDigits.length - i) % 3 == 0) buf.write('.');
    buf.write(intDigits[i]);
  }
  var out = buf.toString();
  if (parts.length > 1) out += ',${parts[1]}';

  final prefix = sign ? (neg ? '−' : '+') : (neg ? '−' : '');
  return '$prefix$out${symbol ? ' ₺' : ''}';
}

/// Yüzde biçimi — "%12,3" / "+%0,6".
String formatPercent(num value, {bool sign = false}) {
  final neg = value < 0;
  final abs = value.abs();
  final hasFrac = (abs * 10).round() % 10 != 0;
  final str = abs.toStringAsFixed(hasFrac ? 1 : 0).replaceAll('.', ',');
  final prefix = sign ? (neg ? '−' : '+') : (neg ? '−' : '');
  return '$prefix%$str';
}
