import 'package:flutter/material.dart';

import '../../config/app_routes.dart';
import '../../services/auth_service.dart';

class DaftarPenggunaPemilik extends StatefulWidget {
  const DaftarPenggunaPemilik({super.key});

  @override
  State<DaftarPenggunaPemilik> createState() =>
      _DaftarPenggunaPemilikState();
}

class _DaftarPenggunaPemilikState
    extends State<DaftarPenggunaPemilik> {
  // =============================================
  // WARNA
  // =============================================

  static const Color cokelat = Color(0xFF592301);
  static const Color peach = Color(0xFFFFD6B4);
  static const Color garis = Color(0xFFD5B9A4);
  static const Color teks = Color(0xFF35251B);
  static const Color sekunder = Color(0xFF87624B);

  // =============================================
  // DATA PENGGUNA
  // =============================================

  final List<Map<String, String>> daftarPengguna = [];

  @override
  void initState() {
    super.initState();
    _sinkronkanPengguna();
    _muatData();
  }

  void _sinkronkanPengguna() {
    daftarPengguna
      ..clear()
      ..addAll(AuthService.daftarUsers.map((u) => u.toUiMap()));
  }

  Future<void> _muatData() async {
    try {
      await AuthService.fetchUsers();
      if (!mounted) return;
      setState(_sinkronkanPengguna);
    } catch (e) {
      tampilkanPesan(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  bool _isAkunUtama(Map<String, String> item) {
    final username = (item['username'] ?? '').trim().toLowerCase();
    final peran = (item['peran'] ?? '').trim().toLowerCase();
    return username == 'pemilik' || peran == 'pemilik';
  }

  // =============================================
  // PENCARIAN DAN FILTER
  // =============================================

  final TextEditingController searchController =
      TextEditingController();

  String pencarian = '';
  String filterPeran = 'Semua peran';

  final List<String> daftarPeran = [
    'Admin',
    'Pemilik',
    'Pengelola Persediaan',
  ];

  // =============================================
  // STATISTIK PENGGUNA
  // =============================================

  int get jumlahAdmin {
    return daftarPengguna.where(
      (item) => item['peran'] == 'Admin',
    ).length;
  }

  int get jumlahPemilik {
    return daftarPengguna.where(
      (item) => item['peran'] == 'Pemilik',
    ).length;
  }

  int get jumlahPengelola {
    return daftarPengguna.where(
      (item) => item['peran'] == 'Pengelola Persediaan',
    ).length;
  }

  // =============================================
  // FILTER PENGGUNA
  // =============================================

  List<Map<String, String>> get penggunaTampil {
    final kata = pencarian.trim().toLowerCase();

    return daftarPengguna.where((item) {
      final nama = (item['nama'] ?? '').toLowerCase();
      final username = (item['username'] ?? '').toLowerCase();
      final peran = (item['peran'] ?? '').toLowerCase();

      final cocokPencarian =
          nama.contains(kata) ||
          username.contains(kata) ||
          peran.contains(kata);

      final cocokPeran =
          filterPeran == 'Semua peran' ||
          item['peran'] == filterPeran;

      return cocokPencarian && cocokPeran;
    }).toList();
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
  // NAVIGASI SIDEBAR
  // =============================================

  void pilihMenu(String judul) {
    final Map<String, String> ruteMenu = {
      'dashboard': AppRoutes.dashboardPemilik,
      'perlu dibeli': AppRoutes.perluDibeliPemilik,
      'stok barang': AppRoutes.stokBarangPemilik,
      'permintaan': AppRoutes.permintaanPemilik,
      'daftar pengguna': AppRoutes.daftarPenggunaPemilik,
      'laporan': AppRoutes.laporanPemilik,
    };

    final tujuan = ruteMenu[judul.trim().toLowerCase()];

    if (tujuan == null) {
      tampilkanPesan('Halaman tidak ditemukan.');
      return;
    }

    if (tujuan == AppRoutes.daftarPenggunaPemilik) {
      return;
    }

    final navigator = Navigator.of(context);
    final mobile = MediaQuery.of(context).size.width < 550;

    if (mobile) {
      navigator.pop();
    }

    navigator.pushReplacementNamed(tujuan);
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
      isDense: true,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 12,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(7),
        borderSide: const BorderSide(
          color: garis,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(7),
        borderSide: const BorderSide(
          color: garis,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(7),
        borderSide: const BorderSide(
          color: cokelat,
          width: 1.3,
        ),
      ),
    );
  }

  // =============================================
  // FORM TAMBAH / UBAH AKUN
  // =============================================

  Future<void> tampilkanFormAkun({
    int? index,
  }) async {
    final bool edit = index != null;

    if (edit && _isAkunUtama(daftarPengguna[index])) {
      tampilkanPesan(
        'Akun Pemilik utama tidak dapat diubah.',
      );
      return;
    }

    final namaController = TextEditingController(
      text: edit ? daftarPengguna[index]['nama'] ?? '' : '',
    );

    final usernameController = TextEditingController(
      text: edit ? daftarPengguna[index]['username'] ?? '' : '',
    );

    final passwordController = TextEditingController();

    final formKey = GlobalKey<FormState>();

    final peranAwal = edit
        ? (daftarPengguna[index]['peran'] ?? 'Admin')
        : 'Admin';
    String peran = daftarPeran.contains(peranAwal) ? peranAwal : 'Admin';

    bool sembunyikanPassword = true;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              title: Text(
                edit ? 'Ubah Akun' : 'Tambah Akun',
                style: const TextStyle(
                  color: cokelat,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SizedBox(
                width: 350,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // NAMA
                        const Text(
                          'Nama',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: namaController,
                          textCapitalization: TextCapitalization.words,
                          decoration: dekorasiInput('Masukkan nama pengguna'),
                          style: const TextStyle(fontSize: 11),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Nama wajib diisi.';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 14),

                        // USERNAME
                        const Text(
                          'Nama Pengguna',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: usernameController,
                          decoration: dekorasiInput('Masukkan username'),
                          style: const TextStyle(fontSize: 11),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Username wajib diisi.';
                            }

                            final username = value.trim().toLowerCase();

                            if (username.contains(' ')) {
                              return 'Username tidak boleh memakai spasi.';
                            }

                            final sudahAda =
                                daftarPengguna.asMap().entries.any((entry) {
                              return entry.key != index &&
                                  entry.value['username']?.toLowerCase() ==
                                      username;
                            });

                            if (sudahAda) {
                              return 'Username sudah digunakan.';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 14),

                        // PASSWORD
                        const Text(
                          'Password',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: passwordController,
                          obscureText: sembunyikanPassword,
                          decoration: dekorasiInput(
                            edit
                                ? 'Kosongkan jika tidak diubah'
                                : 'Masukkan password',
                          ).copyWith(
                            suffixIcon: IconButton(
                              onPressed: () {
                                setDialogState(() {
                                  sembunyikanPassword = !sembunyikanPassword;
                                });
                              },
                              icon: Icon(
                                sembunyikanPassword
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                size: 18,
                                color: sekunder,
                              ),
                            ),
                          ),
                          style: const TextStyle(fontSize: 11),
                          validator: (value) {
                            if (!edit &&
                                (value == null || value.trim().isEmpty)) {
                              return 'Password wajib diisi.';
                            }

                            if (value != null &&
                                value.isNotEmpty &&
                                value.length < 6) {
                              return 'Password minimal 6 karakter.';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 14),

                        // PERAN
                        const Text(
                          'Peran',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          value: peran,
                          isExpanded: true,
                          decoration: dekorasiInput('Pilih peran'),
                          style: const TextStyle(
                            fontSize: 11,
                            color: teks,
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'Admin',
                              child: Text('Admin'),
                            ),
                            DropdownMenuItem(
                              value: 'Pemilik',
                              child: Text('Pemilik'),
                            ),
                            DropdownMenuItem(
                              value: 'Pengelola Persediaan',
                              child: Text('Pengelola Persediaan'),
                            ),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setDialogState(() {
                                peran = value;
                              });
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text(
                    'Batal',
                    style: TextStyle(color: sekunder),
                  ),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (!(formKey.currentState?.validate() ?? false)) {
                      return;
                    }

                    final nama = namaController.text.trim();
                    final username = usernameController.text.trim();
                    final password = edit
                        ? (passwordController.text.isNotEmpty
                            ? passwordController.text
                            : (daftarPengguna[index]['password'] ?? ''))
                        : passwordController.text;

                    Navigator.pop(dialogContext);

                    try {
                      if (edit) {
                        final idUsers =
                            daftarPengguna[index]['id_users'] ?? '';
                        await AuthService.updateUser(
                          idUsers: idUsers,
                          nama: nama,
                          username: username,
                          password: password,
                          role: peran,
                        );
                      } else {
                        await AuthService.addUser(
                          nama: nama,
                          username: username,
                          password: password,
                          role: peran,
                        );
                      }
                      if (!mounted) return;
                      setState(_sinkronkanPengguna);
                      tampilkanPesan(
                        edit
                            ? 'Akun berhasil diperbarui.'
                            : 'Akun berhasil ditambahkan.',
                      );
                    } catch (e) {
                      tampilkanPesan(
                        e.toString().replaceFirst('Exception: ', ''),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: cokelat,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(
                    edit ? 'Simpan' : 'Tambah',
                    style: const TextStyle(fontSize: 11),
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    // Tunda dispose agar animasi tutup dialog selesai sepenuhnya
    Future.delayed(const Duration(milliseconds: 300), () {
      namaController.dispose();
      usernameController.dispose();
      passwordController.dispose();
    });
  }

  // =============================================
  // HAPUS AKUN
  // =============================================

  Future<void> hapusAkun(int index) async {
    if (index < 0 || index >= daftarPengguna.length) {
      return;
    }

    if (_isAkunUtama(daftarPengguna[index])) {
      tampilkanPesan(
        'Akun Pemilik utama tidak dapat dihapus.',
      );
      return;
    }

    final nama = daftarPengguna[index]['nama'] ?? '';

    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          title: const Text(
            'Hapus Akun',
            style: TextStyle(
              color: cokelat,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'Apakah kamu yakin ingin menghapus akun $nama?',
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
                style: TextStyle(
                  color: sekunder,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text(
                'Hapus',
                style: TextStyle(fontSize: 11),
              ),
            ),
          ],
        );
      },
    );

    if (konfirmasi != true || !mounted) return;

    final idUsers = daftarPengguna[index]['id_users'] ?? '';
    try {
      await AuthService.deleteUser(idUsers);
      if (!mounted) return;
      setState(_sinkronkanPengguna);
      tampilkanPesan('Akun $nama berhasil dihapus.');
    } catch (e) {
      tampilkanPesan(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  // =============================================
  // LABEL PERAN
  // =============================================

  Widget labelPeran(String peran) {
    Color warna;

    switch (peran) {
      case 'Admin':
        warna = const Color(0xFF2468CE);
        break;
      case 'Pemilik':
        warna = const Color(0xFF159B38);
        break;
      default:
        warna = sekunder;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: warna.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Text(
        peran,
        style: TextStyle(
          color: warna,
          fontSize: 8,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // =============================================
  // TOMBOL AKSI TABEL
  // =============================================

  Widget tombolAksi({
    required String judul,
    required VoidCallback aksi,
    bool hapus = false,
  }) {
    return SizedBox(
      height: 28,
      child: OutlinedButton(
        onPressed: aksi,
        style: OutlinedButton.styleFrom(
          foregroundColor:
              hapus ? Colors.red.shade700 : sekunder,
          padding: const EdgeInsets.symmetric(
            horizontal: 9,
          ),
          minimumSize: const Size(0, 25),
          side: BorderSide(
            color: hapus
                ? Colors.red.shade300
                : sekunder,
            width: 0.8,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        child: Text(
          judul,
          style: const TextStyle(
            fontSize: 9,
          ),
        ),
      ),
    );
  }

  // =============================================
  // KARTU STATISTIK
  // =============================================

  Widget kartuStatistik({
    required String judul,
    required int jumlah,
    required IconData ikon,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: garis),
          borderRadius: BorderRadius.circular(9),
        ),
        child: Row(
          children: [
            Icon(
              ikon,
              color: cokelat,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    jumlah.toString(),
                    style: const TextStyle(
                      color: cokelat,
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    judul,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: sekunder,
                      fontSize: 8,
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

  // =============================================
  // TABEL PENGGUNA
  // =============================================

  Widget tabelPengguna({
    required bool compact,
  }) {
    final data = penggunaTampil;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        9,
        9,
        9,
        5,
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
          width: 700,
          child: Column(
            children: [
              // HEADER TABEL
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 11,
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
                      flex: 3,
                      child: Text(
                        'Nama',
                        style: TextStyle(
                          color: sekunder,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(
                        'Nama Pengguna',
                        style: TextStyle(
                          color: sekunder,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(
                        'Peran',
                        style: TextStyle(
                          color: sekunder,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(
                        'Aksi',
                        style: TextStyle(
                          color: sekunder,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // DATA PENGGUNA
              if (data.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(25),
                  child: Text(
                    'Pengguna tidak ditemukan.',
                    style: TextStyle(
                      color: sekunder,
                      fontSize: 10,
                    ),
                  ),
                )
              else
                ...data.map((item) {
                  final index = daftarPengguna.indexOf(item);
                  final akunUtama = _isAkunUtama(item);

                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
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
                      crossAxisAlignment:
                          CrossAxisAlignment.center,
                      children: [
                        // NAMA
                        Expanded(
                          flex: 3,
                          child: Text(
                            item['nama'] ?? '',
                            style: const TextStyle(
                              color: teks,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),

                        // USERNAME
                        Expanded(
                          flex: 3,
                          child: Text(
                            item['username'] ?? '',
                            style: const TextStyle(
                              color: teks,
                              fontSize: 9,
                            ),
                          ),
                        ),

                        // PERAN
                        Expanded(
                          flex: 3,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: labelPeran(
                              item['peran'] ?? '',
                            ),
                          ),
                        ),

                        // AKSI
                        Expanded(
                          flex: 3,
                          child: akunUtama
                              ? const Text(
                                  'Akun utama',
                                  style: TextStyle(
                                    color: sekunder,
                                    fontSize: 9,
                                    fontStyle: FontStyle.italic,
                                  ),
                                )
                              : Wrap(
                                  spacing: 5,
                                  runSpacing: 5,
                                  children: [
                                    tombolAksi(
                                      judul: 'Ubah',
                                      aksi: () {
                                        tampilkanFormAkun(
                                          index: index,
                                        );
                                      },
                                    ),
                                    tombolAksi(
                                      judul: 'Hapus',
                                      hapus: true,
                                      aksi: () {
                                        hapusAkun(index);
                                      },
                                    ),
                                  ],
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
    );
  }

  // =============================================
  // INPUT PENCARIAN
  // =============================================

  Widget inputPencarian() {
    return SizedBox(
      height: 38,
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
          hintText: 'Cari nama atau username',
          hintStyle: const TextStyle(
            fontSize: 9,
            color: Colors.black45,
          ),
          prefixIcon: const Icon(
            Icons.search,
            size: 16,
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
                    size: 15,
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
              width: 1.2,
            ),
          ),
        ),
      ),
    );
  }

  // =============================================
  // FILTER PERAN
  // =============================================

  Widget filterPeranWidget() {
    return SizedBox(
      height: 38,
      child: DropdownButtonFormField<String>(
        value: filterPeran,
        isExpanded: true,
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 10,
          ),
          filled: true,
          fillColor: Colors.white,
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
        ),
        style: const TextStyle(
          fontSize: 9,
          color: teks,
        ),
        items: [
          'Semua peran',
          ...daftarPeran,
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
            filterPeran = value ?? 'Semua peran';
          });
        },
      ),
    );
  }

  // =============================================
  // KONTEN HALAMAN
  // =============================================

  Widget kontenDaftarPengguna({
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
            maxWidth: 1050,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // JUDUL
              Text(
                'DAFTAR PENGGUNA',
                style: TextStyle(
                  color: teks,
                  fontSize: compact ? 19 : 23,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 18),

              // STATISTIK
              if (compact)
                Column(
                  children: [
                    Row(
                      children: [
                        kartuStatistik(
                          judul: 'Admin',
                          jumlah: jumlahAdmin,
                          ikon: Icons.admin_panel_settings_outlined,
                        ),
                        const SizedBox(width: 8),
                        kartuStatistik(
                          judul: 'Pemilik',
                          jumlah: jumlahPemilik,
                          ikon: Icons.person_outline,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        kartuStatistik(
                          judul: 'Pengelola Persediaan',
                          jumlah: jumlahPengelola,
                          ikon: Icons.inventory_2_outlined,
                        ),
                      ],
                    ),
                  ],
                )
              else
                Row(
                  children: [
                    kartuStatistik(
                      judul: 'Admin',
                      jumlah: jumlahAdmin,
                      ikon: Icons.admin_panel_settings_outlined,
                    ),
                    const SizedBox(width: 10),
                    kartuStatistik(
                      judul: 'Pemilik',
                      jumlah: jumlahPemilik,
                      ikon: Icons.person_outline,
                    ),
                    const SizedBox(width: 10),
                    kartuStatistik(
                      judul: 'Pengelola',
                      jumlah: jumlahPengelola,
                      ikon: Icons.inventory_2_outlined,
                    ),
                  ],
                ),

              const SizedBox(height: 20),

              // TOMBOL TAMBAH
              Align(
                alignment: Alignment.centerRight,
                child: SizedBox(
                  height: 36,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      tampilkanFormAkun();
                    },
                    icon: const Icon(
                      Icons.add,
                      size: 15,
                    ),
                    label: const Text(
                      'Tambah akun',
                      style: TextStyle(
                        fontSize: 10,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: cokelat,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 13),

              // PENCARIAN DAN FILTER
              if (compact)
                Column(
                  children: [
                    inputPencarian(),
                    const SizedBox(height: 8),
                    filterPeranWidget(),
                  ],
                )
              else
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: inputPencarian(),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 1,
                      child: filterPeranWidget(),
                    ),
                  ],
                ),

              const SizedBox(height: 16),

              // TABEL
              tabelPengguna(
                compact: compact,
              ),

              const SizedBox(height: 12),

              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'Menampilkan ${penggunaTampil.length} '
                  'dari ${daftarPengguna.length} pengguna',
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

  // =============================================
  // BUILD HALAMAN
  // =============================================

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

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
                      child: kontenDaftarPengguna(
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

  // =============================================
  // SIDEBAR
  // =============================================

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

                      // MENU SIDEBAR
                      ...menu.map((item) {
                        final judul =
                            item['judul'] as String;
                        final ikon =
                            item['ikon'] as IconData;

                        final aktif =
                            judul == 'Daftar Pengguna';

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
}