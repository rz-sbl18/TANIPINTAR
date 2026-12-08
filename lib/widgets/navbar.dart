import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../core/tema.dart';

class _Item {
  final IconData ikon;
  final String nama;
  const _Item(this.ikon, this.nama);
}

const _items = [
  _Item(Icons.home_rounded,       'Beranda'),
  _Item(Icons.check_box_rounded,  'Kegiatan'),
  _Item(Icons.add_rounded,        'Catat'),
  _Item(Icons.bar_chart_rounded,  'Laporan'),
  _Item(Icons.grass_rounded,      'Lahan'),
];

/// Bottom nav 5 menu. Index 2 (Catat) tampil sebagai FAB bulat gelap.
class NavbarBawah extends StatelessWidget {
  final int terpilih;
  final ValueChanged<int> saatDipilih;

  const NavbarBawah({
    super.key,
    required this.terpilih,
    required this.saatDipilih,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Warna.tinta.withValues(alpha: 0.09)),
        ),
        boxShadow: [
          BoxShadow(
            color: Warna.tinta.withValues(alpha: 0.06),
            blurRadius: 24,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              for (var i = 0; i < _items.length; i++)
                _NavItem(
                  item: _items[i],
                  aktif: i == terpilih,
                  isFab: i == 2,
                  onTap: () => saatDipilih(i),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final _Item item;
  final bool aktif;
  final bool isFab;
  final VoidCallback onTap;

  const _NavItem({
    required this.item,
    required this.aktif,
    required this.isFab,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (isFab) {
      return Expanded(
        child: Semantics(
          button: true,
          label: item.nama,
          child: GestureDetector(
            onTap: onTap,
            child: Center(
              child: Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Warna.tinta,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Warna.tinta.withValues(alpha: 0.28),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(Icons.add_rounded,
                    color: Colors.white, size: 26),
              ),
            ),
          ),
        ),
      );
    }

    final warnaTeks = aktif ? Warna.daun : Warna.kulit2;

    return Expanded(
      child: Semantics(
        button: true,
        selected: aktif,
        label: item.nama,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            height: 64,
            child: Stack(
              alignment: Alignment.topCenter,
              children: [
                // Indikator garis atas saat aktif
                if (aktif)
                  Container(
                    width: 24,
                    height: 2.5,
                    decoration: BoxDecoration(
                      color: Warna.daun,
                      borderRadius: const BorderRadius.vertical(
                        bottom: ui.Radius.circular(3),
                      ),
                    ),
                  ),
                // Ikon + Label
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(item.ikon, size: 22, color: warnaTeks),
                      const SizedBox(height: 3),
                      Text(
                        item.nama,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight:
                          aktif ? FontWeight.w700 : FontWeight.w600,
                          color: warnaTeks,
                          letterSpacing: 0.1,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}