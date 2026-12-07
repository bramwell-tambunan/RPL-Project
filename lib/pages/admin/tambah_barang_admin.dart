import 'package:flutter/material.dart';

import 'admin_inventory_store.dart';

class TambahBarangAdmin extends StatefulWidget {
  final List<String> daftarKategori;

  const TambahBarangAdmin({
    super.key,
    required this.daftarKategori,
  });

  @override
  State<TambahBarangAdmin> createState() => _TambahBarangAdminState();
}

class _TambahBarangAdminState extends State<TambahBarangAdmin> {
  // =============================================
  // WARNA THE DEWIS
  // =============================================

  static const Color cokelat = Color(0xFF592301);
  static const Color peach = Color(0xFFFFD6B4);
  static const Color garis = Color(0xFFE5C3A8);
  static const Color teks = Color(0xFF35251B);
  static const Color sekunder = Color(0xFF87624B);

  // =============================================
  // FORM & CONTROLLER
  // =============================================

  final _formKey = GlobalKey<FormState>();

  final TextEditingController namaController = TextEditingController();
  final TextEditingController stokController = TextEditingController();
  final TextEditingController minController = TextEditingController();
  final TextEditingController hargaController = TextEditingController();

  static const List<String> _kodeDepanDefault = [
    'BK',
    'SK',
    'GS',
    'PS',
    'AD',
    'KB',
  ];

  static const List<String> _daftarSatuan = [
    'pcs',
    'kg',
    'gram',
    'liter',
    'ml',
    'pack',
    'box',
    'botol',
    'kaleng',
    'sachet',
  ];

  late String kodeDepanDipilih;
  late String kategoriDipilih;
  String satuanDipilih = 'pcs';

  List<String> get daftarKodeDepan {
    final hasil = <String>[..._kodeDepanDefault];

    // Tambahkan inisial dari kategori jika ada kategori baru
    for (final kat in widget.daftarKategori) {
      final kata = kat
          .trim()
          .split(RegExp(r'\s+'))
          .where((w) => w.isNotEmpty)
          .toList();
      if (kata.isNotEmpty) {
        final inisial = kata.length >= 2
            ? '${kata[0][0]}${kata[1][0]}'.toUpperCase()
            : kata[0]
                .substring(0, kata[0].length >= 2 ? 2 : 1)
                .toUpperCase();
        if (inisial.length == 2 && !hasil.contains(inisial)) {
          hasil.add(inisial);
        }
      }
    }

    // Pastikan prefix yang sudah ada di data barang tetap tersedia
    for (final item in AdminInventoryStore.barang) {
      final kode = (item['kode'] ?? '').toString().trim().toUpperCase();
      final match = RegExp(r'^([A-Z]+)-\d+$').firstMatch(kode);
      if (match != null) {
        final prefix = match.group(1)!;
        if (!hasil.contains(prefix)) {
          hasil.add(prefix);
        }
      }
    }

    return hasil;
  }

  /// Menghasilkan kode lengkap otomatis (contoh: pilih 'SK' -> 'SK-001' / 'SK-002')
  String get kodeBarangOtomatis {
    final prefix = kodeDepanDipilih.trim().toUpperCase();
    final regex = RegExp('^${RegExp.escape(prefix)}-(\\d+)\$');

    int nomorTertinggi = 0;
    for (final item in AdminInventoryStore.barang) {
      final kodeAda = (item['kode'] ?? '').toString().trim().toUpperCase();
      final match = regex.firstMatch(kodeAda);
      if (match != null) {
        final angka = int.tryParse(match.group(1) ?? '0') ?? 0;
        if (angka > nomorTertinggi) {
          nomorTertinggi = angka;
        }
      }
    }

    final nomorBerikutnya = nomorTertinggi + 1;
    return '$prefix-${nomorBerikutnya.toString().padLeft(3, '0')}';
  }

  @override
  void initState() {
    super.initState();
    final opsiKode = daftarKodeDepan;
    kodeDepanDipilih = opsiKode.isNotEmpty ? opsiKode.first : 'BK';

    kategoriDipilih = widget.daftarKategori.isNotEmpty
        ? widget.daftarKategori.first
        : 'Biji Kopi';
  }

  @override
  void dispose() {
    namaController.dispose();
    stokController.dispose();
    minController.dispose();
    hargaController.dispose();
    super.dispose();
  }

  InputDecoration _dekorasiInput(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        fontSize: 12,
        color: Colors.black38,
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 14,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: garis),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: garis),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: cokelat, width: 1.4),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.red),
      ),
    );
  }

  Widget _labelField(String teksLabel) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        teksLabel,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: teks,
        ),
      ),
    );
  }

  void _simpanBarang() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    Navigator.pop(context, {
      'kode': kodeBarangOtomatis,
      'nama': namaController.text.trim(),
      'kategori': kategoriDipilih,
      'stok': stokController.text.trim(),
      'satuan': satuanDipilih,
      'min': minController.text.trim(),
      'harga': hargaController.text.trim(),
    });
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.of(context).size.width < 600;
    final opsiKode = daftarKodeDepan;
    final opsiKategori = widget.daftarKategori.isNotEmpty
        ? widget.daftarKategori
        : [kategoriDipilih];

    return Scaffold(
      backgroundColor: peach,
      appBar: AppBar(
        backgroundColor: cokelat,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          tooltip: 'Kembali',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 16 : 28,
            vertical: 22,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 740),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'TAMBAH BARANG',
                    style: TextStyle(
                      color: cokelat,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Lengkapi informasi barang yang akan ditambahkan.',
                    style: TextStyle(
                      color: sekunder,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 18),

                  // CARD FORM
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(compact ? 16 : 24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: garis),
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // KODE BARANG (DROPDOWN KODE DEPAN + NOMOR OTOMATIS)
                          _labelField('Kode Barang'),
                          DropdownButtonFormField<String>(
                            initialValue: opsiKode.contains(kodeDepanDipilih)
                                ? kodeDepanDipilih
                                : opsiKode.first,
                            isExpanded: true,
                            decoration: _dekorasiInput('Pilih kode barang'),
                            style: const TextStyle(
                              fontSize: 12,
                              color: teks,
                            ),
                            items: opsiKode.map((kode) {
                              return DropdownMenuItem<String>(
                                value: kode,
                                child: Text(kode),
                              );
                            }).toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setState(() {
                                  kodeDepanDipilih = value;
                                });
                              }
                            },
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF4EC),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: garis),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.tag,
                                  size: 14,
                                  color: cokelat,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Kode otomatis: $kodeBarangOtomatis',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: cokelat,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 16),

                          // NAMA BARANG
                          _labelField('Nama Barang'),
                          TextFormField(
                            controller: namaController,
                            textCapitalization: TextCapitalization.words,
                            style: const TextStyle(fontSize: 12, color: teks),
                            decoration:
                                _dekorasiInput('Masukkan nama barang'),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Nama barang wajib diisi.';
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 16),

                          // KATEGORI BARANG
                          _labelField('Kategori Barang'),
                          DropdownButtonFormField<String>(
                            initialValue: opsiKategori.contains(kategoriDipilih)
                                ? kategoriDipilih
                                : opsiKategori.first,
                            isExpanded: true,
                            decoration:
                                _dekorasiInput('Pilih kategori barang'),
                            style: const TextStyle(
                              fontSize: 12,
                              color: teks,
                            ),
                            items: opsiKategori.map((kat) {
                              return DropdownMenuItem<String>(
                                value: kat,
                                child: Text(kat),
                              );
                            }).toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setState(() {
                                  kategoriDipilih = value;
                                });
                              }
                            },
                          ),

                          const SizedBox(height: 16),

                          // JUMLAH STOK & SATUAN
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _labelField('Jumlah Stok'),
                                    TextFormField(
                                      controller: stokController,
                                      keyboardType: TextInputType.number,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: teks,
                                      ),
                                      decoration:
                                          _dekorasiInput('Contoh: 10'),
                                      validator: (value) {
                                        final angka =
                                            int.tryParse(value?.trim() ?? '');
                                        if (angka == null || angka < 0) {
                                          return 'Masukkan jumlah stok valid.';
                                        }
                                        return null;
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _labelField('Satuan'),
                                    DropdownButtonFormField<String>(
                                      initialValue: satuanDipilih,
                                      isExpanded: true,
                                      decoration:
                                          _dekorasiInput('Pilih satuan'),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: teks,
                                      ),
                                      items: _daftarSatuan.map((satuan) {
                                        return DropdownMenuItem<String>(
                                          value: satuan,
                                          child: Text(satuan),
                                        );
                                      }).toList(),
                                      onChanged: (value) {
                                        if (value != null) {
                                          setState(() {
                                            satuanDipilih = value;
                                          });
                                        }
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 16),

                          // STOK MINIMUM
                          _labelField('Stok Minimum'),
                          TextFormField(
                            controller: minController,
                            keyboardType: TextInputType.number,
                            style: const TextStyle(fontSize: 12, color: teks),
                            decoration: _dekorasiInput('Contoh: 5'),
                            validator: (value) {
                              final angka = int.tryParse(value?.trim() ?? '');
                              if (angka == null || angka < 0) {
                                return 'Masukkan stok minimum valid.';
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 16),

                          // HARGA BARANG
                          _labelField('Harga Barang (Rp)'),
                          TextFormField(
                            controller: hargaController,
                            keyboardType: TextInputType.number,
                            style: const TextStyle(fontSize: 12, color: teks),
                            decoration: _dekorasiInput('Contoh: 25000'),
                            validator: (value) {
                              final angka = int.tryParse(value?.trim() ?? '');
                              if (angka == null || angka < 0) {
                                return 'Masukkan harga barang valid.';
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 24),

                          // TOMBOL AKSI
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              OutlinedButton(
                                onPressed: () => Navigator.pop(context),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: sekunder,
                                  side: const BorderSide(color: garis),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: const Text(
                                  'Batal',
                                  style: TextStyle(fontSize: 12),
                                ),
                              ),
                              const SizedBox(width: 10),
                              ElevatedButton(
                                onPressed: _simpanBarang,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: cokelat,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 22,
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: const Text(
                                  'Simpan',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}