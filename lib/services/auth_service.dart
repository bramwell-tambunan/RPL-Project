import '../models/pengguna.dart';
import 'sheets_api_service.dart';

class AuthService {
  static Pengguna? currentUser;
  static final List<Pengguna> daftarUsers = [];
  static final List<Map<String, dynamic>> daftarPermintaan = [];
  static final Set<String> _sedangMenutupOtomatis = {};

static void setUsersFromRawList(List<dynamic> rawList) {
  daftarUsers
    ..clear()
    ..addAll(
      rawList
          .whereType<Map>()
          .map((e) => Pengguna.fromJson(Map<String, dynamic>.from(e)))
          .where((u) => u.username.isNotEmpty),
    );
}

static void setPermintaanFromRawList(List<dynamic> rawList) {
  daftarPermintaan
    ..clear()
    ..addAll(
      rawList.whereType<Map>().map<Map<String, dynamic>>((e) {
        return {
          'id_permintaan': (e['id_permintaan'] ?? '').toString(),
          'id_users': (e['id_users'] ?? '').toString(),
          'nama_user': (e['nama_users'] ?? e['nama_user'] ?? '').toString(),
          'tindakan': (e['tindakan'] ?? '').toString(),
          'durasi': (e['durasi'] ?? '').toString(),
          'alasan': (e['alasan'] ?? '').toString(),
          'status': (e['status'] ?? 'Menunggu').toString(),
          'waktu': (e['waktu'] ?? '').toString(),
        };
      }),
    );
}

  // =============================================
  // CEK STATUS & DURASI IZIN AKSES BARANG
  // =============================================

  static Map<String, dynamic>? get aksesAktifSaatIni {
    final sekarang = DateTime.now();

    for (final item in daftarPermintaan) {
      final status = (item['status'] ?? '').toString().trim();
      if (status != 'Aktif') continue;

      final waktuMulai = _parseTanggalWaktu((item['waktu'] ?? '').toString());
      final durasi = _parseDurasi((item['durasi'] ?? '').toString());

      if (waktuMulai == null) {
        return item;
      }

      final waktuBerakhir = waktuMulai.add(durasi);
      if (sekarang.isBefore(waktuBerakhir)) {
        return item;
      } else {
        // Waktu habis -> tutup akses otomatis di lokal & Google Sheets
        final idPermintaan = (item['id_permintaan'] ?? '').toString();
        item['status'] = 'Selesai';
        if (idPermintaan.isNotEmpty) {
          _tutupAksesKedaluwarsa(idPermintaan, (item['waktu'] ?? '').toString());
        }
      }
    }

    return null;
  }

  static bool get punyaAksesBarang => aksesAktifSaatIni != null;

  static bool get adaPermintaanMenunggu => daftarPermintaan.any(
        (p) => (p['status'] ?? '').toString().trim() == 'Menunggu',
      );

  static Duration? get sisaWaktuAkses {
    final aktif = aksesAktifSaatIni;
    if (aktif == null) return null;

    final waktuMulai = _parseTanggalWaktu((aktif['waktu'] ?? '').toString());
    if (waktuMulai == null) return null;

    final durasi = _parseDurasi((aktif['durasi'] ?? '').toString());
    final sisa = waktuMulai.add(durasi).difference(DateTime.now());
    return sisa.isNegative ? Duration.zero : sisa;
  }

  static void _tutupAksesKedaluwarsa(String idPermintaan, String waktuLama) {
    if (_sedangMenutupOtomatis.contains(idPermintaan)) return;
    _sedangMenutupOtomatis.add(idPermintaan);

    updateStatusPermintaan(
      idPermintaan: idPermintaan,
      status: 'Selesai',
      waktu: waktuLama,
    ).catchError((_) {}).whenComplete(() {
      _sedangMenutupOtomatis.remove(idPermintaan);
    });
  }

  static Duration _parseDurasi(String durasi) {
    final teks = durasi.trim().toLowerCase();
    final match = RegExp(r'(\d+)\s*(menit|jam|hari)').firstMatch(teks);
    if (match != null) {
      final angka = int.tryParse(match.group(1) ?? '30') ?? 30;
      final satuan = match.group(2) ?? 'menit';
      if (satuan == 'jam') return Duration(hours: angka);
      if (satuan == 'hari') return Duration(days: angka);
      return Duration(minutes: angka);
    }
    return const Duration(minutes: 30);
  }

  static DateTime? _parseTanggalWaktu(String raw) {
    final teks = raw.trim();
    if (teks.isEmpty) return null;

    // Coba format ISO / yyyy-MM-dd HH:mm:ss terlebih dahulu
    final iso = DateTime.tryParse(teks);
    if (iso != null) return iso;

    // Format aplikasi: "5 Des 2026 05:13"
    const mapBulan = {
      'jan': 1,
      'feb': 2,
      'mar': 3,
      'apr': 4,
      'mei': 5,
      'may': 5,
      'jun': 6,
      'jul': 7,
      'agu': 8,
      'aug': 8,
      'sep': 9,
      'okt': 10,
      'oct': 10,
      'nov': 11,
      'des': 12,
      'dec': 12,
    };

    final parts = teks.split(RegExp(r'\s+'));
    if (parts.length >= 4) {
      final hari = int.tryParse(parts[0]);
      final bulan = mapBulan[parts[1].toLowerCase()];
      final tahun = int.tryParse(parts[2]);
      final waktuParts = parts[3].split(':');

      if (hari != null &&
          bulan != null &&
          tahun != null &&
          waktuParts.length >= 2) {
        final jam = int.tryParse(waktuParts[0]) ?? 0;
        final menit = int.tryParse(waktuParts[1]) ?? 0;
        final detik = waktuParts.length >= 3
            ? (int.tryParse(waktuParts[2]) ?? 0)
            : 0;
        return DateTime(tahun, bulan, hari, jam, menit, detik);
      }
    }

    return null;
  }

  static String formatWaktuTampil(String raw) {
    final dt = _parseTanggalWaktu(raw);
    if (dt == null) return raw;
    return _formatTanggalWaktu(dt);
  }

  // =============================================
  // AUTENTIKASI & USERS
  // =============================================

  static Future<Pengguna> login(String username, String password) async {
    final res = await SheetsApiService.post('login', {
      'username': username.trim(),
      'password': password,
    });

    final data = res['data'] as Map<String, dynamic>? ?? {};
    final user = Pengguna.fromJson(data);
    currentUser = user;
    return user;
  }

  static void logout() {
    currentUser = null;
  }

  static Future<List<Pengguna>> fetchUsers() async {
    final res = await SheetsApiService.get('getUsers');
    final list = res['data'] as List<dynamic>? ?? [];
    setUsersFromRawList(list);
    return List<Pengguna>.unmodifiable(daftarUsers);
  }

  static Future<Pengguna> addUser({
    required String nama,
    required String username,
    required String password,
    required String role,
  }) async {
    final id = 'USR-${DateTime.now().millisecondsSinceEpoch}';
    final res = await SheetsApiService.post('addUser', {
      'id_users': id,
      'nama': nama.trim(),
      'username': username.trim(),
      'password': password,
      'role': role.trim(),
    });

    final created = Pengguna(
      idUsers: (res['id'] ?? id).toString(),
      nama: nama.trim(),
      username: username.trim(),
      password: password,
      role: role.trim(),
    );
    daftarUsers.add(created);
    return created;
  }

  static Future<void> updateUser({
    required String idUsers,
    required String nama,
    required String username,
    required String password,
    required String role,
  }) async {
    await SheetsApiService.post('updateUser', {
      'id_users': idUsers,
      'nama': nama.trim(),
      'username': username.trim(),
      'password': password,
      'role': role.trim(),
    });

    final idx = daftarUsers.indexWhere((u) => u.idUsers == idUsers);
    final updated = Pengguna(
      idUsers: idUsers,
      nama: nama.trim(),
      username: username.trim(),
      password: password,
      role: role.trim(),
    );
    if (idx != -1) {
      daftarUsers[idx] = updated;
    }
  }

  static Future<void> deleteUser(String idUsers) async {
    final res = await SheetsApiService.post('deleteUser', {'id_users': idUsers});
    if (res['users'] is List) {
      setUsersFromRawList(res['users'] as List<dynamic>);
    } else {
      daftarUsers.removeWhere((u) => u.idUsers == idUsers);
    }
  }

  // =============================================
  // PERMINTAAN AKSES
  // =============================================

static Future<List<Map<String, dynamic>>> fetchPermintaan() async {
  final res = await SheetsApiService.get('getPermintaan');
  final list = res['data'] as List<dynamic>? ?? [];
  setPermintaanFromRawList(list);
  // Evaluasi langsung apakah ada izin yang sudah melewati batas waktu
  final _ = punyaAksesBarang;
  return List<Map<String, dynamic>>.unmodifiable(daftarPermintaan);
}

  static Future<void> kirimPermintaan({
    required String tindakan,
    required String durasi,
    required String alasan,
  }) async {
    var user = currentUser;
    if (user == null && daftarUsers.isNotEmpty) {
      user = daftarUsers.firstWhere(
        (u) => u.role.toLowerCase().contains('admin'),
        orElse: () => daftarUsers.first,
      );
    }

    final waktu = _formatTanggalWaktu(DateTime.now());
    final namaUser = user != null ? '${user.nama} (${user.role})' : 'Admin';
    final idUsers = user?.idUsers ?? 'USR-001';

    final payload = {
      'id_users': idUsers,
      'nama_users': namaUser,
      'nama_user': namaUser,
      'tindakan': '$tindakan, $durasi',
      'durasi': durasi,
      'alasan': alasan.trim(),
      'status': 'Menunggu',
      'waktu': waktu,
    };

    final res = await SheetsApiService.post('addPermintaan', payload);
    payload['id_permintaan'] = (res['id'] ?? 'REQ-001').toString();
    daftarPermintaan.insert(0, payload);
  }

  static Future<void> updateStatusPermintaan({
    required String idPermintaan,
    required String status,
    String? waktu,
  }) async {
    final waktuBaru = waktu ?? _formatTanggalWaktu(DateTime.now());
    await SheetsApiService.post('updatePermintaan', {
      'id_permintaan': idPermintaan,
      'status': status,
      'waktu': waktuBaru,
    });

    final idx = daftarPermintaan.indexWhere(
      (p) => p['id_permintaan'] == idPermintaan,
    );
    if (idx != -1) {
      daftarPermintaan[idx]['status'] = status;
      daftarPermintaan[idx]['waktu'] = waktuBaru;
    }
  }

  static String _formatTanggalWaktu(DateTime dt) {
    const bulan = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    final jam = dt.hour.toString().padLeft(2, '0');
    final menit = dt.minute.toString().padLeft(2, '0');
    return '${dt.day} ${bulan[dt.month - 1]} ${dt.year} $jam:$menit';
  }
}