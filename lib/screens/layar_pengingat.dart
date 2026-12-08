import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../core/format.dart';
import '../core/tema.dart';
import '../data/model.dart';
import '../data/repo.dart';


class NotifikasiService {
  static final _plugin = FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    await _plugin.initialize(
      const InitializationSettings(android: android, iOS: ios),
    );
  }

  static Future<bool> mintaIzin() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      final izin = await android.requestNotificationsPermission();
      return izin ?? false;
    }
    return true;
  }

  // Jadwalkan notifikasi pada tanggal tertentu jam 07.00
  static Future<void> jadwalkan({
    required int id,
    required String judul,
    required String isi,
    required DateTime tanggal,
  }) async {
    final waktu = tz.TZDateTime(
      tz.local,
      tanggal.year,
      tanggal.month,
      tanggal.day,
      7, 0, 0, // jam 07:00
    );
    if (waktu.isBefore(tz.TZDateTime.now(tz.local))) return;

    await _plugin.zonedSchedule(
      id,
      judul,
      isi,
      waktu,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'tanipintar_pengingat',
          'Pengingat Kegiatan Tani',
          channelDescription: 'Notifikasi pengingat jadwal kegiatan pertanian',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
      UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  static Future<void> batalkan(int id) => _plugin.cancel(id);

  static Future<void> batalkanSemua() => _plugin.cancelAll();
}

// ══════════════════════════════════════════════════════════════════════════════
// LAYAR PENGINGAT
// ══════════════════════════════════════════════════════════════════════════════

// Daftar jenis kegiatan untuk pengingat
const _daftarKegiatanPengingat = [
  'Pengolahan lahan',
  'Penanaman',
  'Pemupukan',
  'Penyiraman',
  'Penyiangan',
  'Penyemprotan pestisida',
  'Pengamatan hama & penyakit',
  'Panen',
  'Lainnya',
];

class LayarPengingat extends ConsumerStatefulWidget {
  const LayarPengingat({super.key});

  @override
  ConsumerState<LayarPengingat> createState() => _LayarPengingatState();
}

class _LayarPengingatState extends ConsumerState<LayarPengingat> {
  List<Pengingat> _dataTerakhir = [];

  @override
  Widget build(BuildContext context) {
    final pengingatAsync = ref.watch(pengingatProvider);
    final periodeAsync = ref.watch(periodeProvider);

    // Simpan data terakhir agar tidak kedip saat loading ulang
    pengingatAsync.whenData((data) => _dataTerakhir = data);

    return Scaffold(
      backgroundColor: Warna.kertas,
      appBar: AppBar(
        backgroundColor: Warna.kertas,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Warna.tinta),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Pengingat Kegiatan',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Warna.tinta),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _bukaFormTambah(context, ref, periodeAsync),
        backgroundColor: Warna.daun,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_alarm),
        label: const Text('Tambah Pengingat'),
      ),
      body: pengingatAsync.when(
        loading: () => _dataTerakhir.isEmpty
            ? const Center(child: CircularProgressIndicator(color: Warna.daun))
            : _daftarPengingat(context, _dataTerakhir),
        error: (e, _) => Center(child: Text('Terjadi kesalahan: $e')),
        data: (list) => list.isEmpty
            ? _Kosong(onTambah: () => _bukaFormTambah(context, ref, periodeAsync))
            : _daftarPengingat(context, list),
      ),
    );
  }

  Widget _daftarPengingat(BuildContext context, List<Pengingat> list) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      itemCount: list.length,
      itemBuilder: (_, i) => _KartuPengingat(
        data: list[i],
        onHapus: () => _hapus(context, list[i]),
      ),
    );
  }

  void _bukaFormTambah(BuildContext context, WidgetRef ref, AsyncValue<List<Periode>> periodeAsync) async {
    final izinOk = await NotifikasiService.mintaIzin();
    if (!izinOk && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Izin notifikasi diperlukan untuk mengaktifkan pengingat'),
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    final periodeList = periodeAsync.asData?.value ?? [];
    if (!context.mounted) return;

    // Gunakan timestamp sebagai notifId agar unik dan tidak bentrok
    final idNotif = DateTime.now().millisecondsSinceEpoch % 100000;

    final hasil = await showModalBottomSheet<_DataPengingat>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _FormPengingat(
        periodeList: periodeList,
        idBerikut: idNotif,
      ),
    );

    if (hasil != null && context.mounted) {
      // Simpan ke Firestore
      final pengingat = Pengingat(
        id: '',
        kegiatan: hasil.kegiatan,
        tanggal: hasil.tanggal,
        namaLahan: hasil.namaLahan,
        catatan: hasil.catatan,
        notifId: hasil.id,
      );
      unawaited(tambahPengingat(pengingat));

      // Jadwalkan notifikasi lokal
      await NotifikasiService.jadwalkan(
        id: hasil.id,
        judul: 'Pengingat: ${hasil.kegiatan}',
        isi: '${hasil.namaLahan}  ${tanggalPanjang(hasil.tanggal)}',
        tanggal: hasil.tanggal,
      );

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Pengingat "${hasil.kegiatan}" ditambahkan'),
            backgroundColor: Warna.daun,
          ),
        );
      }
    }
  }

  Future<void> _hapus(BuildContext context, Pengingat data) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus pengingat?'),
        content: Text(
          '"${data.kegiatan}" pada ${tanggalPanjang(data.tanggal)} akan dihapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal', style: TextStyle(color: Warna.kulit2)),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Hapus', style: TextStyle(color: Warna.bahaya)),
          ),
        ],
      ),
    );
    if (ok == true) {
      await NotifikasiService.batalkan(data.notifId);
      unawaited(hapusPengingat(data.id));
    }
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// FORM TAMBAH PENGINGAT (BottomSheet)
// ══════════════════════════════════════════════════════════════════════════════

class _FormPengingat extends StatefulWidget {
  final List<Periode> periodeList;
  final int idBerikut;

  const _FormPengingat({required this.periodeList, required this.idBerikut});

  @override
  State<_FormPengingat> createState() => _FormPengingatState();
}

class _FormPengingatState extends State<_FormPengingat> {
  String _kegiatan = _daftarKegiatanPengingat.first;
  DateTime _tanggal = DateTime.now().add(const Duration(days: 1));
  Periode? _periodeTerpilih;
  final _catatanCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.periodeList.isNotEmpty) {
      _periodeTerpilih = widget.periodeList.first;
    }
  }

  @override
  void dispose() {
    _catatanCtrl.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      locale: const Locale('id'),
    );
    if (hasil != null) setState(() => _tanggal = hasil);
  }

  void _simpan() {
    final namaLahan = _periodeTerpilih?.lahanNama ?? 'Lahan tidak dipilih';
    Navigator.of(context).pop(
      _DataPengingat(
        id: widget.idBerikut,
        kegiatan: _kegiatan,
        tanggal: _tanggal,
        namaLahan: namaLahan,
        catatan: _catatanCtrl.text.trim().isEmpty ? null : _catatanCtrl.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      padding: EdgeInsets.only(
        left: 20, right: 20, top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: Warna.kabupaten,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Tambah Pengingat',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Warna.tinta),
            ),
            const SizedBox(height: 20),

            // Jenis kegiatan
            _Label2('Kegiatan'),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              initialValue: _kegiatan,
              decoration: _deko('Pilih jenis kegiatan'),
              items: _daftarKegiatanPengingat
                  .map((k) => DropdownMenuItem(value: k, child: Text(k, style: const TextStyle(fontSize: 14))))
                  .toList(),
              onChanged: (v) { if (v != null) setState(() => _kegiatan = v); },
            ),
            const SizedBox(height: 16),

            // Lahan / periode
            if (widget.periodeList.isNotEmpty) ...[
              _Label2('Lahan'),
              const SizedBox(height: 6),
              DropdownButtonFormField<Periode>(
                initialValue: _periodeTerpilih,
                decoration: _deko('Pilih lahan'),
                items: widget.periodeList
                    .map((p) => DropdownMenuItem(
                  value: p,
                  child: Text(p.lahanNama, style: const TextStyle(fontSize: 14)),
                ))
                    .toList(),
                onChanged: (v) { if (v != null) setState(() => _periodeTerpilih = v); },
              ),
              const SizedBox(height: 16),
            ],

            // Tanggal
            _Label2('Tanggal pengingat'),
            const SizedBox(height: 6),
            InkWell(
              onTap: _pilihTanggal,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                decoration: BoxDecoration(
                  border: Border.all(color: Warna.kabupaten),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined, size: 18, color: Warna.kulit2),
                    const SizedBox(width: 10),
                    Text(
                      '${tanggalPanjang(_tanggal)} · pukul 07.00 WIB',
                      style: const TextStyle(fontSize: 14, color: Warna.tinta),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Catatan opsional
            _Label2('Catatan (opsional)'),
            const SizedBox(height: 6),
            TextFormField(
              controller: _catatanCtrl,
              decoration: _deko('Tambahkan detail kegiatan…'),
              maxLines: 2,
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _simpan,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Warna.daun,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text('Simpan Pengingat', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// KARTU PENGINGAT
// ══════════════════════════════════════════════════════════════════════════════

class _KartuPengingat extends StatelessWidget {
  final Pengingat data;
  final VoidCallback onHapus;

  const _KartuPengingat({required this.data, required this.onHapus});

  @override
  Widget build(BuildContext context) {
    final lewat = data.tanggal.isBefore(DateTime.now());

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: lewat ? Warna.kabupaten.withValues(alpha: 0.2) : Colors.white,
        border: Border.all(
          color: lewat ? Warna.kabupaten : Warna.daun.withValues(alpha: 0.4),
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              lewat ? Icons.check_circle_outline : Icons.alarm_outlined,
              color: lewat ? Warna.kulit2 : Warna.daun,
              size: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data.kegiatan,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: lewat ? Warna.kulit2 : Warna.tinta,
                      decoration: lewat ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${data.namaLahan} · ${tanggalPanjang(data.tanggal)} pukul 07.00',
                    style: const TextStyle(fontSize: 12, color: Warna.kulit2),
                  ),
                  if (data.catatan != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      data.catatan!,
                      style: const TextStyle(fontSize: 12, color: Warna.kulit2),
                    ),
                  ],
                  if (lewat) ...[
                    const SizedBox(height: 4),
                    const Text(
                      'Sudah lewat',
                      style: TextStyle(fontSize: 11, color: Warna.kulit2, fontStyle: FontStyle.italic),
                    ),
                  ],
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, size: 18, color: Warna.kulit2),
              onPressed: onHapus,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// DATA MODEL LOKAL & HELPER
// ══════════════════════════════════════════════════════════════════════════════

class _DataPengingat {
  final int id;
  final String kegiatan;
  final DateTime tanggal;
  final String namaLahan;
  final String? catatan;

  const _DataPengingat({
    required this.id,
    required this.kegiatan,
    required this.tanggal,
    required this.namaLahan,
    this.catatan,
  });
}

class _Kosong extends StatelessWidget {
  final VoidCallback onTambah;
  const _Kosong({required this.onTambah});

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.alarm_outlined, size: 56, color: Warna.kabupaten),
          const SizedBox(height: 16),
          const Text(
            'Belum ada pengingat',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Warna.tinta),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          const Text(
            'Tambahkan pengingat agar tidak lupa jadwal kegiatan di lahan.',
            style: TextStyle(fontSize: 13, color: Warna.kulit2),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: onTambah,
            style: ElevatedButton.styleFrom(
              backgroundColor: Warna.daun,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            icon: const Icon(Icons.add_alarm, size: 18),
            label: const Text('Tambah Pengingat Pertama'),
          ),
        ],
      ),
    ),
  );
}

class _Label2 extends StatelessWidget {
  final String teks;
  const _Label2(this.teks);
  @override
  Widget build(BuildContext context) => Text(
    teks,
    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Warna.kulit2),
  );
}

InputDecoration _deko(String hint) => InputDecoration(
  hintText: hint,
  hintStyle: const TextStyle(color: Warna.kulit2, fontSize: 14),
  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Warna.kabupaten)),
  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Warna.kabupaten)),
  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Warna.daun, width: 1.5)),
);