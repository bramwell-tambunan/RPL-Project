import 'package:flutter/material.dart';

import '../../config/app_routes.dart';
import '../../services/barang_service.dart';
import 'admin_inventory_store.dart';

// =============================================
// WARNA
// =============================================

const Color keluarCoklat = Color(0xFF592301);
const Color keluarPeach = Color(0xFFFFD6B4);
const Color keluarGaris = Color(0xFFE5C3A8);
const Color keluarTeks = Color(0xFF35251B);
const Color keluarSekunder = Color(0xFF87624B);

class BarangKeluarAdmin extends StatefulWidget {
  const BarangKeluarAdmin({super.key});

  @override
  State<BarangKeluarAdmin> createState() =>
      _BarangKeluarAdminState();
}

class _BarangKeluarAdminState extends State<BarangKeluarAdmin> {
  // =============================================
  // CONTROLLER
  // =============================================

  final TextEditingController tanggalController =
      TextEditingController();

  final TextEditingController jumlahController =
      TextEditingController();

  // =============================================
  // DATA FORM
  // =============================================

  DateTime tanggalDipilih = DateTime.now();

  String? kodeBarangDipilih;
  String alasanDipilih = 'Dipakai';
  String pesanError = '';

  // Data stok diambil dari sumber yang sama
  // dengan halaman Data Barang Admin.
  List<Map<String, dynamic>> get daftarBarang =>
      AdminInventoryStore.barang;

  List<Map<String, dynamic>> get riwayat =>
      BarangService.daftarBarangKeluar;

  bool sedangMenyimpan = false;

  // =============================================
  // INIT DAN DISPOSE
  // =============================================

  @override
  void initState() {
    super.initState();

    tanggalController.text =
        formatTanggal(DateTime.now());
    _muatData();
  }

  Future<void> _muatData() async {
    try {
      await BarangService.fetchAll();
      if (mounted) setState(() {});
    } catch (e) {
      tampilkanPesan(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  @override
  void dispose() {
    tanggalController.dispose();
    jumlahController.dispose();
    super.dispose();
  }

  // =============================================
  // FORMAT TANGGAL
  // =============================================

  String formatTanggal(DateTime tanggal) {
    const bulan = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];

    return '${tanggal.day} ${bulan[tanggal.month - 1]}';
  }

  // =============================================
  // BARANG TERPILIH
  // =============================================

  Map<String, dynamic>? get barangTerpilih {
    if (kodeBarangDipilih == null) return null;

    for (final item in daftarBarang) {
      if (item['kode'].toString() == kodeBarangDipilih) {
        return item;
      }
    }

    return null;
  }

  // =============================================
  // NOTIFIKASI
  // =============================================

  void tampilkanPesan(
    String pesan, {
    Color warna = keluarCoklat,
  }) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(pesan),
          backgroundColor: warna,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  // =============================================
  // PILIH TANGGAL
  // =============================================

  Future<void> pilihTanggal() async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: tanggalDipilih,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      helpText: 'Pilih tanggal barang keluar',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: keluarCoklat,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: keluarTeks,
            ),
          ),
          child: child!,
        );
      },
    );

    if (hasil == null || !mounted) return;

    setState(() {
      tanggalDipilih = hasil;
      tanggalController.text = formatTanggal(hasil);
      pesanError = '';
    });
  }

  // =============================================
  // SIMPAN BARANG KELUAR
  // =============================================

  Future<void> simpanBarangKeluar() async {
    if (sedangMenyimpan) return;
    FocusScope.of(context).unfocus();

    final item = barangTerpilih;

    final jumlah =
        int.tryParse(jumlahController.text.trim());

    // VALIDASI BARANG
    if (item == null) {
      setState(() {
        pesanError =
            'Silakan pilih barang terlebih dahulu.';
      });
      return;
    }

    // VALIDASI JUMLAH
    if (jumlah == null || jumlah <= 0) {
      setState(() {
        pesanError =
            'Jumlah barang harus lebih dari 0.';
      });
      return;
    }

    final int stok =
        (item['stok'] as num).toInt();

    final String nama =
        item['nama'].toString();

    final String satuan =
        item['satuan'].toString();

    // VALIDASI STOK TERSEDIA
    if (jumlah > stok) {
      setState(() {
        pesanError =
            'Barang keluar ditolak. $nama hanya tersedia '
            '$stok $satuan, sedangkan jumlah yang diminta '
            '$jumlah $satuan. Kurangi jumlahnya.';
      });
      return;
    }

    setState(() {
      sedangMenyimpan = true;
      pesanError = '';
    });

    try {
      await BarangService.simpanBarangKeluar(
        barang: item,
        tanggal: tanggalDipilih,
        jumlah: jumlah,
        alasan: alasanDipilih,
      );
      if (!mounted) return;
      setState(() {
        jumlahController.clear();
        kodeBarangDipilih = null;
        alasanDipilih = 'Dipakai';
        pesanError = '';
      });
      tampilkanPesan(
        'Barang keluar berhasil disimpan. Stok $nama berhasil diperbarui.',
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        pesanError = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() {
          sedangMenyimpan = false;
        });
      }
    }
  }

  // =============================================
  // NAVIGASI MENU
  // =============================================

  void bukaDataBarang() {
    Navigator.pushReplacementNamed(
      context,
      AppRoutes.dataBarang,
    );
  }

  // =============================================
  // KELUAR
  // =============================================

  void keluar() {
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.login,
      (route) => false,
    );
  }

  // =============================================
  // LABEL FORM
  // =============================================

  Widget labelForm(String judul) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Text(
        judul,
        style: const TextStyle(
          fontSize: 11,
          color: keluarTeks,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  // =============================================
  // DEKORASI INPUT
  // =============================================

  InputDecoration dekorasiInput(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        fontSize: 11,
        color: Colors.black38,
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 12,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(
          color: keluarGaris,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(
          color: keluarGaris,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(
          color: keluarCoklat,
          width: 1.5,
        ),
      ),
    );
  }

  // =============================================
  // INPUT TANGGAL
  // =============================================

  Widget inputTanggal() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        labelForm('Tanggal'),

        TextField(
          controller: tanggalController,
          readOnly: true,
          onTap: pilihTanggal,
          style: const TextStyle(
            fontSize: 11,
            color: keluarTeks,
          ),
          decoration: dekorasiInput(
            'Pilih tanggal',
          ).copyWith(
            suffixIcon: const Icon(
              Icons.calendar_today_outlined,
              size: 16,
              color: keluarSekunder,
            ),
          ),
        ),
      ],
    );
  }

  // =============================================
  // INPUT BARANG
  // =============================================

  Widget inputBarang() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        labelForm('Barang'),

        DropdownButtonFormField<String>(
          initialValue: kodeBarangDipilih,
          isExpanded: true,
          decoration: dekorasiInput('Pilih barang'),
          style: const TextStyle(
            fontSize: 11,
            color: keluarTeks,
          ),
          items: daftarBarang.map((item) {
            return DropdownMenuItem<String>(
              value: item['kode'].toString(),
              child: Text(
                item['nama'].toString(),
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              kodeBarangDipilih = value;
              pesanError = '';
            });
          },
        ),

        if (barangTerpilih != null) ...[
          const SizedBox(height: 6),

          Text(
            'Stok tersedia: '
            '${barangTerpilih!['stok']} '
            '${barangTerpilih!['satuan']}',
            style: const TextStyle(
              fontSize: 10,
              color: keluarSekunder,
            ),
          ),
        ],
      ],
    );
  }

  // =============================================
  // INPUT JUMLAH
  // =============================================

  Widget inputJumlah() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        labelForm('Jumlah'),

        TextField(
          controller: jumlahController,
          keyboardType: TextInputType.number,
          style: const TextStyle(
            fontSize: 11,
            color: keluarTeks,
          ),
          decoration: dekorasiInput(
            'Masukkan jumlah barang',
          ),
          onChanged: (_) {
            if (pesanError.isNotEmpty) {
              setState(() {
                pesanError = '';
              });
            }
          },
        ),
      ],
    );
  }

  // =============================================
  // PILIHAN ALASAN
  // =============================================

  Widget pilihanAlasan({
    required String judul,
  }) {
    final aktif = alasanDipilih == judul;

    return Expanded(
      child: SizedBox(
        height: 39,
        child: OutlinedButton(
          onPressed: () {
            setState(() {
              alasanDipilih = judul;
            });
          },
          style: OutlinedButton.styleFrom(
            backgroundColor:
                aktif ? keluarCoklat : Colors.white,
            foregroundColor:
                aktif ? Colors.white : keluarTeks,
            side: BorderSide(
              color: aktif
                  ? keluarCoklat
                  : Colors.grey,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: 4,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(9),
            ),
          ),
          child: Text(
            judul,
            style: const TextStyle(
              fontSize: 10,
            ),
          ),
        ),
      ),
    );
  }

  // =============================================
  // FORM BARANG KELUAR
  // =============================================

  Widget kartuForm() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(
          color: keluarGaris,
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // PESAN VALIDASI
          if (pesanError.isNotEmpty) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: const Color(0xFFFFDADA),
                border: Border.all(
                  color: const Color(0xFFFF9D9D),
                ),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: Colors.red,
                    size: 17,
                  ),

                  const SizedBox(width: 8),

                  Expanded(
                    child: Text(
                      pesanError,
                      style: const TextStyle(
                        fontSize: 10,
                        height: 1.4,
                        color: Color(0xFF792525),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),
          ],

          inputTanggal(),

          const SizedBox(height: 12),

          inputBarang(),

          const SizedBox(height: 12),

          inputJumlah(),

          const SizedBox(height: 13),

          labelForm('Alasan'),

          Row(
            children: [
              pilihanAlasan(judul: 'Dipakai'),
              const SizedBox(width: 9),
              pilihanAlasan(judul: 'Rusak'),
              const SizedBox(width: 9),
              pilihanAlasan(judul: 'Kedaluwarsa'),
            ],
          ),

          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            height: 42,
            child: ElevatedButton(
              onPressed: simpanBarangKeluar,
              style: ElevatedButton.styleFrom(
                backgroundColor: keluarCoklat,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
              child: const Text(
                'Simpan',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =============================================
  // RIWAYAT BARANG KELUAR
  // =============================================

  Widget kartuRiwayat() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(
          color: keluarGaris,
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(4, 3, 4, 12),
            child: Text(
              'Riwayat barang keluar',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: keluarTeks,
              ),
            ),
          ),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: 560,
              child: Column(
                children: [
                  // HEADER TABEL
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 9,
                    ),
                    decoration: const BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: keluarGaris,
                        ),
                      ),
                    ),
                    child: const Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: Text(
                            'Tanggal',
                            style: TextStyle(
                              fontSize: 10,
                              color: keluarSekunder,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: Text(
                            'Barang',
                            style: TextStyle(
                              fontSize: 10,
                              color: keluarSekunder,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            'Jumlah',
                            style: TextStyle(
                              fontSize: 10,
                              color: keluarSekunder,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: Text(
                            'Alasan',
                            style: TextStyle(
                              fontSize: 10,
                              color: keluarSekunder,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // BARIS RIWAYAT
                  if (riwayat.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(25),
                      child: Text(
                        'Belum ada riwayat barang keluar.',
                        style: TextStyle(
                          fontSize: 10,
                          color: keluarSekunder,
                        ),
                      ),
                    )
                  else
                    ...riwayat.map((item) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 17,
                        ),
                        decoration: const BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: Color(0xFFF0D9C8),
                            ),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: Text(
                                item['tanggal'] ?? '',
                                style: const TextStyle(
                                  fontSize: 9,
                                  color: keluarTeks,
                                ),
                              ),
                            ),

                            Expanded(
                              flex: 3,
                              child: Text(
                                item['barang'] ?? '',
                                style: const TextStyle(
                                  fontSize: 9,
                                  color: keluarTeks,
                                ),
                              ),
                            ),

                            Expanded(
                              flex: 2,
                              child: Text(
                                item['jumlah'] ?? '',
                                style: const TextStyle(
                                  fontSize: 9,
                                  color: keluarTeks,
                                ),
                              ),
                            ),

                            Expanded(
                              flex: 3,
                              child: Text(
                                item['alasan'] ?? '',
                                style: const TextStyle(
                                  fontSize: 9,
                                  color: keluarTeks,
                                ),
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
        ],
      ),
    );
  }

  // =============================================
  // ITEM SIDEBAR
  // =============================================

  Widget menuSidebar({
    required String judul,
    required IconData icon,
    required bool aktif,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 4,
      ),
      child: Material(
        color: aktif
            ? Colors.white.withValues(alpha: 0.35)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 19,
                  color: Colors.white,
                ),

                const SizedBox(width: 10),

                Text(
                  judul,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: aktif
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // =============================================
  // SIDEBAR ADMIN
  // =============================================

  Widget sidebar({required bool mobile}) {
    return Container(
      width: mobile ? 250 : 180,
      color: keluarCoklat,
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
                      const Padding(
                        padding: EdgeInsets.fromLTRB(
                          22,
                          28,
                          15,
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
                                fontSize: 27,
                                height: 1.05,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            SizedBox(height: 8),

                            Text(
                              'Persediaan Barang',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 9,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const Divider(
                        color: Colors.white24,
                      ),

                      menuSidebar(
                        judul: 'Data Barang',
                        icon: Icons.inventory_2_outlined,
                        aktif: false,
                        onTap: bukaDataBarang,
                      ),

                      menuSidebar(
                        judul: 'Barang Keluar',
                        icon: Icons.output_outlined,
                        aktif: true,
                        onTap: () {},
                      ),

                      const Spacer(),

                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Admin Dewis',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 10,
                              ),
                            ),

                            const SizedBox(height: 5),

                            const Text(
                              'Administrator',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 9,
                              ),
                            ),

                            const SizedBox(height: 10),

                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: keluar,
                                icon: const Icon(
                                  Icons.logout,
                                  size: 15,
                                ),
                                label: const Text(
                                  'Keluar',
                                  style: TextStyle(
                                    fontSize: 10,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  side: const BorderSide(
                                    color: Colors.white54,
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

  // =============================================
  // KONTEN UTAMA
  // =============================================

  Widget kontenUtama({
    required bool compact,
  }) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(compact ? 17 : 28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 950,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'BARANG KELUAR',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 28),

              kartuForm(),

              const SizedBox(height: 18),

              kartuRiwayat(),

              const SizedBox(height: 25),

              const Center(
                child: Text(
                  'THE DEWIS • Sistem Informasi Persediaan Barang',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 9,
                    color: keluarSekunder,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =============================================
  // BUILD
  // =============================================

  @override
  Widget build(BuildContext context) {
    final lebar = MediaQuery.of(context).size.width;

    final desktop = lebar >= 800;
    final compact = lebar < 650;

    return Scaffold(
      backgroundColor: keluarPeach,

      drawer: desktop
          ? null
          : Drawer(
              width: 250,
              child: sidebar(mobile: true),
            ),

      body: SafeArea(
        child: Row(
          children: [
            if (desktop)
              sidebar(mobile: false),

            Expanded(
              child: Column(
                children: [
                  // HEADER MOBILE
                  if (!desktop)
                    Container(
                      height: 55,
                      color: keluarCoklat,
                      padding:
                          const EdgeInsets.symmetric(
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
                    child: kontenUtama(
                      compact: compact,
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