import '../models/kategori.dart';
import 'sheets_api_service.dart';

class KategoriService {
  static final List<Kategori> daftarKategori = [];

  static void setFromRawList(List<dynamic> rawList) {
    daftarKategori
      ..clear()
      ..addAll(
        rawList
            .whereType<Map<String, dynamic>>()
            .map(Kategori.fromJson)
            .where((k) => k.namaKategori.isNotEmpty),
      );
  }

  static List<String> get namaKategoriList {
    return daftarKategori.map((k) => k.namaKategori).toList();
  }

  static String namaById(String idKategori) {
    final target = idKategori.trim();
    for (final k in daftarKategori) {
      if (k.idKategori == target) return k.namaKategori;
    }
    return target;
  }

  static String? idByNama(String namaKategori) {
    final target = namaKategori.trim().toLowerCase();
    for (final k in daftarKategori) {
      if (k.namaKategori.toLowerCase() == target) {
        return k.idKategori;
      }
    }
    return null;
  }

  static Future<List<Kategori>> fetchKategori() async {
    final res = await SheetsApiService.get('getKategori');
    final list = res['data'] as List<dynamic>? ?? [];
    setFromRawList(list);
    return List<Kategori>.unmodifiable(daftarKategori);
  }

  static Future<Kategori> ensureKategori(String namaKategori) async {
    final existingId = idByNama(namaKategori);
    if (existingId != null) {
      return daftarKategori.firstWhere((k) => k.idKategori == existingId);
    }

    final idBaru = 'KAT-${DateTime.now().millisecondsSinceEpoch}';
    final res = await SheetsApiService.post('addKategori', {
      'id_kategori': idBaru,
      'nama_kategori': namaKategori.trim(),
    });

    final created = Kategori(
      idKategori: (res['id'] ?? idBaru).toString(),
      namaKategori: namaKategori.trim(),
    );
    daftarKategori.add(created);
    return created;
  }
}
