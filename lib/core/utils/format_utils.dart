/// DryPara miktarını binlik ayraçla biçimler: 2975 -> "2.975"
String formatDp(int v) {
  final s = v.abs().toString();
  final b = StringBuffer(v < 0 ? '-' : '');
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return b.toString();
}

/// Türkçe kurallarıyla büyük harf: "serisi" -> "SERİSİ" (Dart'ın
/// toUpperCase'i i'yi I yapar).
String trUpper(String s) =>
    s.replaceAll('i', 'İ').replaceAll('ı', 'I').toUpperCase();
