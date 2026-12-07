/// Semua rumus uang dan hasil. Uang selalu bilangan bulat (Rupiah), berat dalam kg.
/// Aturan mengikuti Tahap 1 dan 2 yang sudah disetujui.
class Hitung {
  static const int m2PerBata = 14; // 1 bata = 14 m2 (dapat diubah nanti)

  static int luasM2(int bata) => bata * m2PerBata;

  /// Upah = orang x hari x upah sehari.
  static int upah({required int orang, required int hari, required int upahSehari}) =>
      orang * hari * upahSehari;

  static int totalBiaya(Iterable<int> biaya) => biaya.fold(0, (a, b) => a + b);

  static int sisaAnggaran(int anggaran, int sudahKeluar) => anggaran - sudahKeluar;

  /// Padi: pemilik mendapat 1 dari 3 karung (gabah basah). Bisa pecahan bila tidak habis dibagi.
  static double bagianPemilikKarung(int totalKarung, {int pembilang = 1, int penyebut = 3}) =>
      totalKarung * pembilang / penyebut;

  static int nilaiGrade(int kg, int hargaPerKg) => kg * hargaPerKg;

  static int uangDiterima(int totalSebelumPotongan, int potonganBandar) =>
      totalSebelumPotongan - potonganBandar;

  /// Ubi: pemilik mendapat 1/4 dari hasil jual (sudah setelah potongan bandar).
  /// Biaya tidak dikurangkan sebelum dibagi. Bila hasil bersih (jual - biaya) nol atau rugi, bagian pemilik 0.
  static int bagianPemilikUang(int hasilJual, int totalBiaya, {int pembilang = 1, int penyebut = 4}) {
    if (hasilJual - totalBiaya <= 0) return 0;
    return hasilJual * pembilang ~/ penyebut;
  }

  static int bagianPenggarap(int hasilJual, int bagianPemilik) => hasilJual - bagianPemilik;

  /// Perkiraan untung penggarap = bagian penggarap - semua biaya (penggarap menanggung biaya).
  static int perkiraanUntung(int bagianPenggarap, int totalBiaya) => bagianPenggarap - totalBiaya;

  /// Perkiraan untung umum = total pendapatan - total biaya.
  /// Hasilnya bisa negatif (rugi). Selalu ditampilkan sebagai estimasi.
  static int perkiraanUntungPendapatan({
    required int totalPendapatan,
    required int totalBiaya,
  }) =>
      totalPendapatan - totalBiaya;
}