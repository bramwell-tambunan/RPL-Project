
import 'package:flutter/material.dart';
import '../../config/app_routes.dart';
import '../../services/barang_service.dart';
import '../admin/admin_inventory_store.dart';
import 'pengelola_sidebar.dart';

class PerluDibeliPengelola extends StatefulWidget {
  const PerluDibeliPengelola({super.key});

  @override
  State<PerluDibeliPengelola> createState() =>
      _PerluDibeliPengelolaState();
}

class _PerluDibeliPengelolaState
    extends State<PerluDibeliPengelola> {

  // WARNA
  static const Color cokelat = Color(0xFF592301);
  static const Color peach = Color(0xFFFFD6B4);
  static const Color garis = Color(0xFFE5C3A8);
  static const Color teks = Color(0xFF35251B);
  static const Color sekunder = Color(0xFF87624B);

  bool sudahDiberikan = false;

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

  int _angka(dynamic v) =>
      v is num ? v.toInt() : int.tryParse(v.toString()) ?? 0;

  // DATA BARANG YANG PERLU DIBELI
  List<Map<String, dynamic>> get daftarBarang {
    return AdminInventoryStore.barang.where((item) {
      return _angka(item['stok']) <= _angka(item['min']);
    }).toList();
  }

  // NAVIGASI
  void navigasi(String route) {
    final desktop =
        MediaQuery.of(context).size.width >= 750;

    if (!desktop) {
      Navigator.of(context).pop();
    }

    Navigator.pushReplacementNamed(
      context,
      route,
    );
  }

  // KELUAR
  void keluar() {
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.login,
      (route) => false,
    );
  }

  // NOTIFIKASI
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

  // MEMBERIKAN DAFTAR KEPADA PEMILIK
  void berikanKePemilik() {
    if (sudahDiberikan) {
      tampilkanPesan(
        'Daftar barang sudah ditandai diberikan kepada Pemilik.',
      );
      return;
    }

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          title: const Text(
            'Berikan ke Pemilik',
            style: TextStyle(
              color: cokelat,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            'Apakah daftar barang yang perlu dibeli '
            'akan diberikan kepada Pemilik?',
            style: TextStyle(
              color: teks,
              fontSize: 12,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text(
                'Batal',
                style: TextStyle(
                  color: sekunder,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);

                setState(() {
                  sudahDiberikan = true;
                });

                tampilkanPesan(
                  'Daftar ditandai sudah diberikan kepada Pemilik.',
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: cokelat,
                foregroundColor: Colors.white,
              ),
              child: const Text(
                'Konfirmasi',
                style: TextStyle(fontSize: 11),
              ),
            ),
          ],
        );
      },
    );
  }

  // TOMBOL UNDUH
  void unduhDaftar() {
    tampilkanPesan(
      'Fitur unduh file akan diaktifkan pada tahap berikutnya.',
    );
  }

  // TOMBOL AKSI
  Widget tombolAksi({
    required String judul,
    required VoidCallback aksi,
    required bool utama,
    IconData? ikon,
  }) {
    return SizedBox(
      height: 34,
      child: ElevatedButton.icon(
        onPressed: aksi,
        icon: ikon != null
            ? Icon(ikon, size: 13)
            : const SizedBox.shrink(),
        label: Text(
          judul,
          style: const TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w500,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor:
              utama ? cokelat : Colors.white,
          foregroundColor:
              utama ? Colors.white : cokelat,
          elevation: 0,
          padding: const EdgeInsets.symmetric(
            horizontal: 13,
          ),
          side: BorderSide(
            color: utama ? cokelat : garis,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }

  // STATUS BARANG
  Widget statusBarang() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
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
          fontSize: 9,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // TABEL BARANG
  Widget tabelBarang({required bool compact}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        10,
        10,
        10,
        5,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(
          color: garis,
          width: 1,
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowHeight: 42,
          dataRowMinHeight: compact ? 57 : 64,
          dataRowMaxHeight: compact ? 65 : 72,
          horizontalMargin: 5,
          columnSpacing: compact ? 13 : 23,
          headingTextStyle: const TextStyle(
            color: sekunder,
            fontSize: 9,
            fontWeight: FontWeight.w600,
          ),
          dataTextStyle: const TextStyle(
            color: teks,
            fontSize: 9,
          ),
          columns: const [
            DataColumn(
              label: Text('Kode'),
            ),
            DataColumn(
              label: Text('Nama'),
            ),
            DataColumn(
              label: Text('Kategori'),
            ),
            DataColumn(
              label: Text('Stok'),
            ),
            DataColumn(
              label: Text('Min.'),
            ),
            DataColumn(
              label: Text('Status'),
            ),
          ],
          rows: daftarBarang.map((item) {
            return DataRow(
              cells: [
                // KODE
                DataCell(
                  SizedBox(
                    width: 45,
                    child: Text(
                      item['kode'].toString(),
                      style: const TextStyle(
                        fontSize: 9,
                      ),
                    ),
                  ),
                ),

                // NAMA
                DataCell(
                  SizedBox(
                    width: compact ? 105 : 145,
                    child: Text(
                      item['nama'].toString(),
                      style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

                // KATEGORI
                DataCell(
                  SizedBox(
                    width: compact ? 100 : 130,
                    child: Text(
                      item['kategori'].toString(),
                      style: const TextStyle(
                        fontSize: 9,
                      ),
                    ),
                  ),
                ),

                // STOK
                DataCell(
                  Text(
                    '${_angka(item['stok'])} ${item['satuan'] ?? ''}',
                  ),
                ),

                // MINIMUM
                DataCell(
                  Text(
                    '${_angka(item['min'])}',
                  ),
                ),

                // STATUS
                DataCell(
                  statusBarang(),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  // KONTEN UTAMA
  Widget kontenPerluDibeli({
    required bool compact,
  }) {
    return Padding(
      padding: EdgeInsets.all(
        compact ? 15 : 30,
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
              const Text(
                'PERLU DIBELI',
                style: TextStyle(
                  color: teks,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              // TOMBOL AKSI
              Wrap(
                spacing: 9,
                runSpacing: 8,
                children: [
                  tombolAksi(
                    judul: sudahDiberikan
                        ? 'Sudah Diberikan'
                        : 'Berikan ke Pemilik',
                    aksi: berikanKePemilik,
                    utama: true,
                  ),

                  tombolAksi(
                    judul: 'Unduh',
                    aksi: unduhDaftar,
                    utama: false,
                    ikon: Icons.download_outlined,
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // TABEL
              tabelBarang(
                compact: compact,
              ),

              const SizedBox(height: 22),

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

  // BUILD HALAMAN
  @override
  Widget build(BuildContext context) {
    final desktop =
        MediaQuery.of(context).size.width >= 750;

    return Scaffold(
      backgroundColor: peach,

      // DRAWER MOBILE
      drawer: desktop
          ? null
          : Drawer(
              width: 260,
              child: PengelolaSidebar(
                mobile: true,
                currentRoute: AppRoutes.perluDibeli,
                onNavigate: navigasi,
                onLogout: keluar,
              ),
            ),

      body: SafeArea(
        child: Row(
          children: [
            // SIDEBAR DESKTOP
            if (desktop)
              PengelolaSidebar(
                currentRoute: AppRoutes.perluDibeli,
                onNavigate: navigasi,
                onLogout: keluar,
              ),

            // KONTEN HALAMAN
            Expanded(
              child: Column(
                children: [
                  // HEADER MOBILE
                  if (!desktop)
                    Container(
                      height: 58,
                      color: cokelat,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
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
                                  color: Colors.white,
                                ),
                              );
                            },
                          ),

                          const SizedBox(width: 5),

                          const Text(
                            'THE DEWIS',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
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
                              size: 19,
                            ),
                          ),
                        ],
                      ),
                    ),

                  // ISI HALAMAN
                  Expanded(
                    child: SingleChildScrollView(
                      child: kontenPerluDibeli(
                        compact: !desktop,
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
