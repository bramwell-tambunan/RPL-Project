import '../models/barang.dart';
import '../pages/admin/admin_inventory_store.dart';
import 'auth_service.dart';
import 'kategori_service.dart';
import 'sheets_api_service.dart';

class BarangService {
  static bool sudahDimuat = false;
  static final List<Map<String, dynamic>> daftarBarangMasuk = [];
  static final List<Map<String, dynamic>> daftarBarangKeluar = [];

  static Future<void> fetchAll({bool force = false}) async {
    if (sudahDimuat && !force) return;

    final res = await SheetsApiService.get('getAll');
    final data = res['data'] as Map<String, dynamic>? ?? {};

    AuthService.setUsersFromRawList(data['users'] as List<dynamic>? ?? []);
    KategoriService.setFromRawList(data['kategori'] as List<dynamic>? ?? []);
    AuthService.setPermintaanFromRawList(
      data['permintaan_akses'] as List<dynamic>? ?? [],
    );

    _setBarangFromRawList(data['barang'] as List<dynamic>? ?? []);
    _setBarangMasukFromRawList(data['barang_masuk'] as List<dynamic>? ?? []);
    _setBarangKeluarFromRawList(data['barang_keluar'] as List<dynamic>? ?? []);

    sudahDimuat = true;
  }

  static void _setBarangFromRawList(List<dynamic> rawList) {
    final items = rawList
        .whereType<Map<String, dynamic>>()
        .map((json) {
          final idKat = (json['id_kategori'] ?? '').toString().trim();
          final namaKat = KategoriService.namaById(idKat);
          return Barang.fromJson(json, namaKategori: namaKat).toStoreMap();
        })
        .where((b) => b['nama'].toString().isNotEmpty)
        .toList();

    AdminInventoryStore.barang
      ..clear()
      ..addAll(items);
  }

  static Map<String, dynamic>? _findBarangById(String idBarang) {
    for (final item in AdminInventoryStore.barang) {
      if (item['id_barang']?.toString() == idBarang) return item;
    }
    return null;
  }

  static void _setBarangMasukFromRawList(List<dynamic> rawList) {
    final list = rawList.whereType<Map<String, dynamic>>().map((json) {
      final idBarang = (json['id_barang'] ?? '').toString().trim();
      final barang = _findBarangById(idBarang);
      final namaBarang = barang?['nama']?.toString() ?? idBarang;
      final satuan = barang?['satuan']?.toString() ?? '';
      final jumlah = _toInt(json['jumlah_masuk']);
      final tanggalRaw = (json['tanggal_masuk'] ?? '').toString().trim();
      final tanggalDt = _parseDate(tanggalRaw);

      return {
        'id_masuk': (json['id_masuk'] ?? '').toString(),
        'id_barang': idBarang,
        'id_users': (json['id_users'] ?? '').toString(),
        'tanggal': tanggalDt != null ? formatTanggalSingkat(tanggalDt) : tanggalRaw,
        'tanggal_raw': tanggalRaw,
        'tanggalValue': tanggalDt,
        'barang': namaBarang,
        'jumlah_angka': jumlah,
        'jumlah': satuan.isNotEmpty ? '$jumlah $satuan' : '$jumlah',
        'pemasok': (json['nama_pemasok'] ?? '').toString(),
      };
    }).toList();

    daftarBarangMasuk
      ..clear()
      ..addAll(list.reversed);
  }

  static void _setBarangKeluarFromRawList(List<dynamic> rawList) {
    final list = rawList.whereType<Map<String, dynamic>>().map((json) {
      final idBarang = (json['id_barang'] ?? '').toString().trim();
      final barang = _findBarangById(idBarang);
      final namaBarang = barang?['nama']?.toString() ?? idBarang;
      final satuan = barang?['satuan']?.toString() ?? '';
      final jumlah = _toInt(json['jumlah_keluar']);
      final tanggalRaw = (json['tanggal_keluar'] ?? '').toString().trim();
      final tanggalDt = _parseDate(tanggalRaw);

      return {
        'id_keluar': (json['id_keluar'] ?? '').toString(),
        'id_barang': idBarang,
        'id_users': (json['id_users'] ?? '').toString(),
        'tanggal': tanggalDt != null ? formatTanggalSingkat(tanggalDt) : tanggalRaw,
        'tanggal_raw': tanggalRaw,
        'tanggalValue': tanggalDt,
        'barang': namaBarang,
        'jumlah_angka': jumlah,
        'jumlah': satuan.isNotEmpty ? '$jumlah $satuan' : '$jumlah',
        'alasan': (json['alasan'] ?? '').toString(),
      };
    }).toList();

    daftarBarangKeluar
      ..clear()
      ..addAll(list.reversed);
  }

  static Future<Map<String, dynamic>> tambahBarang({
    required String kode,
    required String nama,
    required String namaKategori,
    required int stok,
    required String satuan,
    required int min,
    required int harga,
  }) async {
    final kategori = await KategoriService.ensureKategori(namaKategori);
    final idBarang = 'BRG-${DateTime.now().millisecondsSinceEpoch}';

    final res = await SheetsApiService.post('addBarang', {
      'id_barang': idBarang,
      'id_kategori': kategori.idKategori,
      'kode_barang': kode.trim().toUpperCase(),
      'nama_barang': nama.trim(),
      'satuan': satuan.trim(),
      'harga': harga,
      'stok_saat_ini': stok,
      'batas_minimum': min,
    });

    final finalId = (res['id'] ?? idBarang).toString();
    final itemMap = {
      'id_barang': finalId,
      'id_kategori': kategori.idKategori,
      'kode': kode.trim().toUpperCase(),
      'nama': nama.trim(),
      'kategori': kategori.namaKategori,
      'stok': stok,
      'satuan': satuan.trim(),
      'min': min,
      'harga': harga,
    };

    AdminInventoryStore.barang.add(itemMap);
    return itemMap;
  }

  static Future<void> ubahBarang({
    required Map<String, dynamic> item,
    required String kode,
    required String nama,
    required String namaKategori,
    required int stok,
    required String satuan,
    required int min,
    required int harga,
  }) async {
    final kategori = await KategoriService.ensureKategori(namaKategori);
    final idBarang = (item['id_barang'] ?? '').toString();

    await SheetsApiService.post('updateBarang', {
      'id_barang': idBarang,
      'id_kategori': kategori.idKategori,
      'kode_barang': kode.trim().toUpperCase(),
      'nama_barang': nama.trim(),
      'satuan': satuan.trim(),
      'harga': harga,
      'stok_saat_ini': stok,
      'batas_minimum': min,
    });

    item['id_kategori'] = kategori.idKategori;
    item['kode'] = kode.trim().toUpperCase();
    item['nama'] = nama.trim();
    item['kategori'] = kategori.namaKategori;
    item['stok'] = stok;
    item['satuan'] = satuan.trim();
    item['min'] = min;
    item['harga'] = harga;
  }

  static Future<void> hapusBarang(Map<String, dynamic> item) async {
    final idBarang = (item['id_barang'] ?? '').toString();
    await SheetsApiService.post('deleteBarang', {'id_barang': idBarang});
    AdminInventoryStore.barang.remove(item);
  }

  static Future<void> simpanBarangMasuk({
    required Map<String, dynamic> barang,
    required DateTime tanggal,
    required int jumlah,
    required String pemasok,
  }) async {
    final idBarang = (barang['id_barang'] ?? '').toString();
    final idUsers = AuthService.currentUser?.idUsers ?? '';
    final tanggalIso = formatTanggalIso(tanggal);
    final idMasuk = 'IN-${DateTime.now().millisecondsSinceEpoch}';

    final res = await SheetsApiService.post('addBarangMasuk', {
      'id_masuk': idMasuk,
      'id_barang': idBarang,
      'id_users': idUsers,
      'tanggal_masuk': tanggalIso,
      'jumlah_masuk': jumlah,
      'nama_pemasok': pemasok.trim(),
    });

    final stokBaru = _toInt(res['stok_saat_ini']);
    if (stokBaru > 0 || res['stok_saat_ini'] != null) {
      barang['stok'] = stokBaru;
    } else {
      barang['stok'] = _toInt(barang['stok']) + jumlah;
    }

    final satuan = barang['satuan']?.toString() ?? '';
    daftarBarangMasuk.insert(0, {
      'id_masuk': (res['id'] ?? idMasuk).toString(),
      'id_barang': idBarang,
      'id_users': idUsers,
      'tanggal': formatTanggalSingkat(tanggal),
      'tanggal_raw': tanggalIso,
      'tanggalValue': tanggal,
      'barang': barang['nama']?.toString() ?? '',
      'jumlah_angka': jumlah,
      'jumlah': satuan.isNotEmpty ? '$jumlah $satuan' : '$jumlah',
      'pemasok': pemasok.trim(),
    });
  }

  static Future<void> simpanBarangKeluar({
    required Map<String, dynamic> barang,
    required DateTime tanggal,
    required int jumlah,
    required String alasan,
  }) async {
    final idBarang = (barang['id_barang'] ?? '').toString();
    final idUsers = AuthService.currentUser?.idUsers ?? '';
    final tanggalIso = formatTanggalIso(tanggal);
    final idKeluar = 'OUT-${DateTime.now().millisecondsSinceEpoch}';

    final res = await SheetsApiService.post('addBarangKeluar', {
      'id_keluar': idKeluar,
      'id_barang': idBarang,
      'id_users': idUsers,
      'tanggal_keluar': tanggalIso,
      'jumlah_keluar': jumlah,
      'alasan': alasan.trim(),
    });

    if (res['stok_saat_ini'] != null) {
      barang['stok'] = _toInt(res['stok_saat_ini']);
    } else {
      barang['stok'] = _toInt(barang['stok']) - jumlah;
    }

    final satuan = barang['satuan']?.toString() ?? '';
    daftarBarangKeluar.insert(0, {
      'id_keluar': (res['id'] ?? idKeluar).toString(),
      'id_barang': idBarang,
      'id_users': idUsers,
      'tanggal': formatTanggalSingkat(tanggal),
      'tanggal_raw': tanggalIso,
      'tanggalValue': tanggal,
      'barang': barang['nama']?.toString() ?? '',
      'jumlah_angka': jumlah,
      'jumlah': satuan.isNotEmpty ? '$jumlah $satuan' : '$jumlah',
      'alasan': alasan.trim(),
    });
  }

  static int _toInt(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse(value.toString().replaceAll(RegExp(r'[^0-9-]'), '')) ?? 0;
  }

  static DateTime? _parseDate(String raw) {
    if (raw.isEmpty) return null;
    final iso = DateTime.tryParse(raw);
    if (iso != null) return iso;

    final slashParts = raw.split('/');
    if (slashParts.length == 3) {
      final d = int.tryParse(slashParts[0]);
      final m = int.tryParse(slashParts[1]);
      final y = int.tryParse(slashParts[2]);
      if (d != null && m != null && y != null) {
        return DateTime(y, m, d);
      }
    }
    return null;
  }

  static String formatTanggalIso(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static String formatTanggalSingkat(DateTime dt) {
    const bulan = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    return '${dt.day} ${bulan[dt.month - 1]} ${dt.year}';
  }
}
