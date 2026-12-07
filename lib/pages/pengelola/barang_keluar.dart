
import 'package:flutter/material.dart';
import '../../config/app_routes.dart';
import '../../services/barang_service.dart';
import '../admin/admin_inventory_store.dart';
import 'pengelola_sidebar.dart';

class BarangKeluar extends StatefulWidget {
  const BarangKeluar({super.key});

  @override
  State<BarangKeluar> createState() => _BarangKeluarState();
}

class _BarangKeluarState extends State<BarangKeluar> {
  // WARNA
  static const Color cokelat = Color(0xFF592301);
  static const Color peach = Color(0xFFFFD6B4);
  static const Color garis = Color(0xFFD5B9A4);
  static const Color teks = Color(0xFF35251B);
  static const Color sekunder = Color(0xFF87624B);

  // CONTROLLER
  final formKey = GlobalKey<FormState>();
  final jumlahController = TextEditingController();
  final tujuanController = TextEditingController();

  // DAFTAR BARANG
  List<Map<String, dynamic>> get daftarBarang => AdminInventoryStore.barang;

  String? idBarangDipilih;
  DateTime tanggal = DateTime.now();
  bool sedangMenyimpan = false;

  // RIWAYAT BARANG KELUAR
  List<Map<String, dynamic>> get riwayat => BarangService.daftarBarangKeluar;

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

  @override
  void dispose() {
    jumlahController.dispose();
    tujuanController.dispose();
    super.dispose();
  }

  // FORMAT TANGGAL
  String formatTanggal(DateTime value) {
    const bulan = [
      'Jan', 'Feb', 'Mar', 'Apr',
      'Mei', 'Jun', 'Jul', 'Agu',
      'Sep', 'Okt', 'Nov', 'Des',
    ];

    return '${value.day} ${bulan[value.month - 1]} ${value.year}';
  }

  // NAVIGASI SIDEBAR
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

  // PILIH TANGGAL
  Future<void> pilihTanggal() async {
    final dipilih = await showDatePicker(
      context: context,
      initialDate: tanggal,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: cokelat,
              onPrimary: Colors.white,
              onSurface: teks,
            ),
          ),
          child: child!,
        );
      },
    );

    if (dipilih != null) {
      setState(() {
        tanggal = dipilih;
      });
    }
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

  // SIMPAN BARANG KELUAR
  Future<void> simpanBarangKeluar() async {
    if (sedangMenyimpan) return;
    if (!formKey.currentState!.validate()) {
      return;
    }

    final barang = _barangTerpilih;
    if (barang == null) {
      tampilkanPesan('Silakan pilih barang terlebih dahulu.');
      return;
    }

    final jumlah = int.tryParse(
      jumlahController.text.trim(),
    );

    if (jumlah == null || jumlah <= 0) {
      tampilkanPesan(
        'Jumlah harus berupa angka lebih dari 0.',
      );
      return;
    }

    setState(() {
      sedangMenyimpan = true;
    });

    try {
      await BarangService.simpanBarangKeluar(
        barang: barang,
        tanggal: tanggal,
        jumlah: jumlah,
        alasan: tujuanController.text.trim(),
      );
      if (!mounted) return;
      setState(() {
        jumlahController.clear();
        tujuanController.clear();
        idBarangDipilih = null;
      });
      tampilkanPesan('Data barang keluar berhasil disimpan.');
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

  // DEKORASI INPUT
  InputDecoration dekorasi(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        fontSize: 10,
        color: Colors.black45,
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 10,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(
          color: garis,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(
          color: garis,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(
          color: cokelat,
          width: 1.3,
        ),
      ),
    );
  }

  // LABEL FORM
  Widget labelForm(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        label,
        style: const TextStyle(
          color: teks,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // FORM BARANG KELUAR
  Widget formBarangKeluar() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: garis),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // TANGGAL
            labelForm('Tanggal'),

            SizedBox(
              height: 36,
              child: InkWell(
                onTap: pilihTanggal,
                child: InputDecorator(
                  decoration:
                      dekorasi('Pilih tanggal').copyWith(
                    suffixIcon: const Icon(
                      Icons.calendar_today_outlined,
                      size: 16,
                      color: sekunder,
                    ),
                  ),
                  child: Text(
                    formatTanggal(tanggal),
                    style: const TextStyle(
                      color: teks,
                      fontSize: 10,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // BARANG
            labelForm('Barang'),

            SizedBox(
              height: 36,
              child: DropdownButtonFormField<String>(
                initialValue: daftarBarang.any(
                        (b) => b['id_barang']?.toString() == idBarangDipilih)
                    ? idBarangDipilih
                    : null,
                isExpanded: true,
                decoration: dekorasi('Pilih barang'),
                style: const TextStyle(
                  color: teks,
                  fontSize: 10,
                ),
                items: daftarBarang.map((item) {
                  return DropdownMenuItem<String>(
                    value: item['id_barang']?.toString() ?? '',
                    child: Text(
                      '${item['nama']} (stok: ${item['stok']} ${item['satuan']})',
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
                    return 'Barang wajib dipilih.';
                  }
                  return null;
                },
              ),
            ),

            const SizedBox(height: 12),

            // JUMLAH
            labelForm('Jumlah'),

            SizedBox(
              height: 36,
              child: TextFormField(
                controller: jumlahController,
                keyboardType: TextInputType.number,
                style: const TextStyle(
                  fontSize: 10,
                  color: teks,
                ),
                decoration: dekorasi(
                  'Masukkan jumlah barang keluar',
                ),
                validator: (value) {
                  if (value == null ||
                      value.trim().isEmpty) {
                    return 'Jumlah wajib diisi.';
                  }

                  final angka = int.tryParse(value.trim());

                  if (angka == null || angka <= 0) {
                    return 'Jumlah harus lebih dari 0.';
                  }

                  return null;
                },
              ),
            ),

            const SizedBox(height: 12),

            // TUJUAN
            labelForm('Tujuan / Keterangan'),

            SizedBox(
              height: 36,
              child: TextFormField(
                controller: tujuanController,
                textCapitalization:
                    TextCapitalization.sentences,
                style: const TextStyle(
                  fontSize: 10,
                  color: teks,
                ),
                decoration: dekorasi(
                  'Contoh: Operasional kedai',
                ),
                validator: (value) {
                  if (value == null ||
                      value.trim().isEmpty) {
                    return 'Tujuan wajib diisi.';
                  }

                  return null;
                },
              ),
            ),

            const SizedBox(height: 20),

            // TOMBOL SIMPAN
            SizedBox(
              width: double.infinity,
              height: 35,
              child: ElevatedButton(
                onPressed: simpanBarangKeluar,
                style: ElevatedButton.styleFrom(
                  backgroundColor: cokelat,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(7),
                  ),
                ),
                child: const Text(
                  'Simpan',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // TABEL RIWAYAT
  Widget tabelRiwayat() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: garis),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(5, 3, 5, 9),
            child: Text(
              'Riwayat barang keluar',
              style: TextStyle(
                color: cokelat,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowHeight: 37,
              dataRowMinHeight: 42,
              dataRowMaxHeight: 48,
              horizontalMargin: 8,
              columnSpacing: 20,
              headingTextStyle: const TextStyle(
                fontSize: 9,
                color: sekunder,
                fontWeight: FontWeight.bold,
              ),
              dataTextStyle: const TextStyle(
                fontSize: 9,
                color: teks,
              ),
              columns: const [
                DataColumn(label: Text('Tanggal')),
                DataColumn(label: Text('Barang')),
                DataColumn(label: Text('Jumlah')),
                DataColumn(label: Text('Tujuan')),
              ],
              rows: riwayat.map((item) {
                return DataRow(
                  cells: [
                    DataCell(
                      Text((item['tanggal'] ?? '').toString()),
                    ),
                    DataCell(
                      SizedBox(
                        width: 145,
                        child: Text((item['barang'] ?? '').toString()),
                      ),
                    ),
                    DataCell(
                      Text((item['jumlah'] ?? '').toString()),
                    ),
                    DataCell(
                      Text((item['alasan'] ?? '').toString()),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  // KONTEN HALAMAN
  Widget kontenBarangKeluar(bool compact) {
    return Padding(
      padding: EdgeInsets.all(compact ? 15 : 25),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 850,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'BARANG KELUAR',
                style: TextStyle(
                  color: teks,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 18),

              formBarangKeluar(),

              const SizedBox(height: 20),

              tabelRiwayat(),

              const SizedBox(height: 22),

              const Center(
                child: Text(
                  'THE DEWIS • Persediaan Barang',
                  style: TextStyle(
                    color: sekunder,
                    fontSize: 10,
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

      // SIDEBAR MOBILE
      drawer: desktop
          ? null
          : Drawer(
              width: 260,
              child: PengelolaSidebar(
                mobile: true,
                currentRoute: AppRoutes.barangKeluar,
                onNavigate: navigasi,
                onLogout: keluar,
              ),
            ),

      body: SafeArea(
        child: Row(
          children: [
            // SIDEBAR DESKTOP LANGSUNG TERLIHAT
            if (desktop)
              PengelolaSidebar(
                currentRoute: AppRoutes.barangKeluar,
                onNavigate: navigasi,
                onLogout: keluar,
              ),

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

                  // KONTEN
                  Expanded(
                    child: SingleChildScrollView(
                      child: kontenBarangKeluar(!desktop),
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
