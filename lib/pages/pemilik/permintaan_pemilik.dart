
import 'package:flutter/material.dart';

import '../../config/app_routes.dart';
import '../../services/auth_service.dart';

class PermintaanPemilik extends StatefulWidget {
  const PermintaanPemilik({super.key});

  @override
  State<PermintaanPemilik> createState() =>
      _PermintaanPemilikState();
}

class _PermintaanPemilikState extends State<PermintaanPemilik> {
  // =========================================
  // WARNA
  // =========================================

  static const Color cokelat = Color(0xFF592301);
  static const Color peach = Color(0xFFFFD6B4);
  static const Color garis = Color(0xFFD5B9A4);
  static const Color teks = Color(0xFF35251B);
  static const Color sekunder = Color(0xFF87624B);
  static const Color hijau = Color(0xFF159B38);
  static const Color merah = Color(0xFFAD1010);
  static const Color biru = Color(0xFF2468CE);

  // =========================================
  // TAB
  // =========================================

  String tabAktif = 'Menunggu';

  // =========================================
  // DATA PERMINTAAN DARI SPREADSHEET
  // =========================================

  final List<Map<String, String>> permintaanMenunggu = [];
  final List<Map<String, String>> aksesAktif = [];
  final List<Map<String, String>> riwayat = [];

  @override
  void initState() {
    super.initState();
    _sinkronkanPermintaan();
    _muatData();
  }

  void _sinkronkanPermintaan() {
  // Evaluasi terlebih dahulu jika ada izin Aktif yang durasinya sudah habis
  final _ = AuthService.punyaAksesBarang;

  permintaanMenunggu.clear();
  aksesAktif.clear();
  riwayat.clear();

  for (final item in AuthService.daftarPermintaan) {
    final status = (item['status'] ?? 'Menunggu').toString();
    final mapped = {
      'id_permintaan': (item['id_permintaan'] ?? '').toString(),
      'nama': (item['nama_user'] ?? '').toString(),
      'tindakan': (item['tindakan'] ?? '').toString(),
      'durasi': (item['durasi'] ?? '').toString(),
      'alasan': (item['alasan'] ?? '').toString(),
      'waktu': AuthService.formatWaktuTampil(
        (item['waktu'] ?? '').toString(),
      ),
      'status': status,
    };

    if (status == 'Menunggu') {
      permintaanMenunggu.add(mapped);
    } else if (status == 'Aktif') {
      aksesAktif.add(mapped);
    } else {
      riwayat.add(mapped);
    }
  }
}

  Future<void> _muatData() async {
    try {
      await AuthService.fetchPermintaan();
      if (!mounted) return;
      setState(_sinkronkanPermintaan);
    } catch (e) {
      tampilkanPesan(e.toString().replaceFirst('Exception: ', ''));
    }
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
// NAVIGASI SIDEBAR
// =========================================

void pilihMenu(String judul) {
  final Map<String, String> daftarRoute = {
    'dashboard': AppRoutes.dashboardPemilik,
    'perlu dibeli': AppRoutes.perluDibeliPemilik,
    'stok barang': AppRoutes.stokBarangPemilik,
    'stok barang pemilik': AppRoutes.stokBarangPemilik,
    'permintaan': AppRoutes.permintaanPemilik,
    'daftar pengguna': AppRoutes.daftarPenggunaPemilik,
    'laporan': AppRoutes.laporanPemilik,
  };

  final routeTujuan = daftarRoute[judul.trim().toLowerCase()];

  if (routeTujuan == null) {
    tampilkanPesan('Halaman tidak ditemukan.');
    return;
  }

  // Tutup drawer jika menggunakan tampilan mobile.
  final navigator = Navigator.of(context);
  final mobile = MediaQuery.of(context).size.width < 550;

  if (mobile) {
    navigator.pop();
  }

  // Pindah ke halaman yang dipilih.
  navigator.pushReplacementNamed(routeTujuan);
}
  // =========================================
  // SETUJUI PERMINTAAN
  // =========================================

  Future<void> setujuiPermintaan(int index) async {
    if (index < 0 || index >= permintaanMenunggu.length) {
      return;
    }

    final data = permintaanMenunggu[index];
    final idPermintaan = data['id_permintaan'] ?? '';

    try {
      await AuthService.updateStatusPermintaan(
        idPermintaan: idPermintaan,
        status: 'Aktif',
      );
      if (!mounted) return;
      setState(() {
        _sinkronkanPermintaan();
        tabAktif = 'Aktif';
      });
      tampilkanPesan(
        'Permintaan ${data['nama']} berhasil disetujui.',
      );
    } catch (e) {
      tampilkanPesan(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  // =========================================
  // TOLAK PERMINTAAN
  // =========================================

  Future<void> tolakPermintaan(int index) async {
    if (index < 0 || index >= permintaanMenunggu.length) {
      return;
    }

    final data = permintaanMenunggu[index];
    final idPermintaan = data['id_permintaan'] ?? '';

    try {
      await AuthService.updateStatusPermintaan(
        idPermintaan: idPermintaan,
        status: 'Ditolak',
      );
      if (!mounted) return;
      setState(_sinkronkanPermintaan);
      tampilkanPesan(
        'Permintaan ${data['nama']} berhasil ditolak.',
      );
    } catch (e) {
      tampilkanPesan(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  // =========================================
  // CABUT AKSES
  // =========================================

  Future<void> cabutAkses(int index) async {
    if (index < 0 || index >= aksesAktif.length) {
      return;
    }

    final data = aksesAktif[index];

    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          title: const Text(
            'Cabut Akses',
            style: TextStyle(
              color: cokelat,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'Apakah kamu yakin ingin mencabut akses '
            '${data['nama']}?',
            style: const TextStyle(
              color: teks,
              fontSize: 12,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text(
                'Batal',
                style: TextStyle(color: sekunder),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: merah,
                foregroundColor: Colors.white,
              ),
              child: const Text(
                'Cabut Akses',
                style: TextStyle(fontSize: 11),
              ),
            ),
          ],
        );
      },
    );

    if (konfirmasi != true || !mounted) return;

    final idPermintaan = data['id_permintaan'] ?? '';
    try {
      await AuthService.updateStatusPermintaan(
        idPermintaan: idPermintaan,
        status: 'Dicabut',
      );
      if (!mounted) return;
      setState(_sinkronkanPermintaan);
      tampilkanPesan(
        'Akses ${data['nama']} berhasil dicabut.',
      );
    } catch (e) {
      tampilkanPesan(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  // =========================================
  // SIDEBAR PEMILIK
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
        'judul': 'Stok barang',
        'ikon': Icons.inventory_2_outlined,
      },
      {
        'judul': 'Permintaan',
        'ikon': Icons.description_outlined,
      },
      {
        'judul': 'Daftar pengguna',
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

                      // MENU
                      ...menu.map((item) {
                        final judul =
                            item['judul'] as String;

                        final ikon =
                            item['ikon'] as IconData;

                        final aktif =
                            judul.toLowerCase() == 'permintaan';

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
  // TOMBOL TAB
  // =========================================

  Widget tombolTab({
    required String judul,
    required String nilai,
  }) {
    final aktif = tabAktif == nilai;

    return SizedBox(
      height: 30,
      child: ElevatedButton(
        onPressed: () {
          setState(() {
            tabAktif = nilai;
          });
        },
        style: ElevatedButton.styleFrom(
          backgroundColor:
              aktif ? cokelat : Colors.white,
          foregroundColor:
              aktif ? Colors.white : teks,
          elevation: 0,
          padding: const EdgeInsets.symmetric(
            horizontal: 15,
          ),
          side: BorderSide(
            color: aktif ? cokelat : garis,
            width: 0.8,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        child: Text(
          judul,
          style: const TextStyle(fontSize: 9),
        ),
      ),
    );
  }

  // =========================================
  // TOMBOL SETUJUI
  // =========================================

  Widget tombolSetujui(int index) {
    return SizedBox(
      height: 26,
      child: ElevatedButton(
        onPressed: () => setujuiPermintaan(index),
        style: ElevatedButton.styleFrom(
          backgroundColor: hijau,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
          ),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        child: const Text(
          'Setujui',
          style: TextStyle(fontSize: 9),
        ),
      ),
    );
  }

  // =========================================
  // TOMBOL TOLAK
  // =========================================

  Widget tombolTolak(int index) {
    return SizedBox(
      height: 26,
      child: ElevatedButton(
        onPressed: () => tolakPermintaan(index),
        style: ElevatedButton.styleFrom(
          backgroundColor: merah,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(
            horizontal: 13,
          ),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        child: const Text(
          'Tolak',
          style: TextStyle(fontSize: 9),
        ),
      ),
    );
  }

  // =========================================
  // TOMBOL CABUT AKSES
  // =========================================

  Widget tombolCabut(int index) {
    return SizedBox(
      height: 27,
      child: ElevatedButton(
        onPressed: () => cabutAkses(index),
        style: ElevatedButton.styleFrom(
          backgroundColor: merah,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
          ),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        child: const Text(
          'Cabut akses',
          style: TextStyle(fontSize: 9),
        ),
      ),
    );
  }

  // =========================================
  // KARTU PERMINTAAN MENUNGGU
  // =========================================

  Widget kartuMenunggu(
    Map<String, String> item,
    int index,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(
          color: sekunder,
          width: 0.8,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final sempit = constraints.maxWidth < 380;

          final informasi = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item['nama'] ?? '',
                style: const TextStyle(
                  color: teks,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                item['tindakan'] ?? '',
                style: const TextStyle(
                  color: teks,
                  fontSize: 9,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'Alasan: ${item['alasan'] ?? ''}',
                style: const TextStyle(
                  color: sekunder,
                  fontSize: 9,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                item['waktu'] ?? '',
                style: const TextStyle(
                  color: sekunder,
                  fontSize: 8,
                ),
              ),
            ],
          );

          final aksi = Wrap(
            spacing: 7,
            runSpacing: 6,
            children: [
              tombolSetujui(index),
              tombolTolak(index),
            ],
          );

          if (sempit) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                informasi,
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: aksi,
                ),
              ],
            );
          }

          return Row(
            children: [
              Expanded(child: informasi),
              const SizedBox(width: 10),
              aksi,
            ],
          );
        },
      ),
    );
  }

  // =========================================
  // KARTU AKSES AKTIF
  // =========================================

  Widget kartuAktif(
    Map<String, String> item,
    int index,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(
          color: sekunder,
          width: 0.8,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final informasi = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item['nama'] ?? '',
                style: const TextStyle(
                  color: teks,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                item['tindakan'] ?? '',
                style: const TextStyle(
                  color: teks,
                  fontSize: 9,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                item['waktu'] ?? '',
                style: const TextStyle(
                  color: sekunder,
                  fontSize: 8,
                ),
              ),
            ],
          );

          if (constraints.maxWidth < 340) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                informasi,
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: tombolCabut(index),
                ),
              ],
            );
          }

          return Row(
            children: [
              Expanded(child: informasi),
              const SizedBox(width: 8),
              tombolCabut(index),
            ],
          );
        },
      ),
    );
  }

  // =========================================
  // KARTU RIWAYAT
  // =========================================

  Widget kartuRiwayat(Map<String, String> item) {
    final status = item['status'] ?? '';
    final Color warnaStatus;

    switch (status) {
      case 'Ditolak':
        warnaStatus = merah;
        break;
      case 'Disetujui':
        warnaStatus = hijau;
        break;
      case 'Dicabut':
        warnaStatus = biru;
        break;
      default:
        warnaStatus = sekunder;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: garis),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['nama'] ?? '',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: teks,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item['tindakan'] ?? '',
                  style: const TextStyle(
                    fontSize: 9,
                    color: teks,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item['waktu'] ?? '',
                  style: const TextStyle(
                    fontSize: 8,
                    color: sekunder,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 5,
            ),
            decoration: BoxDecoration(
              color: warnaStatus.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Text(
              status,
              style: TextStyle(
                fontSize: 8,
                color: warnaStatus,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================
  // PESAN KOSONG
  // =========================================

  Widget pesanKosong(String pesan) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: 30,
        horizontal: 15,
      ),
      child: Column(
        children: [
          const Icon(
            Icons.inbox_outlined,
            color: sekunder,
            size: 30,
          ),
          const SizedBox(height: 9),
          Text(
            pesan,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 10,
              color: sekunder,
            ),
          ),
        ],
      ),
    );
  }

  // =========================================
  // KONTEN TAB
  // =========================================

  Widget kontenTab() {
    switch (tabAktif) {
      case 'Menunggu':
        if (permintaanMenunggu.isEmpty) {
          return pesanKosong(
            'Tidak ada permintaan yang menunggu.',
          );
        }

        return Column(
          children: List.generate(
            permintaanMenunggu.length,
            (index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: kartuMenunggu(
                  permintaanMenunggu[index],
                  index,
                ),
              );
            },
          ),
        );

      case 'Aktif':
        if (aksesAktif.isEmpty) {
          return pesanKosong(
            'Belum ada akses yang aktif.',
          );
        }

        return Column(
          children: List.generate(
            aksesAktif.length,
            (index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: kartuAktif(
                  aksesAktif[index],
                  index,
                ),
              );
            },
          ),
        );

      case 'Riwayat':
        if (riwayat.isEmpty) {
          return pesanKosong(
            'Belum ada riwayat permintaan.',
          );
        }

        return Column(
          children: riwayat.map((item) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: kartuRiwayat(item),
            );
          }).toList(),
        );

      default:
        return const SizedBox.shrink();
    }
  }

  // =========================================
  // KONTEN UTAMA
  // =========================================

  Widget kontenPermintaan({
    required bool compact,
  }) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        compact ? 18 : 28,
        compact ? 25 : 30,
        compact ? 18 : 28,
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
                'PERMINTAAN AKSES',
                style: TextStyle(
                  color: teks,
                  fontSize: compact ? 19 : 23,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 19),

              // TAB
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  tombolTab(
                    judul:
                        'Menunggu (${permintaanMenunggu.length})',
                    nilai: 'Menunggu',
                  ),
                  tombolTab(
                    judul: 'Aktif (${aksesAktif.length})',
                    nilai: 'Aktif',
                  ),
                  tombolTab(
                    judul: 'Riwayat',
                    nilai: 'Riwayat',
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // JUDUL TAB
              Text(
                tabAktif == 'Menunggu'
                    ? 'Permintaan yang menunggu persetujuan'
                    : tabAktif == 'Aktif'
                        ? 'Akses sedang aktif'
                        : 'Riwayat permintaan akses',
                style: const TextStyle(
                  color: teks,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 13),

              // KONTEN SESUAI TAB
              kontenTab(),

              const SizedBox(height: 22),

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

            // KONTEN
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
                      child: kontenPermintaan(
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
