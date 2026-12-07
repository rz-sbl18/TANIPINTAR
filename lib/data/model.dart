import 'package:cloud_firestore/cloud_firestore.dart';

String _angka(double v) =>
    v == v.roundToDouble() ? v.toInt().toString() : v.toString().replaceAll('.', ',');

class Lahan {
  final String id;
  final String nama;
  final double luasBata;
  final String penguasaan;

  const Lahan({
    required this.id,
    required this.nama,
    required this.luasBata,
    required this.penguasaan,
  });

  double get luasM2 => luasBata * 14;
  String get luasTeks => '${_angka(luasBata)} bata (${_angka(luasM2)} m²)';
  String get labelPenguasaan => switch (penguasaan) {
    'sewa' => 'Sewa',
    'bagi' => 'Bagi hasil',
    _ => 'Milik sendiri',
  };

  Map<String, dynamic> toMap() => {
    'nama': nama,
    'luasBata': luasBata,
    'penguasaan': penguasaan,
    'terhapus': false,
    'dibuat': Timestamp.now(),
  };

  /// Untuk update — tidak overwrite dibuat dan terhapus
  Map<String, dynamic> toMapEdit() => {
    'nama': nama,
    'luasBata': luasBata,
    'penguasaan': penguasaan,
  };

  factory Lahan.dariDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return Lahan(
      id: d.id,
      nama: (m['nama'] as String?) ?? '',
      luasBata: (m['luasBata'] as num?)?.toDouble() ?? 0,
      penguasaan: (m['penguasaan'] as String?) ?? 'milik',
    );
  }
}

class Periode {
  final String id;
  final String lahanId;
  final String lahanNama;
  final String komoditas;
  final String varietas;
  final DateTime tanggalMulai;
  final int anggaran;
  final String status;

  const Periode({
    required this.id,
    required this.lahanId,
    required this.lahanNama,
    required this.komoditas,
    required this.varietas,
    required this.tanggalMulai,
    required this.anggaran,
    required this.status,
  });

  String get labelKomoditas => komoditas == 'ubi' ? 'Ubi jalar' : 'Padi';
  int get anggaranAwal => anggaran;

  String get namaMusim {
    const bulan = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
    ];
    return '${bulan[tanggalMulai.month]} ${tanggalMulai.year}';
  }

  DateTime get mulai => tanggalMulai;

  Map<String, dynamic> toMap() => {
    'lahanId': lahanId,
    'lahanNama': lahanNama,
    'komoditas': komoditas,
    'varietas': varietas,
    'tanggalMulai': Timestamp.fromDate(tanggalMulai),
    'anggaran': anggaran,
    'status': status,
    'terhapus': false,
    'dibuat': Timestamp.now(),
  };

  factory Periode.dariDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return Periode(
      id: d.id,
      lahanId: (m['lahanId'] as String?) ?? '',
      lahanNama: (m['lahanNama'] as String?) ?? '',
      komoditas: (m['komoditas'] as String?) ?? 'padi',
      varietas: (m['varietas'] as String?) ?? '',
      tanggalMulai:
      (m['tanggalMulai'] as Timestamp?)?.toDate() ?? DateTime.now(),
      anggaran: (m['anggaran'] as num?)?.toInt() ?? 0,
      status: (m['status'] as String?) ?? 'berjalan',
    );
  }
}

const List<String> jenisBiayaList = [
  'Bibit',
  'Pupuk',
  'Obat semprot',
  'Upah',
  'Bajak',
  'Tanam',
  'Rambas',
  'Panen',
  'Sewa lahan',
  'Lainnya',
];

class Biaya {
  final String id;
  final String periodeId;
  final String jenis;
  final int jumlah;
  final DateTime tanggal;
  final String catatan;
  final int? upahOrang;
  final int? upahHari;
  final int? upahSehari;

  const Biaya({
    required this.id,
    required this.periodeId,
    required this.jenis,
    required this.jumlah,
    required this.tanggal,
    this.catatan = '',
    this.upahOrang,
    this.upahHari,
    this.upahSehari,
  });

  Map<String, dynamic> toMap() {
    final m = <String, dynamic>{
      'periodeId': periodeId,
      'jenis': jenis,
      'jumlah': jumlah,
      'tanggal': Timestamp.fromDate(tanggal),
      'catatan': catatan,
      'terhapus': false,
      'dibuat': Timestamp.now(),
    };
    if (upahOrang != null) m['upahOrang'] = upahOrang;
    if (upahHari != null) m['upahHari'] = upahHari;
    if (upahSehari != null) m['upahSehari'] = upahSehari;
    return m;
  }

  /// Untuk update — tidak overwrite dibuat dan terhapus
  Map<String, dynamic> toMapEdit() {
    final m = <String, dynamic>{
      'jenis': jenis,
      'jumlah': jumlah,
      'tanggal': Timestamp.fromDate(tanggal),
      'catatan': catatan,
    };
    if (upahOrang != null) m['upahOrang'] = upahOrang;
    if (upahHari != null) m['upahHari'] = upahHari;
    if (upahSehari != null) m['upahSehari'] = upahSehari;
    return m;
  }

  factory Biaya.dariDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return Biaya(
      id: d.id,
      periodeId: (m['periodeId'] as String?) ?? '',
      jenis: (m['jenis'] as String?) ?? 'Lainnya',
      jumlah: (m['jumlah'] as num?)?.toInt() ?? 0,
      tanggal: (m['tanggal'] as Timestamp?)?.toDate() ?? DateTime.now(),
      catatan: (m['catatan'] as String?) ?? '',
      upahOrang: (m['upahOrang'] as num?)?.toInt(),
      upahHari: (m['upahHari'] as num?)?.toInt(),
      upahSehari: (m['upahSehari'] as num?)?.toInt(),
    );
  }
}

class Panen {
  final String id;
  final String periodeId;
  final String komoditas;
  final DateTime tanggal;
  final String catatan;

  final double? beratKg;
  final int? karung;
  final double? beratSuper;
  final double? beratTo;
  final double? beratOut;

  const Panen({
    required this.id,
    required this.periodeId,
    required this.komoditas,
    required this.tanggal,
    this.catatan = '',
    this.beratKg,
    this.karung,
    this.beratSuper,
    this.beratTo,
    this.beratOut,
  });

  double get beratTerjual {
    if (komoditas == 'padi') return beratKg ?? 0;
    return (beratSuper ?? 0) + (beratTo ?? 0);
  }

  Map<String, dynamic> toMap() {
    final m = <String, dynamic>{
      'periodeId': periodeId,
      'komoditas': komoditas,
      'tanggal': Timestamp.fromDate(tanggal),
      'catatan': catatan,
      'terhapus': false,
      'dibuat': Timestamp.now(),
    };
    if (beratKg != null) m['beratKg'] = beratKg;
    if (karung != null) m['karung'] = karung;
    if (beratSuper != null) m['beratSuper'] = beratSuper;
    if (beratTo != null) m['beratTo'] = beratTo;
    if (beratOut != null) m['beratOut'] = beratOut;
    return m;
  }

  /// Untuk update — tidak overwrite dibuat dan terhapus
  Map<String, dynamic> toMapEdit() {
    final m = <String, dynamic>{
      'tanggal': Timestamp.fromDate(tanggal),
      'catatan': catatan,
    };
    if (beratKg != null) m['beratKg'] = beratKg;
    if (karung != null) m['karung'] = karung;
    if (beratSuper != null) m['beratSuper'] = beratSuper;
    if (beratTo != null) m['beratTo'] = beratTo;
    if (beratOut != null) m['beratOut'] = beratOut;
    return m;
  }

  factory Panen.dariDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return Panen(
      id: d.id,
      periodeId: (m['periodeId'] as String?) ?? '',
      komoditas: (m['komoditas'] as String?) ?? 'padi',
      tanggal: (m['tanggal'] as Timestamp?)?.toDate() ?? DateTime.now(),
      catatan: (m['catatan'] as String?) ?? '',
      beratKg: (m['beratKg'] as num?)?.toDouble(),
      karung: (m['karung'] as num?)?.toInt(),
      beratSuper: (m['beratSuper'] as num?)?.toDouble(),
      beratTo: (m['beratTo'] as num?)?.toDouble(),
      beratOut: (m['beratOut'] as num?)?.toDouble(),
    );
  }
}

class Penjualan {
  final String id;
  final String periodeId;
  final String komoditas;
  final DateTime tanggal;
  final int totalUang;
  final String catatan;

  const Penjualan({
    required this.id,
    required this.periodeId,
    required this.komoditas,
    required this.tanggal,
    required this.totalUang,
    this.catatan = '',
  });

  Map<String, dynamic> keMap() =>
      {
        'periodeId': periodeId,
        'komoditas': komoditas,
        'tanggal': Timestamp.fromDate(tanggal),
        'totalUang': totalUang,
        'catatan': catatan,
        'terhapus': false,
        'dibuat': Timestamp.now(),
      };

  /// Untuk update — tidak overwrite dibuat dan terhapus
  Map<String, dynamic> keMapEdit() =>
      {
        'tanggal': Timestamp.fromDate(tanggal),
        'totalUang': totalUang,
        'catatan': catatan,
      };

  factory Penjualan.dariMap(String id, Map<String, dynamic> m) {
    final rawTanggal = m['tanggal'];
    DateTime parsedTanggal = DateTime.now();
    if (rawTanggal is Timestamp) {
      parsedTanggal = rawTanggal.toDate();
    } else if (rawTanggal is String) {
      parsedTanggal = DateTime.tryParse(rawTanggal) ?? DateTime.now();
    }
    return Penjualan(
      id: id,
      periodeId: (m['periodeId'] as String?) ?? '',
      komoditas: (m['komoditas'] as String?) ?? 'padi',
      tanggal: parsedTanggal,
      totalUang: (m['totalUang'] as num?)?.toInt() ?? 0,
      catatan: (m['catatan'] as String?) ?? '',
    );
  }
}

// ─── Pengingat ────────────────────────────────────────────────────────────────

class Pengingat {
  final String id;
  final String kegiatan;
  final DateTime tanggal;
  final String namaLahan;
  final String? catatan;
  final int notifId; // ID untuk flutter_local_notifications

  const Pengingat({
    required this.id,
    required this.kegiatan,
    required this.tanggal,
    required this.namaLahan,
    this.catatan,
    required this.notifId,
  });

  Map<String, dynamic> keMap() => {
    'kegiatan': kegiatan,
    'tanggal': Timestamp.fromDate(tanggal),
    'namaLahan': namaLahan,
    if (catatan != null && catatan!.isNotEmpty) 'catatan': catatan,
    'notifId': notifId,
    'terhapus': false,
    'dibuat': Timestamp.now(),
  };

  factory Pengingat.dariDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return Pengingat(
      id: d.id,
      kegiatan: (m['kegiatan'] as String?) ?? '',
      tanggal: (m['tanggal'] as Timestamp?)?.toDate() ?? DateTime.now(),
      namaLahan: (m['namaLahan'] as String?) ?? '',
      catatan: m['catatan'] as String?,
      notifId: (m['notifId'] as num?)?.toInt() ?? 0,
    );
  }
}

// ─── Jurnal ───────────────────────────────────────────────────────────────────

class JurnalAktivitas {
  final String id;
  final String periodeId;
  final DateTime tanggal;
  final String jenisKegiatan; // kode internal
  final String labelKegiatan; // teks yang ditampilkan
  final String? dosis;        // opsional, untuk pemupukan/penyemprotan
  final String? catatan;      // opsional, selalu tersedia
  final bool terhapus;

  const JurnalAktivitas({
    required this.id,
    required this.periodeId,
    required this.tanggal,
    required this.jenisKegiatan,
    required this.labelKegiatan,
    this.dosis,
    this.catatan,
    this.terhapus = false,
  });

  factory JurnalAktivitas.dariDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return JurnalAktivitas(
      id: doc.id,
      periodeId: d['periodeId'] as String,
      tanggal: (d['tanggal'] as Timestamp).toDate(),
      jenisKegiatan: d['jenisKegiatan'] as String,
      labelKegiatan: d['labelKegiatan'] as String,
      dosis: d['dosis'] as String?,
      catatan: d['catatan'] as String?,
      terhapus: d['terhapus'] as bool? ?? false,
    );
  }

  Map<String, dynamic> keMap() => {
    'periodeId': periodeId,
    'tanggal': Timestamp.fromDate(tanggal),
    'jenisKegiatan': jenisKegiatan,
    'labelKegiatan': labelKegiatan,
    if (dosis != null && dosis!.isNotEmpty) 'dosis': dosis,
    if (catatan != null && catatan!.isNotEmpty) 'catatan': catatan,
    'terhapus': false, // selalu false saat simpan/ubah
  };
}