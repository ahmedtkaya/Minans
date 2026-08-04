// Türkçe kısa tarih biçimlendirme yardımcıları.

const List<String> _monthsShort = [
  'Oca', 'Şub', 'Mar', 'Nis', 'May', 'Haz',
  'Tem', 'Ağu', 'Eyl', 'Eki', 'Kas', 'Ara',
];

/// "2026-07" → "Tem 2026". Tanınmayan biçim olduğu gibi döner.
String formatMonthKey(String monthKey) {
  final parts = monthKey.split('-');
  if (parts.length != 2) return monthKey;
  final month = int.tryParse(parts[1]);
  if (month == null || month < 1 || month > 12) return monthKey;
  return '${_monthsShort[month - 1]} ${parts[0]}';
}

/// "1 Ağu 09:14" — cache zaman damgası notu için.
String formatShortDateTime(DateTime d) {
  final hh = d.hour.toString().padLeft(2, '0');
  final mm = d.minute.toString().padLeft(2, '0');
  return '${d.day} ${_monthsShort[d.month - 1]} $hh:$mm';
}

/// "1 Ağustos 2026" gibi tam gösterim gerekmeyen yerlerde kısa gün.ay.yıl.
String formatShortDate(DateTime d) =>
    '${d.day} ${_monthsShort[d.month - 1]} ${d.year}';
