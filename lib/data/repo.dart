import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/notifikasi_ui.dart';
import 'model.dart';

CollectionReference<Map<String, dynamic>> _koleksi(String nama) {
  final uid = FirebaseAuth.instance.currentUser!.uid;
  return FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .collection(nama);
}

CollectionReference<Map<String, dynamic>> _subkoleksi(
    String induk, String idInduk, String nama) {
  final uid = FirebaseAuth.instance.currentUser!.uid;
  return FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .collection(induk)
      .doc(idInduk)
      .collection(nama);
}

String idBaru(String koleksi) => _koleksi(koleksi).doc().id;

String idBaruSub(String induk, String idInduk, String nama) =>
    _subkoleksi(induk, idInduk, nama).doc().id;

// ─── Status Sinkronisasi (belum terkirim ke server) ───────────────────────────

/// Mengembalikan true bila ada dokumen utama (lahan/periode/jurnal/pengingat)
/// yang masih berada di antrean lokal dan belum terkirim ke server Firestore.
final adaDataBelumTerkirimProvider = StreamProvider.autoDispose<bool>((ref) {
  final auth = ref.watch(authProvider);
  final uid = auth.asData?.value?.uid ?? FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) return Stream.value(false);

  final userDoc = FirebaseFirestore.instance.collection('users').doc(uid);
  final namaKoleksi = ['lahan', 'periode', 'jurnal', 'pengingat'];
  final controller = StreamController<bool>();
  final status = <String, bool>{};
  final subs = <StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>[];
  final subPeriode = <String, List<StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>>{};

  void pancarkan() {
    if (!controller.isClosed) {
      controller.add(status.values.any((v) => v));
    }
  }

  for (final k in namaKoleksi) {
    status[k] = false;
    subs.add(
      userDoc
          .collection(k)
          .snapshots(includeMetadataChanges: true)
          .listen((snap) {
        final pending = snap.metadata.hasPendingWrites;
        var berubah = status[k] != pending;
        status[k] = pending;

        if (k == 'periode') {
          final idAktif = snap.docs.map((d) => d.id).toSet();
          for (final idLama in subPeriode.keys.toList()) {
            if (!idAktif.contains(idLama)) {
              for (final s in subPeriode.remove(idLama)!) {
                s.cancel();
              }
              for (final sub in ['biaya', 'panen', 'penjualan']) {
                if (status.remove('$idLama/$sub') == true) berubah = true;
              }
            }
          }
          for (final id in idAktif) {
            if (!subPeriode.containsKey(id)) {
              final daftarSub = <StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>[];
              for (final sub in ['biaya', 'panen', 'penjualan']) {
                final kunci = '$id/$sub';
                status[kunci] = false;
                daftarSub.add(
                  userDoc
                      .collection('periode')
                      .doc(id)
                      .collection(sub)
                      .snapshots(includeMetadataChanges: true)
                      .listen((subSnap) {
                    final subPending = subSnap.metadata.hasPendingWrites;
                    if (status[kunci] != subPending) {
                      status[kunci] = subPending;
                      pancarkan();
                    }
                  }, onError: (_) {}),
                );
              }
              subPeriode[id] = daftarSub;
            }
          }
        }

        if (berubah) pancarkan();
      }, onError: (_) {}),
    );
  }
  controller.add(false);

  ref.onDispose(() {
    for (final s in subs) {
      s.cancel();
    }
    for (final daftar in subPeriode.values) {
      for (final s in daftar) {
        s.cancel();
      }
    }
    controller.close();
  });

  return controller.stream.distinct();
});

// ─── Auth ─────────────────────────────────────────────────────────────────────

final authProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.authStateChanges();
});

// ─── Lahan ───────────────────────────────────────────────────────────────────

Future<void> simpanLahan(Lahan l) {
  return _koleksi('lahan').doc(l.id).set(l.toMap()).catchError((Object e) {
    laporGagalSimpan('menyimpan lahan', e);
  });
}

Future<void> editLahan(Lahan l) {
  return _koleksi('lahan')
      .doc(l.id)
      .update(l.toMapEdit())
      .catchError((Object e) {
    laporGagalSimpan('mengubah lahan', e);
  });
}

Future<void> hapusLahan(String id) {
  return _koleksi('lahan')
      .doc(id)
      .update({'terhapus': true})
      .catchError((Object e) {
    laporGagalSimpan('menghapus lahan', e);
  });
}

final lahanProvider = StreamProvider.autoDispose<List<Lahan>>((ref) {
  if (FirebaseAuth.instance.currentUser == null) return Stream.value([]);
  return _koleksi('lahan')
      .where('terhapus', isEqualTo: false)
      .orderBy('dibuat')
      .snapshots()
      .map((s) => s.docs.map((d) => Lahan.dariDoc(d)).toList());
});

// ─── Periode ─────────────────────────────────────────────────────────────────

Future<void> simpanPeriode(Periode p) {
  return _koleksi('periode').doc(p.id).set(p.toMap()).catchError((Object e) {
    laporGagalSimpan('menyimpan musim', e);
  });
}

final periodeProvider = StreamProvider<List<Periode>>((ref) {
  if (FirebaseAuth.instance.currentUser == null) return Stream.value([]);
  return _koleksi('periode')
      .where('terhapus', isEqualTo: false)
      .orderBy('dibuat', descending: true)
      .snapshots()
      .map((s) => s.docs.map((d) => Periode.dariDoc(d)).toList());
});

final periodeBerjalanProvider =
StreamProvider.autoDispose<List<Periode>>((ref) {
  ref.keepAlive();
  if (FirebaseAuth.instance.currentUser == null) return Stream.value([]);
  return _koleksi('periode')
      .where('terhapus', isEqualTo: false)
      .where('status', isEqualTo: 'berjalan')
      .snapshots()
      .map((s) {
    final daftar = s.docs.map((d) => Periode.dariDoc(d)).toList();
    daftar.sort((a, b) => b.tanggalMulai.compareTo(a.tanggalMulai));
    return daftar;
  });
});

// ─── Biaya ───────────────────────────────────────────────────────────────────

Future<void> simpanBiaya(Biaya b) {
  return _subkoleksi('periode', b.periodeId, 'biaya')
      .doc(b.id)
      .set(b.toMap())
      .catchError((Object e) {
    laporGagalSimpan('menyimpan biaya', e);
  });
}

Future<void> editBiaya(Biaya b) {
  return _subkoleksi('periode', b.periodeId, 'biaya')
      .doc(b.id)
      .update(b.toMapEdit())
      .catchError((Object e) {
    laporGagalSimpan('mengubah biaya', e);
  });
}

Future<void> hapusBiaya(String periodeId, String id) {
  return _subkoleksi('periode', periodeId, 'biaya')
      .doc(id)
      .update({'terhapus': true})
      .catchError((Object e) {
    laporGagalSimpan('menghapus biaya', e);
  });
}

final biayaProvider =
StreamProvider.family<List<Biaya>, String>((ref, periodeId) {
  if (FirebaseAuth.instance.currentUser == null) return Stream.value([]);
  return _subkoleksi('periode', periodeId, 'biaya')
      .where('terhapus', isEqualTo: false)
      .orderBy('tanggal', descending: true)
      .snapshots()
      .map((s) => s.docs.map((d) => Biaya.dariDoc(d)).toList());
});

int totalBiayaDaftar(List<Biaya> daftar) =>
    daftar.fold<int>(0, (total, b) => total + b.jumlah);

final periodeSelesaiProvider = StreamProvider.autoDispose<List<Periode>>((ref) {
  final auth = ref.watch(authProvider);
  final uid = auth.asData?.value?.uid;
  if (uid == null) return const Stream.empty();
  return FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .collection('periode')
      .where('terhapus', isEqualTo: false)
      .where('status', isEqualTo: 'selesai')
      .orderBy('tanggalSelesai', descending: true)
      .snapshots()
      .map((s) => s.docs.map((d) => Periode.dariDoc(d)).toList());
});

// Tandai musim sebagai selesai
Future<void> selesaikanPeriode(String periodeId) async {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) return;
  unawaited(
    FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('periode')
        .doc(periodeId)
        .update({
      'status': 'selesai',
      'tanggalSelesai': Timestamp.fromDate(DateTime.now()),
    }).catchError((Object e) {
      laporGagalSimpan('menyelesaikan musim', e);
    }),
  );
}
// ─── Panen ───────────────────────────────────────────────────────────────────

Future<void> simpanPanen(Panen p) {
  return _subkoleksi('periode', p.periodeId, 'panen')
      .doc(p.id)
      .set(p.toMap())
      .catchError((Object e) {
    laporGagalSimpan('menyimpan panen', e);
  });
}

Future<void> editPanen(Panen p) {
  return _subkoleksi('periode', p.periodeId, 'panen')
      .doc(p.id)
      .update(p.toMapEdit())
      .catchError((Object e) {
    laporGagalSimpan('mengubah panen', e);
  });
}

Future<void> hapusPanen(String periodeId, String id) {
  return _subkoleksi('periode', periodeId, 'panen')
      .doc(id)
      .update({'terhapus': true})
      .catchError((Object e) {
    laporGagalSimpan('menghapus panen', e);
  });
}

final panenProvider =
StreamProvider.family<List<Panen>, String>((ref, periodeId) {
  if (FirebaseAuth.instance.currentUser == null) return Stream.value([]);
  return _subkoleksi('periode', periodeId, 'panen')
      .where('terhapus', isEqualTo: false)
      .orderBy('tanggal', descending: true)
      .snapshots()
      .map((s) => s.docs.map((d) => Panen.dariDoc(d)).toList());
});

double totalBeratPanen(List<Panen> daftar) =>
    daftar.fold<double>(0.0, (total, p) => total + p.beratTerjual);

// ─── Penjualan ───────────────────────────────────────────────────────────────

Future<void> simpanPenjualan(Penjualan p) {
  return _subkoleksi('periode', p.periodeId, 'penjualan')
      .doc(p.id)
      .set(p.keMap())
      .catchError((Object e) {
    laporGagalSimpan('menyimpan penjualan', e);
  });
}

Future<void> editPenjualan(Penjualan p) {
  return _subkoleksi('periode', p.periodeId, 'penjualan')
      .doc(p.id)
      .update(p.keMapEdit())
      .catchError((Object e) {
    laporGagalSimpan('mengubah penjualan', e);
  });
}

Future<void> hapusPenjualan(String periodeId, String id) {
  return _subkoleksi('periode', periodeId, 'penjualan')
      .doc(id)
      .update({'terhapus': true})
      .catchError((Object e) {
    laporGagalSimpan('menghapus penjualan', e);
  });
}

final penjualanProvider =
StreamProvider.family<List<Penjualan>, String>((ref, periodeId) {
  if (FirebaseAuth.instance.currentUser == null) return Stream.value([]);
  return _subkoleksi('periode', periodeId, 'penjualan')
      .where('terhapus', isEqualTo: false)
      .orderBy('tanggal', descending: true)
      .snapshots()
      .map((s) => s.docs
      .map((d) => Penjualan.dariMap(d.id, d.data()))
      .toList());
});

// Stream jurnal per periode
// Gunakan currentUser langsung (sudah tersedia dari cache) agar tidak
// menunggu authStateChanges stream — mencegah data kosong saat app baru dibuka
final jurnalProvider = StreamProvider.family<List<JurnalAktivitas>, String>((ref, periodeId) {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) return const Stream.empty();
  return FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .collection('jurnal')
      .where('periodeId', isEqualTo: periodeId)
      .where('terhapus', isEqualTo: false)
      .orderBy('tanggal', descending: true)
      .snapshots()
      .map((s) => s.docs.map((d) => JurnalAktivitas.dariDoc(d)).toList());
});

// Tambah jurnal baru
Future<void> tambahJurnal(JurnalAktivitas j) async {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) return;
  // Tidak menunggu server agar tidak macet saat offline (ditulis ke antrean lokal).
  unawaited(FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .collection('jurnal')
      .doc()
      .set(j.keMap())
      .catchError((Object e) => laporGagalSimpan('menyimpan jurnal', e)));
}

// Ubah jurnal
Future<void> ubahJurnal(JurnalAktivitas j) async {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) return;
  unawaited(FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .collection('jurnal')
      .doc(j.id)
      .update(j.keMap())
      .catchError((Object e) => laporGagalSimpan('mengubah jurnal', e)));
}

// Hapus jurnal (soft delete)
Future<void> hapusJurnal(String id) async {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) return;
  unawaited(
    FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('jurnal')
        .doc(id)
        .update({'terhapus': true}).catchError((Object e) {
      laporGagalSimpan('menghapus jurnal', e);
    }),
  );
}

int totalPenjualan(List<Penjualan> daftar) =>
    daftar.fold<int>(0, (total, p) => total + p.totalUang);

// ─── Pengingat ────────────────────────────────────────────────────────────────

// Stream semua pengingat milik user (lintas periode)
final pengingatProvider = StreamProvider<List<Pengingat>>((ref) {
  ref.keepAlive();
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) return const Stream.empty();
  return FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .collection('pengingat')
      .where('terhapus', isEqualTo: false)
      .orderBy('tanggal')
      .snapshots()
      .map((s) => s.docs.map((d) => Pengingat.dariDoc(d)).toList());
});

Future<String> tambahPengingat(Pengingat p) async {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) return '';
  final ref = FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .collection('pengingat')
      .doc();
  // Tidak menunggu server agar tidak macet saat offline.
  unawaited(ref
      .set(p.keMap())
      .catchError((Object e) => laporGagalSimpan('menyimpan pengingat', e)));
  return ref.id;
}

Future<void> hapusPengingat(String id) async {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) return;
  unawaited(
    FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('pengingat')
        .doc(id)
        .update({'terhapus': true}).catchError((Object e) {
      laporGagalSimpan('menghapus pengingat', e);
    }),
  );
}
