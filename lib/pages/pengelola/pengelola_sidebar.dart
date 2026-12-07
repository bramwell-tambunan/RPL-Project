
import 'package:flutter/material.dart';
import '../../config/app_routes.dart';

class PengelolaSidebar extends StatelessWidget {
  const PengelolaSidebar({
    super.key,
    required this.currentRoute,
    required this.onNavigate,
    required this.onLogout,
    this.mobile = false,
  });

  final String currentRoute;
  final ValueChanged<String> onNavigate;
  final VoidCallback onLogout;
  final bool mobile;

  static const Color cokelat = Color(0xFF592301);

  // MENU SIDEBAR
  Widget menuItem({
    required String judul,
    required IconData ikon,
    required String route,
  }) {
    final bool aktif = currentRoute == route;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 3,
      ),
      child: Material(
        color: aktif
            ? Colors.white.withValues(alpha: 0.45)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () {
            if (!aktif) {
              onNavigate(route);
            }
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 11,
              vertical: 12,
            ),
            child: Row(
              children: [
                Icon(
                  ikon,
                  color: Colors.white,
                  size: 19,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    judul,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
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
  }

  // PROFIL PENGELOLA
  Widget profilPengelola() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        17, 12, 17, 18,
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(
            color: Colors.white38,
          ),
          borderRadius: BorderRadius.circular(9),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pengelola Gudang',
              style: TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Pengelola',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 10,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 35,
              child: OutlinedButton.icon(
                onPressed: onLogout,
                icon: const Icon(
                  Icons.logout,
                  size: 15,
                ),
                label: const Text(
                  'Keluar',
                  style: TextStyle(fontSize: 11),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(
                    color: Colors.white54,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(7),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // TAMPILAN SIDEBAR
  @override
  Widget build(BuildContext context) {
    return Container(
      width: mobile ? 260 : 190,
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
                      const Padding(
                        padding: EdgeInsets.fromLTRB(
                          22, 28, 15, 22,
                        ),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              'THE\nDEWIS',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                height: 1.05,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Persediaan Barang',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 10,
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

                      // MENU 1: STOK
                      menuItem(
                        judul: 'Stok',
                        ikon: Icons.inventory_2_outlined,
                        route: AppRoutes.stokPengelola,
                      ),

                      // MENU 2: BARANG MASUK
                      menuItem(
                        judul: 'Barang Masuk',
                        ikon: Icons.move_to_inbox_outlined,
                        route: AppRoutes.barangMasuk,
                      ),

                      // MENU 3: BARANG KELUAR
                      menuItem(
                        judul: 'Barang Keluar',
                        ikon: Icons.outbox_outlined,
                        route: AppRoutes.barangKeluar,
                      ),

                      // MENU 4: PERLU DIBELI
                      menuItem(
                        judul: 'Perlu Dibeli',
                        ikon: Icons.shopping_cart_outlined,
                        route: AppRoutes.perluDibeli,
                      ),

                      const Spacer(),

                      // PROFIL DAN KELUAR
                      profilPengelola(),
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
