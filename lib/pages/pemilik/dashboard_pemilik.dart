
import 'package:flutter/material.dart';

import '../../config/app_routes.dart';
import '../../services/barang_service.dart';
import '../admin/admin_inventory_store.dart';

class DashboardPemilik extends StatefulWidget {
  const DashboardPemilik({super.key});

  @override
  State<DashboardPemilik> createState() =>
      _DashboardPemilikState();
}

class _DashboardPemilikState extends State<DashboardPemilik> {
  // =========================================
  // WARNA
  // =========================================

  static const Color cokelat = Color(0xFF592301);
  static const Color peach = Color(0xFFFFD6B4);
  static const Color garis = Color(0xFFD5B9A4);
  static const Color teks = Color(0xFF35251B);
  static const Color sekunder = Color(0xFF87624B);
  

  @override
  void initState() {
    super.initState();
    _muatData();
  }

  Future<void> _muatData() async {
    try {
      await BarangService.fetchAll();
      if (mounted) setState(() {});
    } catch (_) {}
  }

  // =========================================
  // SUMBER DATA BARANG BERSAMA
  // =========================================

  List<Map<String, dynamic>> get daftarBarang =>
      AdminInventoryStore.barang;

  // =========================================
  // DATA STATISTIK
  // =========================================

  int get totalJenisBarang => daftarBarang.length;

  int get totalStok {
    return daftarBarang.fold<int>(
      0,
      (total, item) {
        return total +
            ((item['stok'] as num?)?.toInt() ?? 0);
      },
    );
  }

  int get totalKategori {
    return daftarBarang
        .map((item) => item['kategori'].toString())
        .toSet()
        .length;
  }

  int get totalStokMenipis {
    return daftarBarang.where((item) {
      final stok = (item['stok'] as num?)?.toInt() ?? 0;
      final minimum = (item['min'] as num?)?.toInt() ?? 0;

      return stok <= minimum;
    }).length;
  }

  int get totalBarangMasukBulanIni {
    final now = DateTime.now();
    return BarangService.daftarBarangMasuk.where((item) {
      final dt = item['tanggalValue'] as DateTime?;
      return dt != null && dt.year == now.year && dt.month == now.month;
    }).fold<int>(
      0,
      (sum, item) => sum + ((item['jumlah_angka'] as num?)?.toInt() ?? 0),
    );
  }

  int get totalBarangKeluarBulanIni {
    final now = DateTime.now();
    return BarangService.daftarBarangKeluar.where((item) {
      final dt = item['tanggalValue'] as DateTime?;
      return dt != null && dt.year == now.year && dt.month == now.month;
    }).fold<int>(
      0,
      (sum, item) => sum + ((item['jumlah_angka'] as num?)?.toInt() ?? 0),
    );
  }

  String formatAngka(int angka) {
    return angka.toString().padLeft(2, '0');
  }

  // =========================================
  // BARANG YANG STOKNYA MENIPIS
  // =========================================

  List<Map<String, dynamic>> get peringatanStok {
    return daftarBarang.where((item) {
      final stok = (item['stok'] as num?)?.toInt() ?? 0;
      final minimum = (item['min'] as num?)?.toInt() ?? 0;

      return stok <= minimum;
    }).map((item) {
      return {
        'nama': item['nama'],
        'kategori': item['kategori'],
        'stok': item['stok'],
        'minimum': item['min'],
        'satuan': item['satuan'],
      };
    }).toList();
  }

  // =========================================
  // NOTIFIKASI
  // =========================================

  void tampilkanPesan(String pesan) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(pesan),
          backgroundColor: cokelat,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  // =========================================
  // KELUAR
  // =========================================

  void keluar() {
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.login,
      (route) => false,
    );
  }

  // =========================================
  // NAVIGASI SIDEBAR PEMILIK
  // =========================================

  void pilihMenu(String judul) {
    final Map<String, String> daftarRoute = {
      'Dashboard': AppRoutes.dashboardPemilik,
      'Perlu dibeli': AppRoutes.perluDibeliPemilik,
      'Stok Barang': AppRoutes.stokBarangPemilik,
      'Permintaan': AppRoutes.permintaanPemilik,
      'Daftar Pengguna': AppRoutes.daftarPenggunaPemilik,
      'Laporan': AppRoutes.laporanPemilik,
    };

    final String? routeTujuan = daftarRoute[judul];

    if (routeTujuan == null) {
      tampilkanPesan('Halaman tidak ditemukan.');
      return;
    }

    final bool mobile =
        MediaQuery.of(context).size.width < 550;

    if (mobile) {
      Navigator.of(context).pop();
    }

    if (routeTujuan == AppRoutes.dashboardPemilik) {
      return;
    }

    Navigator.pushReplacementNamed(
      context,
      routeTujuan,
    );
  }

  // =========================================
  // MENU SIDEBAR
  // =========================================

  Widget sidebar({
    required bool compact,
  }) {
    final menu = [
      {
        'judul': 'Dashboard',
        'ikon': Icons.dashboard_outlined,
      },
      {
        'judul': 'Perlu dibeli',
        'ikon': Icons.shopping_cart_outlined,
      },
      {
        'judul': 'Stok Barang',
        'ikon': Icons.inventory_2_outlined,
      },
      {
        'judul': 'Permintaan',
        'ikon': Icons.description_outlined,
      },
      {
        'judul': 'Daftar Pengguna',
        'ikon': Icons.people_outline,
      },
      {
        'judul': 'Laporan',
        'ikon': Icons.bar_chart_outlined,
      },
    ];

    return Container(
      width: compact ? 110 : 190,
      color: cokelat,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight,
                ),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      // LOGO
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          compact ? 14 : 22,
                          compact ? 28 : 30,
                          10,
                          compact ? 20 : 25,
                        ),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              'THE\nDEWIS',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: compact ? 18 : 28,
                                height: 1.05,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 7),

                            Text(
                              'Persediaan Barang',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: compact ? 6 : 10,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const Divider(
                        color: Colors.white24,
                        height: 1,
                      ),

                      const SizedBox(height: 10),

                      // MENU
                      ...menu.map((item) {
                        final judul =
                            item['judul'] as String;

                        final ikon =
                            item['ikon'] as IconData;

                        final aktif = judul == 'Dashboard';

                        return Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: compact ? 7 : 10,
                            vertical: 3,
                          ),
                          child: Material(
                            color: aktif
                                ? Colors.white.withValues(
                                    alpha: 0.35,
                                  )
                                : Colors.transparent,
                            borderRadius:
                                BorderRadius.circular(8),
                            child: InkWell(
                              borderRadius:
                                  BorderRadius.circular(8),
                              onTap: () {
                                pilihMenu(judul);
                              },
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal:
                                      compact ? 7 : 11,
                                  vertical:
                                      compact ? 9 : 12,
                                ),
                                child: Row(
                                  children: [
                                    if (compact)
                                      Container(
                                        width: 17,
                                        height: 14,
                                        decoration: BoxDecoration(
                                          color: const Color(
                                            0xFFD9C5B5,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(5),
                                        ),
                                        child: Icon(
                                          ikon,
                                          color: cokelat,
                                          size: 9,
                                        ),
                                      )
                                    else
                                      Icon(
                                        ikon,
                                        color: Colors.white,
                                        size: 19,
                                      ),

                                    SizedBox(
                                      width: compact ? 5 : 10,
                                    ),

                                    Expanded(
                                      child: Text(
                                        judul,
                                        maxLines: 1,
                                        overflow:
                                            TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize:
                                              compact ? 6 : 11,
                                          fontWeight: aktif
                                              ? FontWeight.bold
                                              : FontWeight.normal,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }),

                      const Spacer(),

                      // PROFIL PEMILIK
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          compact ? 7 : 17,
                          10,
                          compact ? 7 : 17,
                          15,
                        ),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Pemilik',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: compact ? 8 : 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 3),

                            Text(
                              'Pemilik',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: compact ? 7 : 10,
                              ),
                            ),

                            SizedBox(
                              height: compact ? 6 : 12,
                            ),

                            SizedBox(
                              width: double.infinity,
                              height: compact ? 27 : 36,
                              child: OutlinedButton.icon(
                                onPressed: keluar,
                                icon: Icon(
                                  Icons.logout,
                                  size: compact ? 9 : 14,
                                ),
                                label: Text(
                                  'Keluar',
                                  style: TextStyle(
                                    fontSize:
                                        compact ? 7 : 11,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  padding: EdgeInsets.zero,
                                  side: const BorderSide(
                                    color: Colors.white54,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(6),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // =========================================
  // KARTU STATISTIK
  // =========================================

  Widget kartuStatistik({
    required String jumlah,
    required String judul,
    bool utama = false,
  }) {
    return Expanded(
      child: Container(
        height: 82,
        padding: const EdgeInsets.symmetric(
          horizontal: 7,
          vertical: 9,
        ),
        decoration: BoxDecoration(
          color: utama ? cokelat : Colors.white,
          border: Border.all(
            color: utama ? cokelat : garis,
          ),
          borderRadius: BorderRadius.circular(9),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                jumlah,
                style: TextStyle(
                  color: utama ? Colors.white : teks,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 2),

            Text(
              judul,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: utama ? Colors.white : teks,
                fontSize: 9,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================
  // BARIS PERINGATAN STOK
  // =========================================

  Widget barisPeringatan(
    Map<String, dynamic> item, {
    required bool compact,
  }) {
    final int stok =
        (item['stok'] as num?)?.toInt() ?? 0;

    final int minimum =
        (item['minimum'] as num?)?.toInt() ?? 0;

    final String satuan =
        item['satuan']?.toString() ?? '';

    final double progres = minimum > 0
        ? (stok / minimum).clamp(0.0, 1.0).toDouble()
        : 0.0;

    return InkWell(
      onTap: () {
        pilihMenu('Perlu dibeli');
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: 13,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // NAMA BARANG
            Expanded(
              flex: compact ? 4 : 5,
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    item['nama'].toString(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: teks,
                      fontSize: compact ? 8 : 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 2),

                  Text(
                    item['kategori'].toString(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: sekunder,
                      fontSize: compact ? 6 : 9,
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(width: compact ? 5 : 12),

            // PROGRESS BAR
            Expanded(
              flex: compact ? 5 : 7,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  height: compact ? 5 : 7,
                  child: Stack(
                    children: [
                      Container(
                        width: double.infinity,
                        color: const Color(0xFFE9D8CC),
                      ),

                      FractionallySizedBox(
                        widthFactor: progres,
                        child: Container(
                          color: cokelat,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            SizedBox(width: compact ? 6 : 12),

            // JUMLAH STOK
            SizedBox(
              width: compact ? 42 : 65,
              child: Text(
                '$stok / $minimum $satuan',
                textAlign: TextAlign.end,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: teks,
                  fontSize: compact ? 7 : 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================
  // PANEL PERINGATAN STOK
  // =========================================

  Widget panelPeringatan({
    required bool compact,
  }) {
    final data = peringatanStok;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(compact ? 9 : 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: garis),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Peringatan stok menipis',
            style: TextStyle(
              color: teks,
              fontSize: compact ? 9 : 13,
              fontWeight: FontWeight.bold,
            ),
          ),

          SizedBox(height: compact ? 3 : 10),

          if (data.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 18,
              ),
              child: Center(
                child: Text(
                  'Tidak ada barang dengan stok menipis.',
                  style: TextStyle(
                    color: sekunder,
                    fontSize: compact ? 8 : 11,
                  ),
                ),
              ),
            )
          else
            ...data.map(
              (item) => barisPeringatan(
                item,
                compact: compact,
              ),
            ),

          SizedBox(height: compact ? 5 : 12),

          // TOMBOL MENUJU PERLU DIBELI
          SizedBox(
            width: double.infinity,
            height: compact ? 30 : 40,
            child: OutlinedButton(
              onPressed: () {
                pilihMenu('Perlu dibeli');
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: teks,
                side: const BorderSide(
                  color: sekunder,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(7),
                ),
              ),
              child: Text(
                'Lihat daftar perlu dibeli',
                style: TextStyle(
                  fontSize: compact ? 8 : 11,
                  fontWeight: FontWeight.normal,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================
  // KONTEN DASHBOARD
  // =========================================

  Widget kontenDashboard({
    required bool compact,
  }) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        compact ? 16 : 30,
        compact ? 25 : 30,
        compact ? 16 : 30,
        25,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 1100,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // JUDUL
              Text(
                'DASHBOARD',
                style: TextStyle(
                  color: teks,
                  fontSize: compact ? 19 : 23,
                  fontWeight: FontWeight.bold,
                ),
              ),

              SizedBox(
                height: compact ? 25 : 28,
              ),

              // KARTU STATISTIK
              Row(
                children: [
                  kartuStatistik(
                    jumlah: formatAngka(totalJenisBarang),
                    judul: 'Jenis barang',
                  ),

                  const SizedBox(width: 7),

                  kartuStatistik(
                    jumlah: formatAngka(totalStok),
                    judul: 'Total stok',
                  ),

                  const SizedBox(width: 7),

                  kartuStatistik(
                    jumlah: formatAngka(
                      totalBarangMasukBulanIni,
                    ),
                    judul: 'Masuk bulan ini',
                  ),

                  const SizedBox(width: 7),

                  kartuStatistik(
                    jumlah: formatAngka(
                      totalBarangKeluarBulanIni,
                    ),
                    judul: 'Keluar bulan ini',
                  ),

                  const SizedBox(width: 7),

                  kartuStatistik(
                    jumlah: formatAngka(totalStokMenipis),
                    judul: 'Stok menipis',
                    utama: true,
                  ),
                ],
              ),

              SizedBox(
                height: compact ? 29 : 35,
              ),

              // PERINGATAN STOK
              panelPeringatan(
                compact: compact,
              ),

              const SizedBox(height: 25),

              // FOOTER
              const Center(
                child: Text(
                  'THE DEWIS • Persediaan Barang',
                  style: TextStyle(
                    color: sekunder,
                    fontSize: 9,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================
  // BUILD HALAMAN
  // =========================================

  @override
  Widget build(BuildContext context) {
    final lebar = MediaQuery.of(context).size.width;

    final desktop = lebar >= 550;
    final compact = lebar < 700;

    return Scaffold(
      backgroundColor: peach,

      // DRAWER MOBILE
      drawer: desktop
          ? null
          : Drawer(
              width: 250,
              child: sidebar(
                compact: false,
              ),
            ),

      body: SafeArea(
        child: Row(
          children: [
            // SIDEBAR TABLET / DESKTOP
            if (desktop)
              sidebar(
                compact: compact,
              ),

            // KONTEN
            Expanded(
              child: Column(
                children: [
                  // HEADER MOBILE
                  if (!desktop)
                    Container(
                      height: 55,
                      color: cokelat,
                      child: Row(
                        children: [
                          Builder(
                            builder: (context) {
                              return IconButton(
                                tooltip: 'Buka menu',
                                onPressed: () {
                                  Scaffold.of(context)
                                      .openDrawer();
                                },
                                icon: const Icon(
                                  Icons.menu,
                                  color: Colors.white,
                                ),
                              );
                            },
                          ),

                          const Text(
                            'THE DEWIS',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const Spacer(),

                          IconButton(
                            tooltip: 'Keluar',
                            onPressed: keluar,
                            icon: const Icon(
                              Icons.logout,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),

                  // ISI DASHBOARD
                  Expanded(
                    child: SingleChildScrollView(
                      child: kontenDashboard(
                        compact: compact,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
