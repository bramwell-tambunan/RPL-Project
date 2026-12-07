import 'package:flutter/material.dart';
import '../../config/app_routes.dart';
import '../../services/barang_service.dart';
import '../../services/kategori_service.dart';
import '../admin/admin_inventory_store.dart';
import 'pengelola_sidebar.dart';

class StokPengelola extends StatefulWidget {
  const StokPengelola({super.key});

  @override
  State<StokPengelola> createState() => _StokPengelolaState();
}

class _StokPengelolaState extends State<StokPengelola> {
  static const Color cokelat = Color(0xFF592301);
  static const Color peach = Color(0xFFFFD6B4);
  static const Color garis = Color(0xFFD5B9A4);
  static const Color teks = Color(0xFF35251B);
  static const Color sekunder = Color(0xFF87624B);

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

  List<String> get kategori {
    final dariSheets = KategoriService.namaKategoriList;
    if (dariSheets.isNotEmpty) {
      return ['Semua kategori', ...dariSheets];
    }
    final dariBarang = barang
        .map((e) => e['kategori']?.toString() ?? '')
        .where((e) => e.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
    return ['Semua kategori', ...dariBarang];
  }

  List<Map<String, dynamic>> get barang => AdminInventoryStore.barang;

  int _angka(dynamic v) =>
      v is num ? v.toInt() : int.tryParse(v.toString()) ?? 0;

  String _formatRupiah(dynamic harga) {
    final nilai = _angka(harga);
    final angka = nilai.toString();
    final hasil = StringBuffer();
    for (int i = 0; i < angka.length; i++) {
      hasil.write(angka[i]);
      final sisa = angka.length - i - 1;
      if (sisa > 0 && sisa % 3 == 0) hasil.write('.');
    }
    return 'Rp ${hasil.toString()}';
  }

  List<Map<String, dynamic>> get barangTampil {
    return barang.where((item) {
      final kata = pencarian.toLowerCase();

      final cocokCari =
          item['nama'].toString().toLowerCase().contains(kata) ||
          item['kode'].toString().toLowerCase().contains(kata);

      final cocokKategori =
          kategoriAktif == 'Semua kategori' ||
          item['kategori'] == kategoriAktif;

      return cocokCari && cocokKategori;
    }).toList();
  }

  void navigasi(String route) {
    if (MediaQuery.of(context).size.width < 750) {
      Navigator.of(context).pop();
    }

    Navigator.pushReplacementNamed(context, route);
  }

  void keluar() {
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.login,
      (route) => false,
    );
  }

  Widget statusStok(bool aman) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: aman
            ? const Color(0xFFD9F5DB)
            : const Color(0xFFFFDADA),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Text(
        aman ? 'Aman' : 'Menipis',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: aman
              ? Colors.green.shade800
              : Colors.red.shade800,
        ),
      ),
    );
  }

  Widget tabelStok() {
    final data = barangTampil;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: garis),
        borderRadius: BorderRadius.circular(9),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(9),
        child: data.isEmpty
            ? const Padding(
                padding: EdgeInsets.all(28),
                child: Center(
                  child: Text(
                    'Barang tidak ditemukan.',
                    style: TextStyle(
                      color: sekunder,
                      fontSize: 12,
                    ),
                  ),
                ),
              )
            : SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  headingRowHeight: 42,
                  dataRowMinHeight: 50,
                  dataRowMaxHeight: 58,
                  horizontalMargin: 12,
                  columnSpacing: 20,
                  headingTextStyle: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: cokelat,
                  ),
                  dataTextStyle: const TextStyle(
                    fontSize: 10,
                    color: teks,
                  ),
                  columns: const [
                    DataColumn(label: Text('Kode')),
                    DataColumn(label: Text('Nama')),
                    DataColumn(label: Text('Kategori')),
                    DataColumn(label: Text('Stok')),
                    DataColumn(label: Text('Min.')),
                    DataColumn(label: Text('Harga')),
                    DataColumn(label: Text('Status')),
                  ],
                  rows: data.map((item) {
                    final stok = _angka(item['stok']);
                    final min = _angka(item['min']);
                    final satuan = item['satuan']?.toString() ?? '';
                    final aman = stok > min;
                    return DataRow(
                      cells: [
                        DataCell(
                          Text(item['kode'].toString()),
                        ),
                        DataCell(
                          SizedBox(
                            width: 135,
                            child: Text(
                              item['nama'].toString(),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        DataCell(
                          SizedBox(
                            width: 110,
                            child: Text(
                              item['kategori'].toString(),
                            ),
                          ),
                        ),
                        DataCell(
                          Text('$stok $satuan'),
                        ),
                        DataCell(
                          Text('$min'),
                        ),
                        DataCell(
                          Text(_formatRupiah(item['harga'])),
                        ),
                        DataCell(
                          statusStok(aman),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
      ),
    );
  }

  Widget inputPencarian() {
    return SizedBox(
      height: 42,
      child: TextField(
        onChanged: (value) {
          setState(() {
            pencarian = value;
          });
        },
        decoration: InputDecoration(
          hintText: 'Cari kode atau nama barang',
          hintStyle: const TextStyle(fontSize: 11),
          prefixIcon: const Icon(
            Icons.search,
            size: 18,
            color: sekunder,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: garis),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: garis),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(
              color: cokelat,
              width: 1.3,
            ),
          ),
        ),
      ),
    );
  }

  Widget filterKategori() {
    return SizedBox(
      height: 42,
      child: DropdownButtonFormField<String>(
        initialValue: kategoriAktif,
        isExpanded: true,
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
          ),
          filled: true,
          fillColor: const Color(0xFFFFE4D0),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: garis),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: garis),
          ),
        ),
        style: const TextStyle(
          fontSize: 11,
          color: teks,
        ),
        items: kategori.map((item) {
          return DropdownMenuItem(
            value: item,
            child: Text(
              item,
              overflow: TextOverflow.ellipsis,
            ),
          );
        }).toList(),
        onChanged: (value) {
          setState(() {
            kategoriAktif = value ?? 'Semua kategori';
          });
        },
      ),
    );
  }

  Widget kontenStok(bool compact) {
    return Padding(
      padding: EdgeInsets.all(compact ? 15 : 25),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 1100,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'STOK BARANG',
                style: TextStyle(
                  color: teks,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 18),

              if (compact) ...[
                inputPencarian(),
                const SizedBox(height: 10),
                filterKategori(),
              ] else
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: inputPencarian(),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: filterKategori(),
                    ),
                  ],
                ),

              const SizedBox(height: 18),

              tabelStok(),

              const SizedBox(height: 25),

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

  @override
  Widget build(BuildContext context) {
    final desktop =
        MediaQuery.of(context).size.width >= 750;

    return Scaffold(
      backgroundColor: peach,

      drawer: desktop
          ? null
          : Drawer(
              width: 260,
              child: PengelolaSidebar(
                mobile: true,
                currentRoute: AppRoutes.stokPengelola,
                onNavigate: navigasi,
                onLogout: keluar,
              ),
            ),

      body: SafeArea(
        child: Row(
          children: [
            if (desktop)
              PengelolaSidebar(
                currentRoute: AppRoutes.stokPengelola,
                onNavigate: navigasi,
                onLogout: keluar,
              ),

            Expanded(
              child: Column(
                children: [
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

                  Expanded(
                    child: SingleChildScrollView(
                      child: kontenStok(!desktop),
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