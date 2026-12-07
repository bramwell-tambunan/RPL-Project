
import 'package:flutter/material.dart';
import '../config/app_routes.dart';
import '../services/auth_service.dart';
import '../services/barang_service.dart';

const Color coklatLogin = Color(0xFF592301);
const Color peachLogin = Color(0xFFFFD6B4);
const Color garisLogin = Color(0xFFE5C3A8);
const Color teksLogin = Color(0xFF35251B);
const Color teksSekunderLogin = Color(0xFF87624B);

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  final usernameFocus = FocusNode();
  final passwordFocus = FocusNode();

  bool sembunyikanPassword = true;
  bool sedangLogin = false;

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    usernameFocus.dispose();
    passwordFocus.dispose();
    super.dispose();
  }

  // =========================================
  // PROSES LOGIN OTOMATIS BERDASARKAN AKUN
  // =========================================

  Future<void> login() async {
    if (sedangLogin) return;

    final username =
        usernameController.text.trim().toLowerCase();
    final password = passwordController.text;

    FocusScope.of(context).unfocus();

    if (username.isEmpty || password.isEmpty) {
      tampilkanPesan(
        'Username dan password wajib diisi!',
      );
      return;
    }

    setState(() {
      sedangLogin = true;
    });

    try {
      final user = await AuthService.login(username, password);
      await BarangService.fetchAll(force: true);

      if (!mounted) return;

      final role = user.role.toLowerCase();
      String? routeTujuan;
      if (role.contains('admin')) {
        routeTujuan = AppRoutes.dataBarang;
      } else if (role.contains('pengelola') || role.contains('gudang')) {
        routeTujuan = AppRoutes.stokPengelola;
      } else if (role.contains('pemilik')) {
        routeTujuan = AppRoutes.dashboardPemilik;
      }

      if (routeTujuan == null) {
        tampilkanPesan('Peran akun "${user.role}" belum dikenali.');
        setState(() {
          sedangLogin = false;
        });
        return;
      }

      Navigator.pushReplacementNamed(
        context,
        routeTujuan,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        sedangLogin = false;
      });
      tampilkanPesan(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  // =========================================
  // NOTIFIKASI
  // =========================================

  void tampilkanPesan(String pesan) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(pesan),
          backgroundColor: coklatLogin,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  // =========================================
  // INPUT LOGIN
  // =========================================

  Widget inputLogin({
    required String label,
    required String hint,
    required TextEditingController controller,
    required FocusNode focusNode,
    required TextInputAction action,
    bool password = false,
    VoidCallback? onSubmitted,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: teksLogin,
          ),
        ),

        const SizedBox(height: 8),

        TextField(
          controller: controller,
          focusNode: focusNode,
          enabled: true,
          readOnly: false,
          maxLines: 1,
          obscureText: password && sembunyikanPassword,
          autocorrect: false,
          enableSuggestions: !password,
          keyboardType: TextInputType.text,
          textInputAction: action,
          onSubmitted: (_) => onSubmitted?.call(),
          style: const TextStyle(
            fontSize: 14,
            color: teksLogin,
          ),
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: Colors.white,
            hintStyle: const TextStyle(
              fontSize: 13,
              color: Colors.grey,
            ),
            contentPadding:
                const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 15,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: garisLogin,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: garisLogin,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: coklatLogin,
                width: 1.5,
              ),
            ),
            suffixIcon: password
                ? IconButton(
                    tooltip: sembunyikanPassword
                        ? 'Tampilkan password'
                        : 'Sembunyikan password',
                    onPressed: () {
                      setState(() {
                        sembunyikanPassword =
                            !sembunyikanPassword;
                      });
                    },
                    icon: Icon(
                      sembunyikanPassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: coklatLogin,
                      size: 20,
                    ),
                  )
                : null,
          ),
        ),
      ],
    );
  }

  // =========================================
  // TOMBOL LOGIN
  // =========================================

  Widget tombolLogin() {
    return SizedBox(
      width: double.infinity,
      height: 49,
      child: ElevatedButton(
        onPressed: sedangLogin ? null : login,
        style: ElevatedButton.styleFrom(
          backgroundColor: coklatLogin,
          foregroundColor: Colors.white,
          disabledBackgroundColor: Colors.grey.shade300,
          elevation: 0,
          side: const BorderSide(
            color: coklatLogin,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: sedangLogin
            ? const SizedBox(
                width: 19,
                height: 19,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Text(
                'LOGIN',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
      ),
    );
  }

  // =========================================
  // FORM LOGIN
  // =========================================

  Widget formLogin({
    required double padding,
    required bool tablet,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double lebarForm =
            constraints.maxWidth > 430
                ? 430.0
                : constraints.maxWidth;

        return SingleChildScrollView(
          keyboardDismissBehavior:
              ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.symmetric(
            horizontal: padding,
            vertical: 24,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight > 48
                  ? constraints.maxHeight - 48
                  : 0,
            ),
            child: Center(
              child: SizedBox(
                width: lebarForm,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      'LOGIN',
                      style: TextStyle(
                        fontSize: tablet ? 30 : 27,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF20150F),
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Silakan masuk untuk melanjutkan.',
                      style: TextStyle(
                        fontSize: 13,
                        color: teksSekunderLogin,
                      ),
                    ),

                    const SizedBox(height: 30),

                    // USERNAME
                    inputLogin(
                      label: 'Username',
                      hint: 'Masukkan Username',
                      controller: usernameController,
                      focusNode: usernameFocus,
                      action: TextInputAction.next,
                      onSubmitted: () {
                        passwordFocus.requestFocus();
                      },
                    ),

                    const SizedBox(height: 20),

                    // PASSWORD
                    inputLogin(
                      label: 'Password',
                      hint: 'Masukkan Password',
                      controller: passwordController,
                      focusNode: passwordFocus,
                      password: true,
                      action: TextInputAction.done,
                      onSubmitted: login,
                    ),

                    const SizedBox(height: 27),

                    // SATU TOMBOL LOGIN
                    tombolLogin(),

                    const SizedBox(height: 22),

                    const Center(
                      child: Text(
                        'THE DEWIS • Sistem Informasi Persediaan Barang',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 10,
                          color: teksSekunderLogin,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // =========================================
  // TAMPILAN UTAMA
  // =========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: peachLogin,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final lebar = constraints.maxWidth;

            // TAMPILAN MOBILE
            if (lebar < 600) {
              return Container(
                color: peachLogin,
                width: double.infinity,
                height: double.infinity,
                child: formLogin(
                  padding: 24,
                  tablet: false,
                ),
              );
            }

            // TAMPILAN TABLET DAN DESKTOP
            final tablet = lebar < 1100;

            final lebarBranding =
                lebar * (tablet ? 0.36 : 0.40);

            return Row(
              crossAxisAlignment:
                  CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: lebarBranding,
                  child: BrandingPanel(
                    tablet: tablet,
                  ),
                ),

                Expanded(
                  child: Container(
                    color: peachLogin,
                    child: formLogin(
                      padding: tablet ? 24 : 60,
                      tablet: tablet,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// =========================================
// PANEL BRANDING
// =========================================

class BrandingPanel extends StatelessWidget {
  final bool tablet;

  const BrandingPanel({
    super.key,
    required this.tablet,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: coklatLogin,
      padding: EdgeInsets.all(
        tablet ? 24 : 45,
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        mainAxisAlignment:
            MainAxisAlignment.end,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              'THE\nDEWIS',
              style: TextStyle(
                color: Colors.white,
                fontSize: tablet ? 40 : 58,
                height: 1.1,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
          ),

          const SizedBox(height: 15),

          const Text(
            'Sistem informasi persediaan barang.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: 10),

          Container(
            width: 55,
            height: 4,
            decoration: BoxDecoration(
              color: peachLogin,
              borderRadius:
                  BorderRadius.circular(5),
            ),
          ),
        ],
      ),
    );
  }
}
