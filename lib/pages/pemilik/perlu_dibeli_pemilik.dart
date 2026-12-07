
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../config/app_routes.dart';
import '../../services/barang_service.dart';
import '../admin/admin_inventory_store.dart';

class PerluDibeliPemilik extends StatefulWidget {
  const PerluDibeliPemilik({super.key});

  @override
  State<PerluDibeliPemilik> createState() =>
      _PerluDibeliPemilikState();
}

class _PerluDibeliPemilikState
    extends State<PerluDibeliPemilik> {
  // =========================================
  // WARNA
  // =========================================

  static const Color cokelat = Color(0xFF592301);
  static const Color peach = Color(0xFFFFD6B4);
  static const Color garis = Color(0xFFD5B9A4);
  static const Color teks = Color(0xFF35251B);
  static const Color sekunder = Color(0xFF87624B);

  // =========================================
  // SUMBER DATA BERSAMA
  // =========================================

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

  List<Map<String, dynamic>> get semuaBarang =>
      AdminInventoryStore.barang;

  int nilaiAngka(dynamic nilai) {
    if (nilai is num) return nilai.toInt();
    return int.tryParse(nilai.toString()) ?? 0;
  }

  // =========================================
  // FILTER OTOMATIS BARANG MENIPIS
  // =========================================

  List<Map<String, dynamic>> get daftarBarang {
    return semuaBarang.where((item) {
      final stok = nilaiAngka(item['stok']);
      final minimum = nilaiAngka(item['min']);

      return stok <= minimum;
    }).toList();
  }

  // =========================================
  // INFORMASI JUMLAH BARANG
  // =========================================

  int get jumlahBarangPerluDibeli =>
      daftarBarang.length;

  // =========================================
  // FORMAT DATA
  // =========================================

  String formatStok(Map<String, dynamic> item) {
    final stok = nilaiAngka(item['stok']);
    final satuan = item['satuan']?.toString() ?? '';

    return '$stok $satuan';
  }

  String formatMinimum(Map<String, dynamic> item) {
    return nilaiAngka(item['min']).toString();
  }

  // =========================================
  // NOTIFIKASI
  // =========================================

  void tampilkanPesan(String pesan) {
    if (!mounted) return;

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
// NAVIGASI MENU
// =========================================

void pilihMenu(String judul) {
  final Map<String, String> ruteMenu = {
    'dashboard': AppRoutes.dashboardPemilik,
    'perlu dibeli': AppRoutes.perluDibeliPemilik,
    'stok barang': AppRoutes.stokBarangPemilik,
    'stok barang pemilik': AppRoutes.stokBarangPemilik,
    'permintaan': AppRoutes.permintaanPemilik,
    'daftar pengguna': AppRoutes.daftarPenggunaPemilik,
    'laporan': AppRoutes.laporanPemilik,
  };

  final String? tujuan = ruteMenu[judul.trim().toLowerCase()];

  if (tujuan == null) {
    tampilkanPesan('Halaman tidak ditemukan.');
    return;
  }

  final navigator = Navigator.of(context);
  final bool mobile = MediaQuery.of(context).size.width < 550;

  // Periksa apakah halaman yang dipilih sedang aktif.
  final String? routeSekarang =
      ModalRoute.of(context)?.settings.name;

  if (tujuan == routeSekarang) {
    if (mobile) {
      navigator.pop();
    }
    return;
  }

  // Tutup drawer pada tampilan mobile.
  if (mobile) {
    navigator.pop();
  }

  // Pindah ke halaman tujuan.
  navigator.pushReplacementNamed(tujuan);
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
  // MEMBUAT DATA CSV
  // =========================================

  String buatDataCsv() {
    final buffer = StringBuffer();

    buffer.writeln(
      'Kode,Nama Barang,Kategori,Stok,Minimum,Status',
    );

    for (final item in daftarBarang) {
      final stok = nilaiAngka(item['stok']);
      final minimum = nilaiAngka(item['min']);

      final data = [
        item['kode'],
        item['nama'],
        item['kategori'],
        '$stok ${item['satuan']}',
        minimum,
        'Menipis',
      ];

      final baris = data.map((nilai) {
        final teksData = nilai.toString().replaceAll('"', '""');
        return '"$teksData"';
      }).join(',');

      buffer.writeln(baris);
    }

    return buffer.toString();
  }

  // =========================================
  // UNDUH / SALIN CSV
  // =========================================

  Future<void> unduhDaftar() async {
    if (daftarBarang.isEmpty) {
      tampilkanPesan(
        'Tidak ada barang yang perlu dibeli.',
      );
      return;
    }

    await Clipboard.setData(
      ClipboardData(text: buatDataCsv()),
    );

    if (!mounted) return;

    tampilkanPesan(
      'Data CSV berhasil disalin. Tempelkan ke Excel untuk menyimpan.',
    );
  }

  // =========================================
  // PRATINJAU CETAK
  // =========================================

  void cetakDaftar() {
    if (daftarBarang.isEmpty) {
      tampilkanPesan(
        'Tidak ada barang yang perlu dibeli.',
      );
      return;
    }

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: const Text(
            'DAFTAR PERLU DIBELI',
            style: TextStyle(
              color: cokelat,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: SizedBox(
            width: 450,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total $jumlahBarangPerluDibeli barang perlu dibeli.',
                    style: const TextStyle(
                      fontSize: 11,
                      color: sekunder,
                    ),
                  ),

                  const SizedBox(height: 14),

                  ...daftarBarang.map((item) {
                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        vertical: 10,
                      ),
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: garis,
                          ),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            item['nama'].toString(),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                              color: teks,
                            ),
                          ),

                          const SizedBox(height: 4),

                          Text(
                            'Kode: ${item['kode']}',
                            style: const TextStyle(
                              fontSize: 10,
                              color: sekunder,
                            ),
                          ),

                          Text(
                            'Stok: ${formatStok(item)} '
                            '| Minimum: ${formatMinimum(item)}',
                            style: const TextStyle(
                              fontSize: 10,
                              color: sekunder,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Tutup'),
            ),

            ElevatedButton.icon(
              onPressed: () async {
                await Clipboard.setData(
                  ClipboardData(text: buatDataCsv()),
                );

                if (!dialogContext.mounted) return;

                Navigator.pop(dialogContext);

                tampilkanPesan(
                  'Data daftar berhasil disalin.',
                );
              },
              icon: const Icon(
                Icons.copy,
                size: 14,
              ),
              label: const Text(
                'Salin Data',
                style: TextStyle(fontSize: 10),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: cokelat,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        );
      },
    );
  }

  // =========================================
  // SIDEBAR
  // =========================================

  Widget sidebar({
    required bool compact,
    bool mobile = false,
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
      width: mobile ? 250 : (compact ? 110 : 190),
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
                          compact && !mobile ? 14 : 22,
                          28,
                          10,
                          22,
                        ),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              'THE\nDEWIS',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize:
                                    compact && !mobile ? 18 : 28,
                                height: 1.05,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 8),

                            Text(
                              'Persediaan Barang',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize:
                                    compact && !mobile ? 6 : 10,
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

                      // DAFTAR MENU
                      ...menu.map((item) {
                        final judul =
                            item['judul'] as String;

                        final ikon =
                            item['ikon'] as IconData;

                        final aktif =
                            judul == 'Perlu dibeli';

                        return Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal:
                                compact && !mobile ? 7 : 10,
                            vertical: 3,
                          ),
                          child: Material(
                            color: aktif
                                ? Colors.white.withValues(
                                    alpha: 0.35,
                                  )
                                : Colors.transparent,
                            borderRadius:
                                BorderRadius.circular(7),
                            child: InkWell(
                              borderRadius:
                                  BorderRadius.circular(7),
                              onTap: () {
                                pilihMenu(judul);
                              },
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal:
                                      compact && !mobile ? 7 : 10,
                                  vertical:
                                      compact && !mobile ? 9 : 11,
                                ),
                                child: Row(
                                  children: [
                                    if (compact && !mobile)
                                      Container(
                                        width: 19,
                                        height: 15,
                                        decoration:
                                            BoxDecoration(
                                          color: const Color(
                                            0xFFD9C5B5,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(5),
                                        ),
                                        child: Icon(
                                          ikon,
                                          size: 10,
                                          color: cokelat,
                                        ),
                                      )
                                    else
                                      Icon(
                                        ikon,
                                        size: 18,
                                        color: Colors.white,
                                      ),

                                    SizedBox(
                                      width:
                                          compact && !mobile ? 5 : 9,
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
                                              compact && !mobile
                                                  ? 6.5
                                                  : 11,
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
                          compact && !mobile ? 8 : 16,
                          10,
                          compact && !mobile ? 8 : 16,
                          16,
                        ),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Pemilik',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize:
                                    compact && !mobile ? 8 : 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 4),

                            Text(
                              'Pemilik',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize:
                                    compact && !mobile ? 7 : 10,
                              ),
                            ),

                            const SizedBox(height: 10),

                            SizedBox(
                              width: double.infinity,
                              height: 32,
                              child: OutlinedButton.icon(
                                onPressed: keluar,
                                icon: const Icon(
                                  Icons.logout,
                                  size: 13,
                                ),
                                label: const Text(
                                  'Keluar',
                                  style: TextStyle(
                                    fontSize: 10,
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
  // BANNER INFORMASI
  // =========================================

  Widget bannerInformasi() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFD8E68B),
        border: Border.all(
          color: const Color(0xFF9FB557),
          width: 0.8,
        ),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Text(
        '$jumlahBarangPerluDibeli barang memiliki stok sama dengan atau di bawah batas minimum.',
        style: const TextStyle(
          color: Color(0xFF39451D),
          fontSize: 9,
        ),
      ),
    );
  }

  // =========================================
  // TOMBOL AKSI
  // =========================================

  Widget tombolAksi({
    required String judul,
    required IconData ikon,
    required VoidCallback aksi,
  }) {
    return SizedBox(
      height: 34,
      child: OutlinedButton.icon(
        onPressed: aksi,
        icon: Icon(
          ikon,
          size: 13,
        ),
        label: Text(
          judul,
          style: const TextStyle(
            fontSize: 9,
          ),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: teks,
          backgroundColor: Colors.white,
          side: const BorderSide(
            color: garis,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }

  // =========================================
  // STATUS BARANG
  // =========================================

  Widget statusBarang() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFFFDADA),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Text(
        'Menipis',
        style: TextStyle(
          color: Colors.red.shade800,
          fontSize: 8,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // =========================================
  // HEADER TABEL
  // =========================================

  Widget headerTabel() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 4,
        vertical: 9,
      ),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Color(0xFFF0D9C8),
          ),
        ),
      ),
      child: const Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              'Kode',
              style: TextStyle(
                color: sekunder,
                fontSize: 8,
              ),
            ),
          ),

          Expanded(
            flex: 4,
            child: Text(
              'Nama',
              style: TextStyle(
                color: sekunder,
                fontSize: 8,
              ),
            ),
          ),

          Expanded(
            flex: 4,
            child: Text(
              'Kategori',
              style: TextStyle(
                color: sekunder,
                fontSize: 8,
              ),
            ),
          ),

          Expanded(
            flex: 2,
            child: Text(
              'Stok',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: sekunder,
                fontSize: 8,
              ),
            ),
          ),

          Expanded(
            flex: 1,
            child: Text(
              'Min.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: sekunder,
                fontSize: 8,
              ),
            ),
          ),

          Expanded(
            flex: 2,
            child: Text(
              'Status',
              textAlign: TextAlign.end,
              style: TextStyle(
                color: sekunder,
                fontSize: 8,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================
  // BARIS TABEL
  // =========================================

  Widget barisTabel(Map<String, dynamic> item) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 4,
        vertical: 12,
      ),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Color(0xFFF0D9C8),
            width: 0.8,
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // KODE
          Expanded(
            flex: 2,
            child: Text(
              item['kode'].toString(),
              style: const TextStyle(
                color: teks,
                fontSize: 8,
              ),
            ),
          ),

          // NAMA
          Expanded(
            flex: 4,
            child: Padding(
              padding: const EdgeInsets.only(right: 3),
              child: Text(
                item['nama'].toString(),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: teks,
                  fontSize: 8,
                  fontWeight: FontWeight.bold,
                  height: 1.2,
                ),
              ),
            ),
          ),

          // KATEGORI
          Expanded(
            flex: 4,
            child: Padding(
              padding: const EdgeInsets.only(right: 3),
              child: Text(
                item['kategori'].toString(),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: teks,
                  fontSize: 8,
                  height: 1.2,
                ),
              ),
            ),
          ),

          // STOK
          Expanded(
            flex: 2,
            child: Text(
              formatStok(item),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: teks,
                fontSize: 8,
              ),
            ),
          ),

          // MINIMUM
          Expanded(
            flex: 1,
            child: Text(
              formatMinimum(item),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: teks,
                fontSize: 8,
              ),
            ),
          ),

          // STATUS
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerRight,
              child: statusBarang(),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================
  // KARTU TABEL
  // =========================================

  Widget tabelBarang() {
    final data = daftarBarang;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        9,
        9,
        9,
        3,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(
          color: garis,
          width: 0.9,
        ),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Column(
        children: [
          headerTabel(),

          if (data.isEmpty)
            const Padding(
              padding: EdgeInsets.all(25),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.check_circle_outline,
                      color: Colors.green,
                      size: 28,
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Tidak ada barang yang perlu dibeli.',
                      style: TextStyle(
                        color: sekunder,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ...data.map(barisTabel),
        ],
      ),
    );
  }

  // =========================================
  // KONTEN UTAMA
  // =========================================

  Widget kontenPerluDibeli({
    required bool compact,
  }) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        compact ? 17 : 28,
        compact ? 25 : 30,
        compact ? 17 : 28,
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
                'PERLU DIBELI',
                style: TextStyle(
                  color: teks,
                  fontSize: compact ? 19 : 23,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 17),

              // BANNER INFORMASI
              bannerInformasi(),

              const SizedBox(height: 25),

              // TOMBOL CETAK DAN UNDUH
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  tombolAksi(
                    judul: 'Cetak',
                    ikon: Icons.print_outlined,
                    aksi: cetakDaftar,
                  ),

                  tombolAksi(
                    judul: 'Unduh CSV',
                    ikon: Icons.download_outlined,
                    aksi: unduhDaftar,
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // TABEL
              tabelBarang(),

              const SizedBox(height: 12),

              // JUMLAH BARANG
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'Total $jumlahBarangPerluDibeli barang perlu dibeli',
                  style: const TextStyle(
                    color: sekunder,
                    fontSize: 9,
                  ),
                ),
              ),

              const SizedBox(height: 25),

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
  // BUILD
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
                mobile: true,
              ),
            ),

      body: SafeArea(
        child: Row(
          children: [
            // SIDEBAR DESKTOP / TABLET
            if (desktop)
              sidebar(
                compact: compact,
              ),

            Expanded(
              child: Column(
                children: [
                  // HEADER MOBILE
                  if (!desktop)
                    Container(
                      height: 55,
                      color: cokelat,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                      ),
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
                              fontSize: 16,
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

                  // HALAMAN UTAMA
                  Expanded(
                    child: SingleChildScrollView(
                      child: kontenPerluDibeli(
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
