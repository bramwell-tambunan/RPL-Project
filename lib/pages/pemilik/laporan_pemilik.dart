
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../config/app_routes.dart';
import '../../services/barang_service.dart';
import '../admin/admin_inventory_store.dart';

class LaporanPemilik extends StatefulWidget {
  const LaporanPemilik({super.key});

  @override
  State<LaporanPemilik> createState() => _LaporanPemilikState();
}

class _LaporanPemilikState extends State<LaporanPemilik> {
  // =====================================================
  // WARNA
  // =====================================================

  static const Color cokelat = Color(0xFF592301);
  static const Color peach = Color(0xFFFFD6B4);
  static const Color garis = Color(0xFFD5B9A4);
  static const Color teks = Color(0xFF35251B);
  static const Color sekunder = Color(0xFF87624B);
  static const Color putih = Colors.white;

  // =====================================================
  // STATE
  // =====================================================

  String jenisLaporan = 'Keluar';
  String periodeAktif = 'Semua data';

  DateTime? tanggalDipilih;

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

  // =====================================================
  // DATA BARANG MASUK DARI SPREADSHEET
  // =====================================================

  List<Map<String, dynamic>> get dataMasuk {
    return BarangService.daftarBarangMasuk.map((item) {
      return {
        'tanggal': item['tanggal']?.toString() ?? '-',
        'tanggalValue': item['tanggalValue'],
        'barang': item['barang']?.toString() ?? '-',
        'jumlah': item['jumlah']?.toString() ?? '0',
        'alasan': item['pemasok']?.toString() ?? '-',
        'aktivitas': 'Masuk',
      };
    }).toList();
  }

  // =====================================================
  // DATA BARANG KELUAR DARI SPREADSHEET
  // =====================================================

  List<Map<String, dynamic>> get dataKeluar {
    return BarangService.daftarBarangKeluar.map((item) {
      return {
        'tanggal': item['tanggal']?.toString() ?? '-',
        'tanggalValue': item['tanggalValue'],
        'barang': item['barang']?.toString() ?? '-',
        'jumlah': item['jumlah']?.toString() ?? '0',
        'alasan': item['alasan']?.toString() ?? '-',
        'aktivitas': 'Keluar',
      };
    }).toList();
  }

  // =====================================================
  // DATA STOK DARI ADMIN
  // =====================================================

  List<Map<String, dynamic>> get dataStok {
    return AdminInventoryStore.barang.map((item) {
      return {
        'tanggal': 'Saat ini',
        'tanggalValue': null,
        'barang': item['nama']?.toString() ?? '-',
        'jumlah': '${item['stok'] ?? 0} ${item['satuan'] ?? ''}',
        'alasan': item['kategori']?.toString() ?? '-',
        'aktivitas': 'Stok',
      };
    }).toList();
  }

  // =====================================================
  // DATA LAPORAN
  // =====================================================

  List<Map<String, dynamic>> get dataDasar {
    switch (jenisLaporan) {
      case 'Stok':
        return dataStok;
      case 'Masuk':
        return dataMasuk;
      case 'Keluar':
      default:
        return dataKeluar;
    }
  }

  // =====================================================
  // FILTER PERIODE
  // =====================================================

  List<Map<String, dynamic>> get dataLaporan {
    final data = dataDasar;

    if (jenisLaporan == 'Stok' ||
        periodeAktif == 'Semua data') {
      return data;
    }

    if (periodeAktif == 'Pilih tanggal') {
      if (tanggalDipilih == null) return data;

      return data.where((item) {
        final tanggal = item['tanggalValue'] as DateTime?;

        if (tanggal == null) return false;

        return tanggal.year == tanggalDipilih!.year &&
            tanggal.month == tanggalDipilih!.month &&
            tanggal.day == tanggalDipilih!.day;
      }).toList();
    }

    final sekarang = DateTime.now();

    if (periodeAktif == 'Bulan ini') {
      return data.where((item) {
        final tanggal = item['tanggalValue'] as DateTime?;

        if (tanggal == null) return false;

        return tanggal.year == sekarang.year &&
            tanggal.month == sekarang.month;
      }).toList();
    }

    if (periodeAktif == '7 hari') {
      final awal = DateTime(
        sekarang.year,
        sekarang.month,
        sekarang.day,
      ).subtract(const Duration(days: 6));

      final akhir = DateTime(
        sekarang.year,
        sekarang.month,
        sekarang.day,
        23,
        59,
        59,
      );

      return data.where((item) {
        final tanggal = item['tanggalValue'] as DateTime?;

        if (tanggal == null) return false;

        return !tanggal.isBefore(awal) &&
            !tanggal.isAfter(akhir);
      }).toList();
    }

    return data;
  }

  // =====================================================
  // NOTIFIKASI
  // =====================================================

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

  // =====================================================
  // NAVIGASI SIDEBAR
  // =====================================================

  void navigasi(String judul) {
    final Map<String, String> routes = {
      'dashboard': AppRoutes.dashboardPemilik,
      'perlu dibeli': AppRoutes.perluDibeliPemilik,
      'stok barang': AppRoutes.stokBarangPemilik,
      'permintaan': AppRoutes.permintaanPemilik,
      'daftar pengguna': AppRoutes.daftarPenggunaPemilik,
      'laporan': AppRoutes.laporanPemilik,
    };

    final routeTujuan =
        routes[judul.trim().toLowerCase()];

    if (routeTujuan == null) {
      tampilkanPesan('Halaman tidak ditemukan.');
      return;
    }

    final mobile = MediaQuery.of(context).size.width < 850;
    final navigator = Navigator.of(context);

    if (mobile) {
      navigator.pop();
    }

    if (routeTujuan == AppRoutes.laporanPemilik) {
      return;
    }

    navigator.pushReplacementNamed(routeTujuan);
  }

  // =====================================================
  // LOGOUT
  // =====================================================

  void keluar() {
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.login,
      (route) => false,
    );
  }

  // =====================================================
// SIDEBAR - SAMA DENGAN HALAMAN STOK BARANG
// =====================================================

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
                  crossAxisAlignment: CrossAxisAlignment.start,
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
                        crossAxisAlignment: CrossAxisAlignment.start,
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
                      final judul = item['judul'] as String;
                      final ikon = item['ikon'] as IconData;
                      final aktif = judul == 'Laporan';

                      return Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal:
                              compact && !mobile ? 7 : 10,
                          vertical: 3,
                        ),
                        child: Material(
                          color: aktif
                              ? Colors.white.withValues(alpha: 0.35)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(7),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(7),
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
                                        color: const Color(0xFFD9C5B5),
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
                                      overflow: TextOverflow.ellipsis,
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
                        crossAxisAlignment: CrossAxisAlignment.start,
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
                                style: TextStyle(fontSize: 10),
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
  // =====================================================
  // TOMBOL JENIS LAPORAN
  // =====================================================

  Widget tombolJenis(String judul) {
    final aktif = jenisLaporan == judul;

    return SizedBox(
      height: 36,
      child: ElevatedButton(
        onPressed: () {
          setState(() {
            jenisLaporan = judul;
            periodeAktif = 'Semua data';
            tanggalDipilih = null;
          });
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: aktif ? cokelat : putih,
          foregroundColor: aktif ? putih : teks,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 19),
          side: BorderSide(
            color: aktif ? cokelat : garis,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        child: Text(
          judul,
          style: const TextStyle(fontSize: 11),
        ),
      ),
    );
  }

  // =====================================================
  // TOMBOL PERIODE
  // =====================================================

  Widget tombolPeriode(String judul) {
    final aktif = periodeAktif == judul;

    return SizedBox(
      height: 36,
      child: OutlinedButton(
        onPressed: () {
          setState(() {
            periodeAktif = judul;

            if (judul != 'Pilih tanggal') {
              tanggalDipilih = null;
            }
          });
        },
        style: OutlinedButton.styleFrom(
          backgroundColor: aktif ? cokelat : putih,
          foregroundColor: aktif ? putih : teks,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          side: BorderSide(
            color: aktif ? cokelat : garis,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: Text(
          judul,
          style: const TextStyle(fontSize: 10),
        ),
      ),
    );
  }

  // =====================================================
  // PILIH TANGGAL
  // =====================================================

  Future<void> pilihTanggal() async {
    final tanggal = await showDatePicker(
      context: context,
      initialDate: tanggalDipilih ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: cokelat,
              onPrimary: putih,
              onSurface: teks,
            ),
          ),
          child: child!,
        );
      },
    );

    if (tanggal != null && mounted) {
      setState(() {
        tanggalDipilih = tanggal;
        periodeAktif = 'Pilih tanggal';
      });
    }
  }

  String get labelTanggal {
    if (tanggalDipilih == null) return 'Pilih tanggal';

    final t = tanggalDipilih!;

    return '${t.day.toString().padLeft(2, '0')}/'
        '${t.month.toString().padLeft(2, '0')}/${t.year}';
  }

  Widget tombolTanggal() {
    return SizedBox(
      height: 36,
      child: OutlinedButton.icon(
        onPressed: pilihTanggal,
        icon: const Icon(
          Icons.calendar_today_outlined,
          size: 12,
        ),
        label: Text(
          labelTanggal,
          style: const TextStyle(fontSize: 10),
        ),
        style: OutlinedButton.styleFrom(
          backgroundColor: putih,
          foregroundColor: teks,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          side: const BorderSide(color: garis),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }

  // =====================================================
  // EKSPOR CSV
  // =====================================================

  String formatCsv(String value) {
    final perluKutip = value.contains(',') ||
        value.contains('"') ||
        value.contains('\n');

    if (!perluKutip) return value;

    return '"${value.replaceAll('"', '""')}"';
  }

  Future<void> eksporCsv() async {
    final data = dataLaporan;

    if (data.isEmpty) {
      tampilkanPesan('Tidak ada data untuk disalin.');
      return;
    }

    final buffer = StringBuffer();

    buffer.writeln('Tanggal,Barang,Jumlah,Alasan,Aktivitas');

    for (final item in data) {
      final baris = [
        item['tanggal']?.toString() ?? '',
        item['barang']?.toString() ?? '',
        item['jumlah']?.toString() ?? '',
        item['alasan']?.toString() ?? '',
        item['aktivitas']?.toString() ?? '',
      ];

      buffer.writeln(
        baris.map((value) => formatCsv(value)).join(','),
      );
    }

    await Clipboard.setData(
      ClipboardData(text: buffer.toString()),
    );

    if (!mounted) return;

    tampilkanPesan(
      'CSV berhasil disalin. Tempelkan ke Excel.',
    );
  }

  Widget tombolEkspor() {
    return SizedBox(
      height: 36,
      child: OutlinedButton.icon(
        onPressed: eksporCsv,
        icon: const Icon(
          Icons.copy_outlined,
          size: 13,
        ),
        label: const Text(
          'Salin CSV',
          style: TextStyle(fontSize: 10),
        ),
        style: OutlinedButton.styleFrom(
          backgroundColor: putih,
          foregroundColor: cokelat,
          padding: const EdgeInsets.symmetric(horizontal: 13),
          side: const BorderSide(color: garis),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }

  // =====================================================
  // KARTU RINGKASAN
  // =====================================================

  Widget kartuRingkasan({
    required String judul,
    required String nilai,
    required IconData ikon,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: putih,
          border: Border.all(color: garis),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: peach,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                ikon,
                color: cokelat,
                size: 18,
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    judul,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: sekunder,
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    nilai,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: teks,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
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

  Widget ringkasan() {
    return Row(
      children: [
        kartuRingkasan(
          judul: 'Jumlah data',
          nilai: dataLaporan.length.toString(),
          ikon: Icons.receipt_long_outlined,
        ),
        const SizedBox(width: 10),
        kartuRingkasan(
          judul: 'Jenis laporan',
          nilai: jenisLaporan,
          ikon: Icons.analytics_outlined,
        ),
      ],
    );
  }

  // =====================================================
  // HEADER TABEL DESKTOP
  // =====================================================

  Widget headerTabel() {
    const style = TextStyle(
      fontSize: 11,
      color: sekunder,
      fontWeight: FontWeight.bold,
    );

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 13,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFFFFF5EE),
        border: Border(
          bottom: BorderSide(color: Color(0xFFF0D9C8)),
        ),
      ),
      child: const Row(
        children: [
          SizedBox(
            width: 115,
            child: Text('Tanggal', style: style),
          ),
          Expanded(
            flex: 3,
            child: Text('Barang', style: style),
          ),
          Expanded(
            flex: 2,
            child: Text('Jumlah', style: style),
          ),
          Expanded(
            flex: 2,
            child: Text('Alasan / Kategori', style: style),
          ),
          SizedBox(
            width: 80,
            child: Text(
              'Aktivitas',
              textAlign: TextAlign.end,
              style: style,
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // BARIS TABEL DESKTOP
  // =====================================================
Widget barisTabel(Map<String, dynamic> item) {
  final aktivitas = item['aktivitas']?.toString() ?? '-';

  return Container(
    padding: const EdgeInsets.symmetric(
      horizontal: 12,
      vertical: 14,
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
      children: [
        SizedBox(
          width: 115,
          child: Text(
            item['tanggal']?.toString() ?? '-',
            style: const TextStyle(
              color: teks,
              fontSize: 11,
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: Text(
            item['barang']?.toString() ?? '-',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: teks,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Expanded(
          flex: 2,
          child: Text(
            item['jumlah']?.toString() ?? '-',
            style: const TextStyle(
              color: teks,
              fontSize: 11,
            ),
          ),
        ),
        Expanded(
          flex: 2,
          child: Text(
            item['alasan']?.toString() ?? '-',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: teks,
              fontSize: 11,
            ),
          ),
        ),
        SizedBox(
          width: 80,
          child: Align(
            alignment: Alignment.centerRight,
            child: labelAktivitas(aktivitas),
          ),
        ),
      ],
    ),
  );
}

  Widget labelAktivitas(String aktivitas) {
    final warna = aktivitas == 'Masuk'
        ? const Color(0xFF287A46)
        : aktivitas == 'Keluar'
            ? const Color(0xFFB94A3D)
            : cokelat;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: warna.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        aktivitas,
        style: TextStyle(
          color: warna,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // =====================================================
  // TABEL DESKTOP
  // =====================================================

  Widget tabelDesktop() {
    final data = dataLaporan;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: putih,
        border: Border.all(color: garis),
        borderRadius: BorderRadius.circular(10),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            judulTabel(data.length),

            const Divider(height: 1, color: Color(0xFFF0D9C8)),

            headerTabel(),

            if (data.isEmpty)
              pesanKosong()
            else
              ...data.map(barisTabel),
          ],
        ),
      ),
    );
  }

  // =====================================================
  // JUDUL TABEL
  // =====================================================

  Widget judulTabel(int jumlah) {
    return Padding(
      padding: const EdgeInsets.all(15),
      child: Row(
        children: [
          const Icon(
            Icons.bar_chart,
            color: cokelat,
            size: 20,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              'Laporan Barang $jenisLaporan',
              style: const TextStyle(
                color: teks,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Text(
            '$jumlah data',
            style: const TextStyle(
              color: sekunder,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // KARTU LAPORAN MOBILE
  // =====================================================

  Widget kartuLaporan(Map<String, dynamic> item) {
    final aktivitas = item['aktivitas']?.toString() ?? '-';

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: putih,
        border: Border.all(color: garis),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  item['barang']?.toString() ?? '-',
                  style: const TextStyle(
                    color: teks,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              labelAktivitas(aktivitas),
            ],
          ),

          const SizedBox(height: 10),

          const Divider(
            color: Color(0xFFF0D9C8),
            height: 1,
          ),

          const SizedBox(height: 9),

          barisInformasi(
            'Tanggal',
            item['tanggal']?.toString() ?? '-',
          ),

          const SizedBox(height: 7),

          barisInformasi(
            'Jumlah',
            item['jumlah']?.toString() ?? '-',
          ),

          const SizedBox(height: 7),

          barisInformasi(
            jenisLaporan == 'Stok' ? 'Kategori' : 'Alasan',
            item['alasan']?.toString() ?? '-',
          ),
        ],
      ),
    );
  }

  Widget barisInformasi(String judul, String nilai) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 75,
          child: Text(
            judul,
            style: const TextStyle(
              color: sekunder,
              fontSize: 10,
            ),
          ),
        ),
        const Text(
          ': ',
          style: TextStyle(
            color: sekunder,
            fontSize: 10,
          ),
        ),
        Expanded(
          child: Text(
            nilai,
            style: const TextStyle(
              color: teks,
              fontSize: 10,
            ),
          ),
        ),
      ],
    );
  }

  // =====================================================
  // TABEL MOBILE
  // =====================================================

  Widget tabelMobile() {
    final data = dataLaporan;

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: putih,
            border: Border.all(color: garis),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.bar_chart,
                color: cokelat,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Laporan Barang $jenisLaporan',
                  style: const TextStyle(
                    color: teks,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
              Text(
                '${data.length} data',
                style: const TextStyle(
                  color: sekunder,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),

        if (data.isEmpty)
          pesanKosong()
        else
          ...data.map(kartuLaporan),
      ],
    );
  }

  // =====================================================
  // PESAN KOSONG
  // =====================================================

  Widget pesanKosong() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 35),
      child: const Column(
        children: [
          Icon(
            Icons.inbox_outlined,
            size: 35,
            color: sekunder,
          ),
          SizedBox(height: 10),
          Text(
            'Tidak ada data laporan.',
            style: TextStyle(
              color: sekunder,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // KONTEN UTAMA
  // =====================================================

  Widget kontenLaporan({
    required bool compact,
  }) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        compact ? 15 : 30,
        compact ? 22 : 30,
        compact ? 15 : 30,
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
              const Text(
                'LAPORAN',
                style: TextStyle(
                  color: teks,
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 6),

              const Text(
                'Pantau dan lihat ringkasan data persediaan barang.',
                style: TextStyle(
                  color: sekunder,
                  fontSize: 11,
                ),
              ),

              const SizedBox(height: 22),

              const Text(
                'Jenis Laporan',
                style: TextStyle(
                  color: teks,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 9),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  tombolJenis('Stok'),
                  tombolJenis('Masuk'),
                  tombolJenis('Keluar'),
                ],
              ),

              const SizedBox(height: 20),

              const Text(
                'Filter Periode',
                style: TextStyle(
                  color: teks,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 9),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  tombolPeriode('Semua data'),
                  tombolPeriode('7 hari'),
                  tombolPeriode('Bulan ini'),
                  tombolTanggal(),
                  tombolEkspor(),
                ],
              ),

              const SizedBox(height: 18),

              ringkasan(),

              const SizedBox(height: 18),

              // TAMPILAN TABEL MENYESUAIKAN LAYAR
              if (compact)
                tabelMobile()
              else
                tabelDesktop(),

              const SizedBox(height: 12),

              // KETERANGAN DATA
              if (jenisLaporan == 'Stok')
                catatan(
                  'Laporan stok menampilkan kondisi persediaan '
                  'terkini dari data barang Admin. Filter periode '
                  'tidak berlaku untuk laporan stok.',
                )
              else
                catatan(
                  'Data transaksi masuk dan keluar pada halaman '
                  'ini masih berupa data contoh dan belum terhubung '
                  'dengan riwayat transaksi aktual.',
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

  Widget catatan(String isi) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF5EE),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: garis),
      ),
      child: Text(
        isi,
        style: const TextStyle(
          color: sekunder,
          fontSize: 10,
          height: 1.5,
        ),
      ),
    );
  }

  // =====================================================
  // BUILD
  // =====================================================

  @override
  Widget build(BuildContext context) {
    final lebar = MediaQuery.of(context).size.width;

    // Sidebar permanen hanya untuk layar lebar.
    final desktop = lebar >= 850;
    final compact = lebar < 650;

    return Scaffold(
      backgroundColor: peach,

      // DRAWER UNTUK HP DAN TABLET KECIL
      drawer: desktop
          ? null
          : Drawer(
              width: 270,
              child: sidebar(compact: false),
            ),

      body: SafeArea(
        child: Row(
          children: [
            // SIDEBAR DESKTOP
            if (desktop)
              sidebar(
                compact: lebar < 1100,
              ),

            // KONTEN
            Expanded(
              child: Column(
                children: [
                  // HEADER UNTUK MOBILE DAN TABLET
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
                                  Scaffold.of(context).openDrawer();
                                },
                                icon: const Icon(
                                  Icons.menu,
                                  color: putih,
                                ),
                              );
                            },
                          ),

                          const Text(
                            'THE DEWIS',
                            style: TextStyle(
                              color: putih,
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
                              color: putih,
                            ),
                          ),
                        ],
                      ),
                    ),

                  Expanded(
                    child: SingleChildScrollView(
                      child: kontenLaporan(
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
