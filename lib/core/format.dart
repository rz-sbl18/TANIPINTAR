import 'package:intl/intl.dart';

const _hari = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
const _bulan = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
];

/// 33000 → "33.000"
String formatAngka(int n) => NumberFormat('#,###', 'id').format(n);

/// 10000000 → "Rp10.000.000"
String rupiah(int nilai) {
  final negatif = nilai < 0;
  return '${negatif ? '-' : ''}Rp${formatAngka(nilai.abs())}';
}

/// "Rabu, 18 November 2026"
String tanggalPanjang(DateTime t) =>
    '${_hari[t.weekday - 1]}, ${t.day} ${_bulan[t.month - 1]} ${t.year}';

/// "18 Nov 2026"
String tanggalPendek(DateTime t) {
  const singkat = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
  ];
  return '${t.day} ${singkat[t.month - 1]} ${t.year}';
}

/// 2.5 → "2,5 kg" | 100.0 → "100 kg"
String beratKg(double kg) {
  if (kg == kg.roundToDouble()) return '${kg.toInt()} kg';
  return '${kg.toStringAsFixed(1).replaceAll('.', ',')} kg';
}

/// Format tanggal: 2024-04-15 → "15 Apr 2024"
String formatTanggal(DateTime d) => DateFormat('d MMM yyyy', 'id').format(d);