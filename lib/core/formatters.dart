const _bulan = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

const _bulanPanjang = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
];

String _two(int n) => n.toString().padLeft(2, '0');

/// 22 Nov 2026
String fmtDate(DateTime d) => '${d.day} ${_bulan[d.month - 1]} ${d.year}';

/// 22 Nov 2026 · 10:05
String fmtDateTime(DateTime d) =>
    '${fmtDate(d)} · ${_two(d.hour)}:${_two(d.minute)}';

/// 23 November 2026
String fmtLongDate(DateTime d) =>
    '${d.day} ${_bulanPanjang[d.month - 1]} ${d.year}';

/// November 2026
String fmtMonthYear(DateTime d) => '${_bulanPanjang[d.month - 1]} ${d.year}';

String initials(String name) {
  final parts = name.trim().split(RegExp(r'\s+'));
  if (parts.isEmpty || parts.first.isEmpty) return '?';
  if (parts.length == 1) return parts.first[0].toUpperCase();
  return (parts[0][0] + parts[1][0]).toUpperCase();
}
