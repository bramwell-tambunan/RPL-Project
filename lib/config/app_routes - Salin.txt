import 'package:flutter/material.dart';

// =============================================
// LOGIN
// =============================================

import '../pages/login_page.dart';

// =============================================
// ADMIN
// =============================================


import '../pages/admin/data_barang_admin.dart';
import '../pages/admin/tambah_barang_admin.dart';

import '../pages/admin/barang_keluar_admin.dart';

// =============================================
// PENGELOLA
// =============================================

import '../pages/pengelola/stok_pengelola.dart';
import '../pages/pengelola/barang_masuk.dart';
import '../pages/pengelola/barang_keluar.dart';
import '../pages/pengelola/perlu_dibeli_pengelola.dart';

// =============================================
// PEMILIK
// =============================================

import '../pages/pemilik/dashboard_pemilik.dart';
import '../pages/pemilik/perlu_dibeli_pemilik.dart';
import '../pages/pemilik/stok_barang_pemilik.dart';
import '../pages/pemilik/permintaan_pemilik.dart';
import '../pages/pemilik/daftar_pengguna_pemilik.dart';
import '../pages/pemilik/laporan_pemilik.dart';

// =============================================
// CLASS APP ROUTES
// =============================================

class AppRoutes {
  // LOGIN
  static const String login = '/login';

  // ADMIN
 
  static const String dataBarang = '/data-barang';
  static const String tambahBarang = '/tambah-barang';
  
  static const String barangKeluarAdmin =
      '/barang-keluar-admin';

  // PENGELOLA
  static const String stokPengelola = '/stok-pengelola';
  static const String barangMasuk = '/barang-masuk';
  static const String barangKeluar = '/barang-keluar';
  static const String perluDibeli = '/perlu-dibeli';

  // PEMILIK
  static const String dashboardPemilik =
      '/dashboard-pemilik';

  static const String perluDibeliPemilik =
      '/perlu-dibeli-pemilik';

  static const String stokBarangPemilik =
      '/stok-barang-pemilik';

  static const String permintaanPemilik =
      '/permintaan-pemilik';

  static const String daftarPenggunaPemilik =
      '/daftar-pengguna-pemilik';

  static const String laporanPemilik =
      '/laporan-pemilik';

  // =============================================
  // DAFTAR ROUTES
  // =============================================

  static Map<String, WidgetBuilder> get routes {
    return {
      // LOGIN
      login: (context) => const LoginPage(),

      // ADMIN
     

      dataBarang: (context) => const DataBarangAdmin(),

      

      barangKeluarAdmin: (context) =>
          const BarangKeluarAdmin(),

      tambahBarang: (context) {
        final arguments =
            ModalRoute.of(context)?.settings.arguments;

        List<String> daftarKategori;

        if (arguments is List) {
          daftarKategori = arguments
              .map((item) => item.toString())
              .toList();
        } else {
          daftarKategori = [
            'Alat Dapur',
            'Bahan Makanan',
            'Perlengkapan Sajian',
            'Kebersihan',
          ];
        }

        return TambahBarangAdmin(
          daftarKategori: daftarKategori,
        );
      },

      // PENGELOLA
      stokPengelola: (context) =>
          const StokPengelola(),

      barangMasuk: (context) =>
          const BarangMasuk(),

      barangKeluar: (context) =>
          const BarangKeluar(),

      perluDibeli: (context) =>
          const PerluDibeliPengelola(),

      // PEMILIK
      dashboardPemilik: (context) =>
          const DashboardPemilik(),

      perluDibeliPemilik: (context) =>
          const PerluDibeliPemilik(),

      stokBarangPemilik: (context) =>
          const StokBarangPemilik(),

      permintaanPemilik: (context) =>
          const PermintaanPemilik(),

      daftarPenggunaPemilik: (context) =>
          const DaftarPenggunaPemilik(),

      laporanPemilik: (context) =>
          const LaporanPemilik(),
    };
  }
}