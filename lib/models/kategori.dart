class Kategori {
  final String idKategori;
  final String namaKategori;

  const Kategori({
    required this.idKategori,
    required this.namaKategori,
  });

  factory Kategori.fromJson(Map<String, dynamic> json) {
    return Kategori(
      idKategori: (json['id_kategori'] ?? '').toString().trim(),
      namaKategori:
          (json['nama_kategori'] ?? json['nama kategori'] ?? '')
              .toString()
              .trim(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_kategori': idKategori,
      'nama_kategori': namaKategori,
    };
  }
}
