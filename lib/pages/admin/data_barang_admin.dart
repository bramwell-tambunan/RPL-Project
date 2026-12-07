import 'dart:async';

import 'package:flutter/material.dart';

import '../../config/app_routes.dart';
import '../../services/auth_service.dart';
import '../../services/barang_service.dart';
import '../../services/kategori_service.dart';
import 'admin_inventory_store.dart';
import 'tambah_barang_admin.dart';

// =============================================
// WARNA THE DEWIS
// =============================================

const Color adminCoklat = Color(0xFF592301);
const Color adminPeach = Color(0xFFFFD6B4);
const Color adminGaris = Color(0xFFE5C3A8);
const Color adminTeks = Color(0xFF35251B);
const Color adminSekunder = Color(0xFF87624B);

class DataBarangAdmin extends StatefulWidget {
  const DataBarangAdmin({super.key});

  @override
  State<DataBarangAdmin> createState() =>
      _DataBarangAdminState();
}

class _DataBarangAdminState extends State<DataBarangAdmin> {
  // =============================================
  // CONTROLLER DAN FILTER
  // =============================================

  final TextEditingController searchController =
      TextEditingController();

  String kategoriFilter = 'Semua kategori';

  Timer? _timerAkses;
  int _detikPolling = 0;
  bool _sedangCekIzin = false;

  static const List<String> _kategoriDefault = [
    'Biji Kopi',
    'Susu dan Krimer',
    'Gula dan Sirup',
    'Perlengkapan Sajian',
    'Alat Dapur',
    'Kebersihan',
  ];

  List<String> get daftarKategori {
    final dariSheets = KategoriService.namaKategoriList;
    if (dariSheets.isNotEmpty) return dariSheets;
    return _kategoriDefault;
  }

  // Menggunakan data bersama dengan halaman Barang Keluar.
  List<Map<String, dynamic>> get barang =>
    AdminInventoryStore.barang;

  bool get _punyaAkses => AuthService.punyaAksesBarang;

  @override
  void initState() {
    super.initState();
    _muatData();
    _cekIzinAkses();

    // Pantau sisa waktu izin setiap detik & sinkronkan status ke server tiap 15 detik
    _timerAkses = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      _detikPolling++;
      if (_detikPolling >= 15) {
        _detikPolling = 0;
        _cekIzinAkses(diam: true);
      } else {
        setState(() {});
      }
    });
  }

  Future<void> _muatData({bool force = false}) async {
    try {
      await BarangService.fetchAll(force: force);
      if (mounted) setState(() {});
    } catch (e) {
      tampilkanPesan(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _cekIzinAkses({bool diam = false}) async {
    if (_sedangCekIzin) return;
    _sedangCekIzin = true;
    try {
      await AuthService.fetchPermintaan();
      if (mounted) setState(() {});
    } catch (e) {
      if (!diam) {
        tampilkanPesan(e.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      _sedangCekIzin = false;
    }
  }

  String _formatSisaWaktu(Duration? sisa) {
    if (sisa == null) return '';
    if (sisa.inHours >= 1) {
      final jam = sisa.inHours;
      final menit = sisa.inMinutes.remainder(60).toString().padLeft(2, '0');
      final detik = sisa.inSeconds.remainder(60).toString().padLeft(2, '0');
      return '$jam:$menit:$detik';
    }
    final menit = sisa.inMinutes.toString().padLeft(2, '0');
    final detik = sisa.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$menit:$detik';
  }

  @override
  void dispose() {
    _timerAkses?.cancel();
    searchController.dispose();
    super.dispose();
  }

  // =============================================
  // FORMAT RUPIAH
  // =============================================

  String rupiah(dynamic harga) {
    final nilai = (harga as num?)?.toInt() ?? 0;
    final angka = nilai.toString();
    final hasil = StringBuffer();

    for (int i = 0; i < angka.length; i++) {
      hasil.write(angka[i]);

      final sisa = angka.length - i - 1;
      if (sisa > 0 && sisa % 3 == 0) {
        hasil.write('.');
      }
    }

    return 'Rp ${hasil.toString()}';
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
          backgroundColor: adminCoklat,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  // =============================================
  // NAVIGASI BARANG KELUAR
  // =============================================

  void bukaBarangKeluar() {
    Navigator.pushReplacementNamed(
      context,
      AppRoutes.barangKeluarAdmin,
    );
  }

  // =============================================
  // TAMBAH BARANG
  // =============================================

  Future<void> bukaTambahBarang() async {
    if (!_punyaAkses) {
      tampilkanPesan(
        'Fitur terkunci. Minta izin Pemilik terlebih dahulu.',
      );
      return;
    }

    final hasil = await Navigator.push<Map<String, String>>(
  context,
  MaterialPageRoute<Map<String, String>>(
    builder: (context) => TambahBarangAdmin(
      daftarKategori: daftarKategori,
    ),
  ),
);

    if (!mounted || hasil == null) return;

    if (!_punyaAkses) {
      tampilkanPesan(
        'Waktu izin akses telah habis atau dicabut oleh Pemilik.',
      );
      setState(() {});
      return;
    }

    final kode = hasil['kode']?.trim() ?? '';
    final nama = hasil['nama']?.trim() ?? '';

    final duplikat = barang.any(
      (item) =>
          item['kode'].toString().toLowerCase() ==
          kode.toLowerCase(),
    );

    if (kode.isEmpty || nama.isEmpty || duplikat) {
      tampilkanPesan(
        'Kode barang kosong, nama barang kosong, atau kode sudah digunakan.',
      );
      return;
    }

    try {
      await BarangService.tambahBarang(
        kode: kode,
        nama: nama,
        namaKategori: hasil['kategori'] ?? '',
        stok: int.tryParse(hasil['stok'] ?? '') ?? 0,
        satuan: hasil['satuan'] ?? 'pcs',
        min: int.tryParse(hasil['min'] ?? '') ?? 0,
        harga: int.tryParse(hasil['harga'] ?? '') ?? 0,
      );
      if (!mounted) return;
      setState(() {});
      tampilkanPesan('Barang berhasil ditambahkan.');
    } catch (e) {
      tampilkanPesan(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  // =============================================
  // DIALOG MINTA AKSES
  // =============================================

  void tampilkanDialogMintaAkses() {
    final alasanController = TextEditingController();
    String durasiDipilih = '30 Menit';

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(11),
                side: const BorderSide(
                  color: Color(0xFFBFA18C),
                ),
              ),
              child: SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 340,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Minta Akses ke Pemilik',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),

                        const SizedBox(height: 5),

                        const Text(
                          'Pemilik akan menerima permintaan dan memutuskan persetujuan untuk tambah, ubah, dan hapus barang.',
                          style: TextStyle(
                            fontSize: 10,
                            color: adminSekunder,
                          ),
                        ),

                        const SizedBox(height: 18),

                        const Text(
                          'Hak Akses Diminta',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        const SizedBox(height: 9),

                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 13,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: adminCoklat,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'Tambah, Ubah & Hapus Barang',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                            ),
                          ),
                        ),

                        const SizedBox(height: 18),

                        const Text(
                          'Alasan',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        const SizedBox(height: 8),

                        TextField(
                          controller: alasanController,
                          maxLines: 3,
                          minLines: 2,
                          style: const TextStyle(fontSize: 11),
                          decoration: InputDecoration(
                            hintText: 'Berikan Alasan',
                            hintStyle: const TextStyle(
                              fontSize: 10,
                              color: Colors.black38,
                            ),
                            contentPadding:
                                const EdgeInsets.all(12),
                            enabledBorder: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                color: Color(0xFFBFA18C),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                color: adminCoklat,
                                width: 1.3,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        const Text(
                          'Durasi akses',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        const SizedBox(height: 9),

                        Wrap(
                          spacing: 7,
                          runSpacing: 7,
                          children: [
                            '30 Menit',
                            '1 Jam',
                            '1 Hari',
                          ].map((durasi) {
                            final aktif =
                                durasiDipilih == durasi;

                            return InkWell(
                              borderRadius:
                                  BorderRadius.circular(20),
                              onTap: () {
                                setDialogState(() {
                                  durasiDipilih = durasi;
                                });
                              },
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: aktif
                                      ? adminCoklat
                                      : Colors.white,
                                  border: Border.all(
                                    color: aktif
                                        ? adminCoklat
                                        : const Color(0xFF9D9D9D),
                                  ),
                                  borderRadius:
                                      BorderRadius.circular(20),
                                ),
                                child: Text(
                                  durasi,
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: aktif
                                        ? Colors.white
                                        : Colors.black,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),

                        const SizedBox(height: 22),

                        Wrap(
                          alignment: WrapAlignment.end,
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            OutlinedButton(
                              onPressed: () {
                                Navigator.pop(dialogContext);
                              },
                              child: const Text(
                                'Batal',
                                style: TextStyle(fontSize: 10),
                              ),
                            ),

                            ElevatedButton(
                              onPressed: () async {
                                final alasan =
                                    alasanController.text.trim();

                                if (alasan.isEmpty) {
                                  tampilkanPesan(
                                    'Alasan permintaan wajib diisi.',
                                  );
                                  return;
                                }

                                Navigator.pop(dialogContext);

                                try {
                                  await AuthService.kirimPermintaan(
                                    tindakan: 'Tambah, ubah & hapus barang',
                                    durasi: durasiDipilih,
                                    alasan: alasan,
                                  );
                                  if (!mounted) return;
                                  setState(() {});
                                  tampilkanPesan(
                                    'Permintaan akses dikirim. Durasi: $durasiDipilih.',
                                  );
                                } catch (e) {
                                  tampilkanPesan(
                                    e.toString().replaceFirst('Exception: ', ''),
                                  );
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: adminCoklat,
                                foregroundColor: Colors.white,
                              ),
                              child: const Text(
                                'Kirim Permintaan',
                                style: TextStyle(fontSize: 10),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      Future.delayed(const Duration(milliseconds: 300), () {
        alasanController.dispose();
      });
    });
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
  // EDIT BARANG
  // =============================================

  void ubahBarang(Map<String, dynamic> item) {
    if (!_punyaAkses) {
      tampilkanPesan(
        'Fitur terkunci. Minta izin Pemilik terlebih dahulu.',
      );
      return;
    }

    final kodeController = TextEditingController(
      text: item['kode'].toString(),
    );

    final namaController = TextEditingController(
      text: item['nama'].toString(),
    );

    final stokController = TextEditingController(
      text: item['stok'].toString(),
    );

    final minimumController = TextEditingController(
      text: item['min'].toString(),
    );

    final hargaController = TextEditingController(
      text: item['harga'].toString(),
    );

    String kategori = item['kategori'].toString();

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              title: const Text(
                'UBAH DATA BARANG',
                style: TextStyle(
                  color: adminCoklat,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SingleChildScrollView(
                child: SizedBox(
                  width: 400,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: kodeController,
                        decoration: const InputDecoration(
                          labelText: 'Kode Barang',
                        ),
                      ),

                      const SizedBox(height: 10),

                      TextField(
                        controller: namaController,
                        decoration: const InputDecoration(
                          labelText: 'Nama Barang',
                        ),
                      ),

                      const SizedBox(height: 10),

                      DropdownButtonFormField<String>(
                        initialValue: kategori,
                        decoration: const InputDecoration(
                          labelText: 'Kategori',
                        ),
                        items: daftarKategori.map((item) {
                          return DropdownMenuItem<String>(
                            value: item,
                            child: Text(item),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(() {
                              kategori = value;
                            });
                          }
                        },
                      ),

                      const SizedBox(height: 10),

                      TextField(
                        controller: stokController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Stok',
                        ),
                      ),

                      const SizedBox(height: 10),

                      TextField(
                        controller: minimumController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Stok Minimum',
                        ),
                      ),

                      const SizedBox(height: 10),

                      TextField(
                        controller: hargaController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Harga (Rp)',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Batal'),
                ),

                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: adminCoklat,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () async {
                    if (!_punyaAkses) {
                      Navigator.pop(dialogContext);
                      tampilkanPesan(
                        'Waktu izin akses telah habis atau dicabut oleh Pemilik.',
                      );
                      setState(() {});
                      return;
                    }

                    final kode = kodeController.text.trim();
                    final nama = namaController.text.trim();

                    final stok =
                        int.tryParse(stokController.text);

                    final minimum =
                        int.tryParse(minimumController.text);

                    final harga =
                        int.tryParse(hargaController.text);

                    if (kode.isEmpty ||
                        nama.isEmpty ||
                        stok == null ||
                        minimum == null ||
                        harga == null ||
                        stok < 0 ||
                        minimum < 0 ||
                        harga < 0) {
                      tampilkanPesan(
                        'Periksa kembali data barang.',
                      );
                      return;
                    }

                    final duplikat = barang.any(
                      (lain) =>
                          !identical(lain, item) &&
                          lain['kode']
                              .toString()
                              .toLowerCase() ==
                          kode.toLowerCase(),
                    );

                    if (duplikat) {
                      tampilkanPesan(
                        'Kode barang sudah digunakan.',
                      );
                      return;
                    }

                    Navigator.pop(dialogContext);

                    try {
                      await BarangService.ubahBarang(
                        item: item,
                        kode: kode,
                        nama: nama,
                        namaKategori: kategori,
                        stok: stok,
                        satuan: item['satuan']?.toString() ?? 'pcs',
                        min: minimum,
                        harga: harga,
                      );
                      if (!mounted) return;
                      setState(() {});
                      tampilkanPesan(
                        'Data barang berhasil diperbarui.',
                      );
                    } catch (e) {
                      tampilkanPesan(
                        e.toString().replaceFirst('Exception: ', ''),
                      );
                    }
                  },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    ).whenComplete(() {
      Future.delayed(const Duration(milliseconds: 300), () {
        kodeController.dispose();
        namaController.dispose();
        stokController.dispose();
        minimumController.dispose();
        hargaController.dispose();
      });
    });
  }

  // =============================================
  // HAPUS BARANG
  // =============================================

  void hapusBarang(Map<String, dynamic> item) {
    if (!_punyaAkses) {
      tampilkanPesan(
        'Fitur terkunci. Minta izin Pemilik terlebih dahulu.',
      );
      return;
    }

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('KONFIRMASI HAPUS'),
          content: Text(
            'Apakah Anda yakin ingin menghapus ${item['nama']}?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Batal'),
            ),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                Navigator.pop(dialogContext);

                if (!_punyaAkses) {
                  tampilkanPesan(
                    'Waktu izin akses telah habis atau dicabut oleh Pemilik.',
                  );
                  setState(() {});
                  return;
                }

                try {
                  await BarangService.hapusBarang(item);
                  if (!mounted) return;
                  setState(() {});
                  tampilkanPesan(
                    'Barang berhasil dihapus.',
                  );
                } catch (e) {
                  tampilkanPesan(
                    e.toString().replaceFirst('Exception: ', ''),
                  );
                }
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );
  }

  // =============================================
  // FILTER DATA
  // =============================================

  List<Map<String, dynamic>> get hasilPencarian {
    final query = searchController.text.toLowerCase();

    return barang.where((item) {
      final cocokPencarian =
          item['kode']
              .toString()
              .toLowerCase()
              .contains(query) ||
          item['nama']
              .toString()
              .toLowerCase()
              .contains(query);

      final cocokKategori =
          kategoriFilter == 'Semua kategori' ||
          item['kategori'] == kategoriFilter;

      return cocokPencarian && cocokKategori;
    }).toList();
  }

  // =============================================
  // STATUS STOK
  // =============================================

  Widget statusStok(int stok, int minimum) {
    final menipis = stok <= minimum;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: menipis
            ? const Color(0xFFFFE0D8)
            : const Color(0xFFDDF2DD),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        menipis ? 'Menipis' : 'Aman',
        style: TextStyle(
          color: menipis
              ? const Color(0xFFB94B35)
              : const Color(0xFF39834A),
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // =============================================
  // TOMBOL AKSI
  // =============================================

  Widget tombolAksi({
    required String judul,
    required VoidCallback aksi,
    bool hapus = false,
  }) {
    final aktif = _punyaAkses;

    return Tooltip(
      message: aktif
          ? judul
          : 'Terkunci — minta izin Pemilik terlebih dahulu',
      child: InkWell(
        onTap: aktif ? aksi : null,
        borderRadius: BorderRadius.circular(5),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 5,
          ),
          decoration: BoxDecoration(
            color: aktif ? Colors.transparent : Colors.black12,
            border: Border.all(
              color: aktif ? adminGaris : Colors.black26,
            ),
            borderRadius: BorderRadius.circular(5),
          ),
          child: Text(
            judul,
            style: TextStyle(
              fontSize: 10,
              color: !aktif
                  ? Colors.black38
                  : (hapus ? Colors.red.shade700 : adminSekunder),
            ),
          ),
        ),
      ),
    );
  }

  // =============================================
  // HEADER TABEL
  // =============================================

  Widget headerTabel(String judul, int flex) {
    return Expanded(
      flex: flex,
      child: Text(
        judul,
        style: const TextStyle(
          color: adminSekunder,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // =============================================
  // BARIS TABEL
  // =============================================

  Widget barisTabel(Map<String, dynamic> item) {
    final stok = (item['stok'] as num).toInt();
    final minimum = (item['min'] as num).toInt();

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 13,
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
            flex: 1,
            child: Text(
              item['kode'].toString(),
              style: const TextStyle(fontSize: 10),
            ),
          ),

          Expanded(
            flex: 2,
            child: Text(
              item['nama'].toString(),
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: adminTeks,
              ),
            ),
          ),

          Expanded(
            flex: 2,
            child: Text(
              item['kategori'].toString(),
              style: const TextStyle(
                fontSize: 10,
                color: adminSekunder,
              ),
            ),
          ),

          Expanded(
            flex: 1,
            child: Text(
              '${item['stok']} ${item['satuan']}',
              style: const TextStyle(fontSize: 10),
            ),
          ),

          Expanded(
            flex: 1,
            child: Text(
              item['min'].toString(),
              style: const TextStyle(fontSize: 10),
            ),
          ),

          Expanded(
            flex: 2,
            child: Text(
              rupiah(item['harga']),
              style: const TextStyle(fontSize: 10),
            ),
          ),

          Expanded(
            flex: 1,
            child: statusStok(stok, minimum),
          ),

          Expanded(
            flex: 2,
            child: Wrap(
              spacing: 5,
              runSpacing: 5,
              children: [
                tombolAksi(
                  judul: 'Ubah',
                  aksi: () => ubahBarang(item),
                ),
                tombolAksi(
                  judul: 'Hapus',
                  hapus: true,
                  aksi: () => hapusBarang(item),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =============================================
  // ITEM SIDEBAR
  // =============================================

  Widget menuItem({
    required IconData icon,
    required String title,
    required bool aktif,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 4,
      ),
      child: Material(
        color: aktif
            ? Colors.white.withValues(alpha: 0.5)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(9),
        child: InkWell(
          borderRadius: BorderRadius.circular(9),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 13,
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: Colors.white,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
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
      color: adminCoklat,
      width: mobile ? 270 : 220,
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
                    const Padding(
                      padding: EdgeInsets.fromLTRB(
                        24,
                        30,
                        24,
                        25,
                      ),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            'THE\nDEWIS',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 30,
                              height: 1.05,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Persediaan Barang',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const Divider(
                      color: Colors.white24,
                    ),

                    menuItem(
                      icon: Icons.inventory_2_outlined,
                      title: 'Data Barang',
                      aktif: true,
                      onTap: () {},
                    ),

                    menuItem(
                      icon: Icons.output_outlined,
                      title: 'Barang Keluar',
                      aktif: false,
                      onTap: bukaBarangKeluar,
                    ),

                    const Spacer(),

                    Padding(
                      padding: const EdgeInsets.all(18),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: Colors.white38,
                          ),
                          borderRadius:
                              BorderRadius.circular(10),
                        ),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Admin Dewis',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 4),

                            const Text(
                              'Administrator',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 11,
                              ),
                            ),

                            const SizedBox(height: 12),

                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: keluar,
                                icon: const Icon(
                                  Icons.logout,
                                  size: 16,
                                ),
                                label: const Text('Keluar'),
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
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // =============================================
  // BANNER STATUS AKSES
  // =============================================

  Widget bannerStatusAkses() {
    final punyaAkses = _punyaAkses;
    final menunggu = AuthService.adaPermintaanMenunggu;
    final sisaTeks = _formatSisaWaktu(AuthService.sisaWaktuAkses);

    final Color warnaLatar = punyaAkses
        ? const Color(0xFFDDF2DD)
        : (menunggu ? const Color(0xFFFFF3CD) : Colors.white);

    final Color warnaBorder = punyaAkses
        ? const Color(0xFF159B38)
        : (menunggu ? const Color(0xFFD39E00) : adminGaris);

    final IconData ikon = punyaAkses
        ? Icons.lock_open_rounded
        : (menunggu ? Icons.hourglass_top_rounded : Icons.lock_outline);

    final String pesan = punyaAkses
        ? 'Izin Pemilik aktif! Anda dapat menambah, mengubah, dan menghapus barang.${sisaTeks.isNotEmpty ? ' Sisa waktu: $sisaTeks' : ''}'
        : (menunggu
            ? 'Permintaan akses sedang menunggu persetujuan Pemilik. Tombol Tambah, Ubah, dan Hapus masih terkunci.'
            : 'Anda butuh izin Pemilik untuk menambah, mengubah, atau menghapus barang. Tekan Minta Akses untuk mengajukan.');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 11,
      ),
      decoration: BoxDecoration(
        color: warnaLatar,
        border: Border.all(color: warnaBorder, width: 0.9),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(
            ikon,
            size: 17,
            color: punyaAkses ? const Color(0xFF159B38) : adminCoklat,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              pesan,
              style: TextStyle(
                fontSize: 10,
                fontWeight: punyaAkses ? FontWeight.w600 : FontWeight.normal,
                color: adminTeks,
              ),
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            onTap: () => _cekIzinAkses(),
            borderRadius: BorderRadius.circular(6),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: adminGaris),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.refresh, size: 12, color: adminCoklat),
                  SizedBox(width: 4),
                  Text(
                    'Cek Izin',
                    style: TextStyle(
                      fontSize: 9,
                      color: adminCoklat,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =============================================
  // KONTEN DATA BARANG
  // =============================================

  Widget kontenDataBarang({
    required bool desktop,
  }) {
    final punyaAkses = _punyaAkses;

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 650;

        return SingleChildScrollView(
          padding: EdgeInsets.all(compact ? 14 : 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'DATA BARANG',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 16),

              // PENCARIAN DAN FILTER
              Wrap(
                spacing: 8,
                runSpacing: 10,
                crossAxisAlignment:
                    WrapCrossAlignment.center,
                children: [
                  SizedBox(
                    width: compact
                        ? constraints.maxWidth
                        : 260,
                    height: 38,
                    child: TextField(
                      controller: searchController,
                      onChanged: (value) {
                        setState(() {});
                      },
                      style: const TextStyle(fontSize: 11),
                      decoration: InputDecoration(
                        hintText: 'Cari kode atau nama barang',
                        hintStyle:
                            const TextStyle(fontSize: 10),
                        prefixIcon: const Icon(
                          Icons.search,
                          size: 17,
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: EdgeInsets.zero,
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(7),
                          borderSide: const BorderSide(
                            color: adminGaris,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(7),
                          borderSide: const BorderSide(
                            color: adminGaris,
                          ),
                        ),
                      ),
                    ),
                  ),

                  SizedBox(
                    width: 145,
                    height: 38,
                    child: DropdownButtonFormField<String>(
                      initialValue: kategoriFilter,
                      isExpanded: true,
                      style: const TextStyle(
                        fontSize: 10,
                        color: adminTeks,
                      ),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: const Color(0xFFFFE4D0),
                        contentPadding:
                            const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(7),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      items: [
                        'Semua kategori',
                        ...daftarKategori,
                      ].map((item) {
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
                          kategoriFilter =
                              value ?? 'Semua kategori';
                        });
                      },
                    ),
                  ),

                  Tooltip(
                    message: punyaAkses
                        ? 'Tambah barang baru'
                        : 'Terkunci — minta izin Pemilik terlebih dahulu',
                    child: ElevatedButton.icon(
                      onPressed: punyaAkses ? bukaTambahBarang : null,
                      icon: Icon(
                        punyaAkses ? Icons.add : Icons.lock,
                        size: 15,
                      ),
                      label: const Text(
                        'Tambah Barang',
                        style: TextStyle(fontSize: 10),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: adminCoklat,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: Colors.black26,
                        disabledForegroundColor: Colors.white70,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(7),
                        ),
                      ),
                    ),
                  ),

                  ElevatedButton.icon(
                    onPressed: tampilkanDialogMintaAkses,
                    icon: const Icon(
                      Icons.vpn_key_outlined,
                      size: 14,
                    ),
                    label: const Text(
                      'Minta Akses',
                      style: TextStyle(fontSize: 10),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          const Color(0xFF71330C),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(7),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // INFORMASI STATUS AKSES
              bannerStatusAkses(),

              const SizedBox(height: 14),

              // TABEL DATA BARANG
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFE8D7),
                  border: Border.all(color: adminGaris),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(9),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SizedBox(
                      width: 1000,
                      child: Column(
                        children: [
                          Container(
                            padding:
                                const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 14,
                            ),
                            decoration: const BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: adminGaris,
                                ),
                              ),
                            ),
                            child: Row(
                              children: [
                                headerTabel('Kode', 1),
                                headerTabel('Nama', 2),
                                headerTabel('Kategori', 2),
                                headerTabel('Stok', 1),
                                headerTabel('Min.', 1),
                                headerTabel('Harga', 2),
                                headerTabel('Status', 1),
                                headerTabel('Aksi', 2),
                              ],
                            ),
                          ),

                          if (hasilPencarian.isEmpty)
                            const Padding(
                              padding: EdgeInsets.all(35),
                              child: Text(
                                'Data barang tidak ditemukan.',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: adminSekunder,
                                ),
                              ),
                            )
                          else
                            ...hasilPencarian.map(barisTabel),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 15),

              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'Total ${hasilPencarian.length} barang',
                  style: const TextStyle(
                    color: adminSekunder,
                    fontSize: 10,
                  ),
                ),
              ),

              const SizedBox(height: 25),

              const Center(
                child: Text(
                  'THE DEWIS • Sistem Informasi Persediaan Barang',
                  style: TextStyle(
                    color: adminSekunder,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // =============================================
  // BUILD
  // =============================================

  @override
  Widget build(BuildContext context) {
    final desktop =
        MediaQuery.of(context).size.width >= 800;

    return Scaffold(
      backgroundColor: adminPeach,

      drawer: desktop
          ? null
          : Drawer(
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
                  if (!desktop)
                    Container(
                      height: 55,
                      color: adminCoklat,
                      padding:
                          const EdgeInsets.symmetric(
                        horizontal: 10,
                      ),
                      child: Row(
                        children: [
                          Builder(
                            builder: (context) {
                              return IconButton(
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
                            ),
                          ),
                        ],
                      ),
                    ),

                  Expanded(
                    child: kontenDataBarang(
                      desktop: desktop,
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