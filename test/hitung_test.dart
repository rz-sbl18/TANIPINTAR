import 'package:flutter_test/flutter_test.dart';
import 'package:tanipintar_app/core/format.dart';
import 'package:tanipintar_app/core/hitung.dart';

void main() {
  test('luas: 100 bata = 1.400 m2', () => expect(Hitung.luasM2(100), 1400));

  test('upah: 2 orang x 1 hari x Rp80.000 = Rp160.000', () {
    expect(Hitung.upah(orang: 2, hari: 1, upahSehari: 80000), 160000);
  });

  test('sisa anggaran: 1.500.000 - 820.000 = 680.000', () {
    expect(Hitung.sisaAnggaran(1500000, 820000), 680000);
  });

  test('padi: 24 karung, pemilik 1 dari 3 = 8 karung, penggarap 16', () {
    final pemilik = Hitung.bagianPemilikKarung(24);
    expect(pemilik, 8);
    expect(24 - pemilik, 16);
  });

  test('ubi: penjualan Super + To lalu potongan bandar = Rp10.000.000', () {
    final total = Hitung.nilaiGrade(3200, 2200) + Hitung.nilaiGrade(1800, 1800);
    expect(total, 10280000);
    expect(Hitung.uangDiterima(total, 280000), 10000000);
  });

  test('ubi: hasil jual 10 juta, biaya 4 juta -> pemilik 2,5 juta, penggarap 7,5 juta, untung 3,5 juta', () {
    final pemilik = Hitung.bagianPemilikUang(10000000, 4000000);
    final penggarap = Hitung.bagianPenggarap(10000000, pemilik);
    expect(pemilik, 2500000);
    expect(penggarap, 7500000);
    expect(Hitung.perkiraanUntung(penggarap, 4000000), 3500000);
  });

  test('ubi: bila rugi, bagian pemilik 0', () {
    expect(Hitung.bagianPemilikUang(3000000, 4000000), 0);
    expect(Hitung.bagianPemilikUang(4000000, 4000000), 0);
  });

  test('format rupiah dan tanggal', () {
    expect(rupiah(10000000), 'Rp10.000.000');
    expect(rupiah(160000), 'Rp160.000');
    expect(rupiah(0), 'Rp0');
    expect(rupiah(-500000), '-Rp500.000');
    expect(tanggalPanjang(DateTime(2026, 11, 18)), 'Rabu, 18 November 2026');
  });
}
