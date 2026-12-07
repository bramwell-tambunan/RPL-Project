
import 'package:flutter/material.dart';
import '../../config/app_routes.dart';
import '../../services/barang_service.dart';
import '../admin/admin_inventory_store.dart';
import 'pengelola_sidebar.dart';

class BarangMasuk extends StatefulWidget {
  const BarangMasuk({super.key});

  @override
  State<BarangMasuk> createState() => _BarangMasukState();
}

class _BarangMasukState extends State<BarangMasuk> {
  // =============================================
  // WARNA
  // =============================================

  static const Color cokelat = Color(0xFF592301);
  static const Color peach = Color(0xFFFFD6B4);
  static const Color garis = Color(0xFFBFA58F);
  static const Color teks = Color(0xFF20150F);
  static const Color sekunder = Color(0xFF87624B);

  // =============================================
  // CONTROLLER DAN FORM
  // =============================================

  final formKey = GlobalKey<FormState>();

  final tanggalController = TextEditingController();
  final jumlahController = TextEditingController();
  final pemasokController = TextEditingController();

  DateTime? tanggalDipilih;
  String? idBarangDipilih;
  bool sedangMenyimpan = false;

  // =============================================
  // DATA RIWAYAT BARANG MASUK
  // =============================================

  List<Map<String, dynamic>> get daftarBarang => AdminInventoryStore.barang;
  List<Map<String, dynamic>> get riwayat => BarangService.daftarBarangMasuk;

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

  Map<String, dynamic>? get _barangTerpilih {
    if (idBarangDipilih == null) return null;
    for (final item in daftarBarang) {
      if (item['id_barang']?.toString() == idBarangDipilih) return item;
    }
    return null;
  }

  // =============================================
  // DISPOSE CONTROLLER
  // =============================================

  @override
  void dispose() {
    tanggalController.dispose();
    jumlahController.dispose();
    pemasokController.dispose();
    super.dispose();
  }

  // =============================================
  // FORMAT TANGGAL
  // =============================================

  String formatTanggal(DateTime tanggal) {
    final hari =
        tanggal.day.toString().padLeft(2, '0');

    final bulan =
        tanggal.month.toString().padLeft(2, '0');

    return '$hari/$bulan/${tanggal.year}';
  }

  // =============================================
  // PILIH TANGGAL DENGAN KALENDER
  // =============================================

  Future<void> pilihTanggal() async {
    FocusScope.of(context).unfocus();

    final hasil = await showDatePicker(
      context: context,
      initialDate: tanggalDipilih ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      helpText: 'Pilih tanggal barang masuk',
      cancelText: 'Batal',
      confirmText: 'Pilih',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: cokelat,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: teks,
            ),
          ),
          child: child!,
        );
      },
    );

    if (!mounted || hasil == null) return;

    setState(() {
      tanggalDipilih = hasil;
      tanggalController.text = formatTanggal(hasil);
    });
  }

  // =============================================
  // NAVIGASI SIDEBAR
  // =============================================

  void navigasi(String route) {
    if (MediaQuery.of(context).size.width < 750) {
      Navigator.of(context).pop();
    }

    Navigator.pushReplacementNamed(context, route);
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
  // NOTIFIKASI
  // =============================================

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

  // =============================================
  // DEKORASI INPUT
  // =============================================

  InputDecoration dekorasiInput(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        fontSize: 10,
        color: Colors.black38,
      ),
      isDense: true,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 10,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(
          color: garis,
          width: 1,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(
          color: garis,
          width: 1,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(
          color: cokelat,
          width: 1.3,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(
          color: Colors.red,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(
          color: Colors.red,
        ),
      ),
    );
  }

  // =============================================
  // LABEL FORM
  // =============================================

  Widget labelForm(String judul) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Text(
        judul,
        style: const TextStyle(
          color: teks,
          fontSize: 9,
          fontWeight: FontWeight.w500,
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

        TextFormField(
          controller: tanggalController,
          readOnly: true,
          onTap: pilihTanggal,
          style: const TextStyle(
            fontSize: 10,
            color: teks,
          ),
          decoration: dekorasiInput(
            'Pilih tanggal',
          ).copyWith(
            suffixIcon: const Icon(
              Icons.calendar_month_outlined,
              size: 17,
              color: cokelat,
            ),
            suffixIconConstraints: const BoxConstraints(
              minWidth: 38,
              minHeight: 35,
            ),
          ),
          validator: (value) {
            if (tanggalDipilih == null ||
                value == null ||
                value.trim().isEmpty) {
              return 'Tanggal wajib dipilih';
            }

            return null;
          },
        ),
      ],
    );
  }

  // =============================================
  // INPUT FORM UMUM
  // =============================================

  Widget inputForm({
    required String judul,
    required TextEditingController controller,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        labelForm(judul),

        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          textCapitalization: TextCapitalization.sentences,
          style: const TextStyle(
            fontSize: 10,
            color: teks,
          ),
          decoration: dekorasiInput(hint),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return '$judul wajib diisi';
            }

            if (judul == 'Jumlah') {
              final jumlah = int.tryParse(value.trim());

              if (jumlah == null || jumlah <= 0) {
                return 'Jumlah harus berupa angka lebih dari 0';
              }
            }

            return null;
          },
        ),
      ],
    );
  }

  // =============================================
  // SIMPAN BARANG MASUK
  // =============================================

  Future<void> simpanBarangMasuk() async {
    if (sedangMenyimpan) return;
    FocusScope.of(context).unfocus();

    final formValid =
        formKey.currentState?.validate() ?? false;

    if (!formValid) return;

    if (tanggalDipilih == null) {
      tampilkanPesan(
        'Silakan pilih tanggal melalui kalender.',
      );
      return;
    }

    final barang = _barangTerpilih;
    if (barang == null) {
      tampilkanPesan('Silakan pilih barang terlebih dahulu.');
      return;
    }

    final jumlah = int.tryParse(jumlahController.text.trim()) ?? 0;
    if (jumlah <= 0) {
      tampilkanPesan('Jumlah harus berupa angka lebih dari 0.');
      return;
    }

    setState(() {
      sedangMenyimpan = true;
    });

    try {
      await BarangService.simpanBarangMasuk(
        barang: barang,
        tanggal: tanggalDipilih!,
        jumlah: jumlah,
        pemasok: pemasokController.text.trim(),
      );
      if (!mounted) return;
      setState(() {
        tanggalController.clear();
        jumlahController.clear();
        pemasokController.clear();
        idBarangDipilih = null;
        tanggalDipilih = null;
      });
      tampilkanPesan('Data barang masuk berhasil disimpan.');
    } catch (e) {
      tampilkanPesan(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() {
          sedangMenyimpan = false;
        });
      }
    }
  }

  // =============================================
  // KARTU FORM BARANG MASUK
  // =============================================

  Widget formBarangMasuk() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        14,
        20,
        14,
        18,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(
          color: garis,
          width: 1,
        ),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // TANGGAL
            inputTanggal(),

            const SizedBox(height: 12),

            // BARANG
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                labelForm('Barang'),
                DropdownButtonFormField<String>(
                  initialValue: daftarBarang.any(
                          (b) => b['id_barang']?.toString() == idBarangDipilih)
                      ? idBarangDipilih
                      : null,
                  isExpanded: true,
                  style: const TextStyle(fontSize: 10, color: teks),
                  decoration: dekorasiInput('Pilih barang'),
                  items: daftarBarang.map((item) {
                    return DropdownMenuItem<String>(
                      value: item['id_barang']?.toString() ?? '',
                      child: Text(
                        '${item['nama']} (${item['kode']})',
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      idBarangDipilih = value;
                    });
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Barang wajib dipilih';
                    }
                    return null;
                  },
                ),
              ],
            ),

            const SizedBox(height: 12),

            // JUMLAH
            inputForm(
              judul: 'Jumlah',
              controller: jumlahController,
              hint: 'Masukkan jumlah barang',
              keyboardType: TextInputType.number,
            ),

            const SizedBox(height: 12),

            // PEMASOK
            inputForm(
              judul: 'Pemasok',
              controller: pemasokController,
              hint: 'Masukkan nama pemasok',
            ),

            const SizedBox(height: 23),

            // TOMBOL SIMPAN
            SizedBox(
              width: double.infinity,
              height: 36,
              child: ElevatedButton(
                onPressed: simpanBarangMasuk,
                style: ElevatedButton.styleFrom(
                  backgroundColor: cokelat,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    vertical: 7,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(7),
                  ),
                ),
                child: const Text(
                  'Simpan',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =============================================
  // BARIS TABEL RIWAYAT
  // =============================================

  Widget barisRiwayat(Map<String, dynamic> item) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 5,
        vertical: 13,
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
          Expanded(
            flex: 2,
            child: Text(
              (item['tanggal'] ?? '').toString(),
              style: const TextStyle(
                fontSize: 8,
                color: teks,
              ),
            ),
          ),

          Expanded(
            flex: 5,
            child: Text(
              (item['barang'] ?? '').toString(),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
              style: const TextStyle(
                fontSize: 8,
                color: teks,
              ),
            ),
          ),

          Expanded(
            flex: 2,
            child: Text(
              (item['jumlah'] ?? '').toString(),
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 8,
                color: teks,
              ),
            ),
          ),

          Expanded(
            flex: 3,
            child: Text(
              (item['pemasok'] ?? '').toString(),
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
              style: const TextStyle(
                fontSize: 8,
                color: teks,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =============================================
  // KARTU RIWAYAT BARANG MASUK
  // =============================================

  Widget tabelRiwayat() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        10,
        11,
        10,
        5,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(
          color: garis,
          width: 1,
        ),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(
              left: 5,
              bottom: 9,
            ),
            child: Text(
              'Riwayat barang masuk',
              style: TextStyle(
                color: teks,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          // HEADER TABEL
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 5,
              vertical: 7,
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
                    'Tanggal',
                    style: TextStyle(
                      fontSize: 8,
                      color: sekunder,
                    ),
                  ),
                ),

                Expanded(
                  flex: 5,
                  child: Text(
                    'Barang',
                    style: TextStyle(
                      fontSize: 8,
                      color: sekunder,
                    ),
                  ),
                ),

                Expanded(
                  flex: 2,
                  child: Text(
                    'Jumlah',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 8,
                      color: sekunder,
                    ),
                  ),
                ),

                Expanded(
                  flex: 3,
                  child: Text(
                    'Pemasok',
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

          // ISI TABEL
          if (riwayat.isEmpty)
            const Padding(
              padding: EdgeInsets.all(20),
              child: Center(
                child: Text(
                  'Belum ada riwayat barang masuk.',
                  style: TextStyle(
                    fontSize: 9,
                    color: sekunder,
                  ),
                ),
              ),
            )
          else
            ...riwayat.map(barisRiwayat),
        ],
      ),
    );
  }

  // =============================================
  // KONTEN UTAMA
  // =============================================

  Widget kontenBarangMasuk({
    required bool compact,
  }) {
    return Padding(
      padding: EdgeInsets.all(
        compact ? 15 : 25,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 700,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'BARANG MASUK',
                style: TextStyle(
                  color: teks,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 25),

              formBarangMasuk(),

              const SizedBox(height: 32),

              tabelRiwayat(),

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

  // =============================================
  // BUILD HALAMAN
  // =============================================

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
                currentRoute: AppRoutes.barangMasuk,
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
                currentRoute: AppRoutes.barangMasuk,
                onNavigate: navigasi,
                onLogout: keluar,
              ),

            // KONTEN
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
                      child: kontenBarangMasuk(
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
