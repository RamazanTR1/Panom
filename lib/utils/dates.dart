const _short = [
  'Oca', 'Şub', 'Mar', 'Nis', 'May', 'Haz', //
  'Tem', 'Ağu', 'Eyl', 'Eki', 'Kas', 'Ara',
];

const _long = [
  'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran', //
  'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık',
];

String _two(int n) => n.toString().padLeft(2, '0');

/// "Bugün · 14:20", "Dün · 21:10" veya "2 Ara 2026".
String formatAdDate(DateTime date, {DateTime? now}) {
  final today = now ?? DateTime.now();
  final days = DateTime.utc(
    today.year,
    today.month,
    today.day,
  ).difference(DateTime.utc(date.year, date.month, date.day)).inDays;
  final time = '${_two(date.hour)}:${_two(date.minute)}';
  if (days == 0) return 'Bugün · $time';
  if (days == 1) return 'Dün · $time';
  return '${date.day} ${_short[date.month - 1]} ${date.year}';
}

String formatMemberSince(DateTime date) =>
    '${_long[date.month - 1]} ${date.year} tarihinden beri üye';
