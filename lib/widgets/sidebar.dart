import 'package:flutter/material.dart';
import '../config/warna.dart';

class Sidebar extends StatelessWidget {
  final String selectedMenu;
  final Function(String) onMenuTap;
  final VoidCallback onLogout;

  const Sidebar({
    super.key,
    required this.selectedMenu,
    required this.onMenuTap,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 180,
      color: coklat,
      child: Column(
        children: [
          const SizedBox(height: 30),
          const Icon(Icons.inventory_2, color: putih, size: 40),
          const SizedBox(height: 10),
          const Text(
            'THE DEWIS',
            style: TextStyle(
              color: putih,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 35),

          _menu(Icons.inventory, 'Data Barang'),
          _menu(Icons.category, 'Kategori'),

          const Spacer(),

          ListTile(
            leading: const Icon(Icons.logout, color: putih),
            title: const Text(
              'Keluar',
              style: TextStyle(color: putih),
            ),
            onTap: onLogout,
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _menu(IconData icon, String title) {
    final aktif = selectedMenu == title;

    return ListTile(
      selected: aktif,
      selectedTileColor: peach,
      leading: Icon(icon, color: aktif ? coklat : putih),
      title: Text(
        title,
        style: TextStyle(
          color: aktif ? coklat : putih,
          fontSize: 13,
          fontWeight: aktif ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      onTap: () => onMenuTap(title),
    );
  }
}