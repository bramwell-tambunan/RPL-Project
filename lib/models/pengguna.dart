class Pengguna {
  final String idUsers;
  final String nama;
  final String username;
  final String password;
  final String role;

  const Pengguna({
    required this.idUsers,
    required this.nama,
    required this.username,
    this.password = '',
    required this.role,
  });

  factory Pengguna.fromJson(Map<String, dynamic> json) {
    return Pengguna(
      idUsers: (json['id_users'] ?? '').toString().trim(),
      nama: (json['nama'] ?? '').toString().trim(),
      username: (json['username'] ?? '').toString().trim(),
      password: (json['password'] ?? '').toString(),
      role: (json['role'] ?? '').toString().trim(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_users': idUsers,
      'nama': nama,
      'username': username,
      'password': password,
      'role': role,
    };
  }

  Map<String, String> toUiMap() {
    return {
      'id_users': idUsers,
      'nama': nama,
      'username': username,
      'password': password,
      'peran': role,
    };
  }
}
