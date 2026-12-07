import 'package:flutter/material.dart';

import '../../config/app_routes.dart';
import '../../services/barang_service.dart';
import '../admin/admin_inventory_store.dart';

class StokBarangPemilik extends StatefulWidget {
  const StokBarangPemilik({super.key});

  @override
  State<StokBarangPemilik> createState() =>
      _StokBarangPemilikState();
}

class _StokBarangPemilikState
    extends State<StokBarangPemilik> {
  // =========================================
  // WARNA
  // =========================================

  static const Color cokelat = Color(0xFF592301);
  static const Color peach = Color(0xFFFFD6B4);
  static const Color garis = Color(0xFFD5B9A4);
  static const Color teks = Color(0xFF35251B);
  static const Color sekunder = Color(0xFF87624B);
  static const Color orange = Color(0xFFE98243);

  // =========================================
  // PENCARIAN DAN FILTER
  // =========================================

  final TextEditingController searchController =
      TextEditingController();

  String pencarian = '';
  String kategoriAktif = 'Semua kategori';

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
  // SUMBER DATA BARANG
  // =========================================

  List<Map<String, dynamic>> get daftarBarang =>
      AdminInventoryStore.barang;

  List<String> get daftarKategori {
    final kategori = daftarBarang
        .map((item) => item['kategori']?.toString() ?? '')
        .where((item) => item.isNotEmpty)
        .toSet()
        .toList();

    kategori.sort();

    return [
      'Semua kategori',
      ...kategori,
    ];
  }

  int nilaiAngka(dynamic nilai) {
    if (nilai is num) return nilai.toInt();

    return int.tryParse(nilai?.toString() ?? '') ?? 0;
  }

  int get totalJenisBarang => daftarBarang.length;

  int get totalStok {
    return daftarBarang.fold<int>(
      0,
      (total, item) =>
          total + nilaiAngka(item['stok']),
    );
  }

  int get jumlahStokMenipis {
    return daftarBarang.where((item) {
      return nilaiAngka(item['stok']) <=
          nilaiAngka(item['min']);
    }).length;
  }

  // =========================================
  // FILTER BARANG
  // =========================================

  List<Map<String, dynamic>> get barangTampil {
    final kata = pencarian.trim().toLowerCase();

    return daftarBarang.where((item) {
      final kode =
          (item['kode'] ?? '').toString().toLowerCase();

      final nama =
          (item['nama'] ?? '').toString().toLowerCase();

      final kategori =
          (item['kategori'] ?? '').toString().toLowerCase();

      final cocokCari =
          kode.contains(kata) || nama.contains(kata);

      final cocokKategori =
          kategoriAktif.toLowerCase() == 'semua kategori' ||
          kategori == kategoriAktif.toLowerCase();

      return cocokCari && cocokKategori;
    }).toList();
  }

  // =========================================
  // STATUS STOK
  // =========================================

  String statusStok(Map<String, dynamic> item) {
    final stok = nilaiAngka(item['stok']);
    final minimum = nilaiAngka(item['min']);

    return stok <= minimum ? 'Menipis' : 'Aman';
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
  // NAVIGASI SIDEBAR
  // =========================================

  void navigasi(String judul) {
    // Semua nama menu dinormalisasi menjadi huruf kecil.
    // Jadi "Perlu Dibeli" dan "Perlu dibeli" tetap cocok.

    final String menu = judul.trim().toLowerCase();

    final Map<String, String> daftarRoute = {
      'dashboard': AppRoutes.dashboardPemilik,
      'perlu dibeli': AppRoutes.perluDibeliPemilik,
      'stok barang': AppRoutes.stokBarangPemilik,
      'permintaan': AppRoutes.permintaanPemilik,
      'daftar pengguna': AppRoutes.daftarPenggunaPemilik,
      'laporan': AppRoutes.laporanPemilik,
    };

    final String? routeTujuan = daftarRoute[menu];

    if (routeTujuan == null) {
      tampilkanPesan('Halaman "$judul" tidak ditemukan.');
      return;
    }

    final navigator = Navigator.of(context);

    final bool mobile =
        MediaQuery.of(context).size.width < 550;

    final String? routeSekarang =
        ModalRoute.of(context)?.settings.name;

    // Apabila menu yang dipilih adalah halaman aktif.
    if (routeSekarang == routeTujuan) {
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
    navigator.pushReplacementNamed(routeTujuan);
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
  // DISPOSE
  // =========================================

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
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
        'judul': 'Perlu Dibeli',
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
      width: mobile ? 250 : (compact ? 118 : 190),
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
                          compact && !mobile ? 15 : 22,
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
                                    compact && !mobile ? 19 : 28,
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

                      // MENU SIDEBAR
                      ...menu.map((item) {
                        final judul =
                            item['judul'] as String;

                        final ikon =
                            item['ikon'] as IconData;

                        final aktif =
                            judul == 'Stok Barang';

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
                                navigasi(judul);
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
                                        decoration: BoxDecoration(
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
  // INPUT PENCARIAN
  // =========================================

  Widget inputPencarian() {
    return SizedBox(
      height: 36,
      child: TextField(
        controller: searchController,
        onChanged: (value) {
          setState(() {
            pencarian = value;
          });
        },
        style: const TextStyle(
          fontSize: 10,
          color: teks,
        ),
        decoration: InputDecoration(
          hintText: 'Cari kode atau nama barang',
          hintStyle: const TextStyle(
            fontSize: 9,
            color: Colors.black45,
          ),
          prefixIcon: const Icon(
            Icons.search,
            size: 15,
            color: sekunder,
          ),
          suffixIcon: pencarian.isNotEmpty
              ? IconButton(
                  tooltip: 'Hapus pencarian',
                  onPressed: () {
                    setState(() {
                      pencarian = '';
                      searchController.clear();
                    });
                  },
                  icon: const Icon(
                    Icons.close,
                    size: 14,
                  ),
                )
              : null,
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 8,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(9),
            borderSide: const BorderSide(
              color: garis,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(9),
            borderSide: const BorderSide(
              color: garis,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(9),
            borderSide: const BorderSide(
              color: cokelat,
              width: 1.2,
            ),
          ),
        ),
      ),
    );
  }

  // =========================================
  // FILTER KATEGORI
  // =========================================

  Widget filterKategori() {
    final kategori = daftarKategori;

    final pilihan = kategori.contains(kategoriAktif)
        ? kategoriAktif
        : 'Semua kategori';

    return SizedBox(
      height: 36,
      child: DropdownButtonFormField<String>(
        initialValue: pilihan,
        isExpanded: true,
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 10,
          ),
          filled: true,
          fillColor: orange,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(9),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(9),
            borderSide: BorderSide.none,
          ),
        ),
        icon: const Icon(
          Icons.arrow_drop_down,
          color: teks,
          size: 18,
        ),
        style: const TextStyle(
          fontSize: 8,
          color: teks,
        ),
        items: kategori.map((item) {
          return DropdownMenuItem<String>(
            value: item,
            child: Text(
              item,
              overflow: TextOverflow.ellipsis,
            ),
          );
        }).toList(),
        onChanged: (value) {
          setState(() {
            kategoriAktif =
                value ?? 'Semua kategori';
          });
        },
      ),
    );
  }

  // =========================================
  // STATUS BARANG
  // =========================================

  Widget statusBarang(String status) {
    final aman = status == 'Aman';

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 7,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: aman
            ? const Color(0xFFD9F5DB)
            : const Color(0xFFFFDADA),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: aman
              ? Colors.green.shade800
              : Colors.red.shade800,
          fontSize: 8,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // =========================================
  // BARIS TABEL
  // =========================================

  Widget barisBarang(Map<String, dynamic> item) {
    final stok = nilaiAngka(item['stok']);
    final minimum = nilaiAngka(item['min']);
    final satuan = item['satuan']?.toString() ?? '';

    final status = statusStok(item);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 7,
        vertical: 10,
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
          Expanded(
            flex: 2,
            child: Text(
              item['kode']?.toString() ?? '-',
              style: const TextStyle(
                color: teks,
                fontSize: 8,
              ),
            ),
          ),

          Expanded(
            flex: 3,
            child: Padding(
              padding: const EdgeInsets.only(right: 3),
              child: Text(
                item['nama']?.toString() ?? '-',
                maxLines: 3,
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

          Expanded(
            flex: 3,
            child: Padding(
              padding: const EdgeInsets.only(right: 3),
              child: Text(
                item['kategori']?.toString() ?? '-',
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: teks,
                  fontSize: 8,
                  height: 1.2,
                ),
              ),
            ),
          ),

          Expanded(
            flex: 2,
            child: Text(
              '$stok $satuan',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: teks,
                fontSize: 8,
              ),
            ),
          ),

          Expanded(
            flex: 1,
            child: Text(
              minimum.toString(),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: teks,
                fontSize: 8,
              ),
            ),
          ),

          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerRight,
              child: statusBarang(status),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================
  // TABEL STOK BARANG
  // =========================================

  Widget tabelStok() {
    final data = barangTampil;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        8,
        9,
        8,
        4,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(
          color: garis,
          width: 0.9,
        ),
        borderRadius: BorderRadius.circular(9),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: 650,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 7,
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
                          fontSize: 8,
                          color: sekunder,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(
                        'Nama',
                        style: TextStyle(
                          fontSize: 8,
                          color: sekunder,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(
                        'Kategori',
                        style: TextStyle(
                          fontSize: 8,
                          color: sekunder,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        'Stok',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 8,
                          color: sekunder,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: Text(
                        'Min.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 8,
                          color: sekunder,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        'Status',
                        textAlign: TextAlign.end,
                        style: TextStyle(
                          fontSize: 8,
                          color: sekunder,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              if (data.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(25),
                  child: Center(
                    child: Text(
                      'Barang tidak ditemukan.',
                      style: TextStyle(
                        color: sekunder,
                        fontSize: 10,
                      ),
                    ),
                  ),
                )
              else
                ...data.map(barisBarang),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================
  // RINGKASAN STOK
  // =========================================

  Widget ringkasanStok(bool compact) {
    return Row(
      children: [
        Expanded(
          child: kartuRingkasan(
            judul: 'Jenis Barang',
            nilai: totalJenisBarang.toString(),
            compact: compact,
          ),
        ),

        const SizedBox(width: 8),

        Expanded(
          child: kartuRingkasan(
            judul: 'Total Stok',
            nilai: totalStok.toString(),
            compact: compact,
          ),
        ),

        const SizedBox(width: 8),

        Expanded(
          child: kartuRingkasan(
            judul: 'Stok Menipis',
            nilai: jumlahStokMenipis.toString(),
            compact: compact,
          ),
        ),
      ],
    );
  }

  Widget kartuRingkasan({
    required String judul,
    required String nilai,
    required bool compact,
  }) {
    return Container(
      padding: EdgeInsets.all(compact ? 8 : 13),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: garis),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            nilai,
            style: TextStyle(
              fontSize: compact ? 17 : 22,
              fontWeight: FontWeight.bold,
              color: cokelat,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            judul,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: sekunder,
              fontSize: compact ? 7 : 10,
            ),
          ),
        ],
      ),
    );
  }

  // =========================================
  // KONTEN UTAMA
  // =========================================

  Widget kontenStok({
    required bool compact,
  }) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        compact ? 17 : 30,
        compact ? 25 : 30,
        compact ? 17 : 30,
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
              Text(
                'STOK BARANG',
                style: TextStyle(
                  color: teks,
                  fontSize: compact ? 19 : 23,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 16),

              ringkasanStok(compact),

              const SizedBox(height: 16),

              if (compact)
                Column(
                  children: [
                    inputPencarian(),
                    const SizedBox(height: 9),
                    filterKategori(),
                  ],
                )
              else
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: inputPencarian(),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 1,
                      child: filterKategori(),
                    ),
                  ],
                ),

              const SizedBox(height: 18),

              tabelStok(),

              const SizedBox(height: 12),

              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'Menampilkan ${barangTampil.length} '
                  'dari ${daftarBarang.length} barang',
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
                mobile: true,
              ),
            ),

      body: SafeArea(
        child: Row(
          children: [
            // SIDEBAR DESKTOP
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

                  // ISI HALAMAN
                  Expanded(
                    child: SingleChildScrollView(
                      child: kontenStok(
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