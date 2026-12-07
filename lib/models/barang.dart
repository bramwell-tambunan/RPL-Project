class Barang {
  final String idBarang;
  final String idKategori;
  final String namaKategori;
  final String kodeBarang;
  final String namaBarang;
  final String satuan;
  final int harga;
  final int stokSaatIni;
  final int batasMinimum;

  const Barang({
    required this.idBarang,
    required this.idKategori,
    this.namaKategori = '',
    required this.kodeBarang,
    required this.namaBarang,
    required this.satuan,
    required this.harga,
    required this.stokSaatIni,
    required this.batasMinimum,
  });

  static int _toInt(dynamic value) {
    if (value is num) return value.toInt();
    final cleaned = value.toString().replaceAll(RegExp(r'[^0-9-]'), '');
    return int.tryParse(cleaned) ?? 0;
  }

  factory Barang.fromJson(
    Map<String, dynamic> json, {
    String namaKategori = '',
  }) {
    return Barang(
      idBarang: (json['id_barang'] ?? '').toString().trim(),
      idKategori: (json['id_kategori'] ?? '').toString().trim(),
      namaKategori: namaKategori,
      kodeBarang: (json['kode_barang'] ?? json['kode_baramg'] ?? '')
          .toString()
          .trim(),
      namaBarang: (json['nama_barang'] ?? '').toString().trim(),
      satuan: (json['satuan'] ?? 'pcs').toString().trim(),
      harga: _toInt(json['harga']),
      stokSaatIni: _toInt(json['stok_saat_ini']),
      batasMinimum: _toInt(json['batas_minimum']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_barang': idBarang,
      'id_kategori': idKategori,
      'kode_barang': kodeBarang,
      'nama_barang': namaBarang,
      'satuan': satuan,
      'harga': harga,
      'stok_saat_ini': stokSaatIni,
      'batas_minimum': batasMinimum,
    };
  }

  Map<String, dynamic> toStoreMap() {
    return {
      'id_barang': idBarang,
      'id_kategori': idKategori,
      'kode': kodeBarang,
      'nama': namaBarang,
      'kategori': namaKategori.isNotEmpty ? namaKategori : idKategori,
      'stok': stokSaatIni,
      'satuan': satuan,
      'min': batasMinimum,
      'harga': harga,
    };
  }
}
