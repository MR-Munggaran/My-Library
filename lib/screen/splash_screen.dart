import 'package:flutter/material.dart';
import 'package:library_mobile/provider/book_provider.dart';
import 'package:provider/provider.dart';
import 'nav_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _initApp();
  }

  Future<void> _initApp() async {
    final bookProvider = Provider.of<BookProvider>(context, listen: false);

    try {
      // ✅ fetch data buku selama splash
      await bookProvider.fetchBooks();
    } catch (e) {
      debugPrint("Gagal memuat buku: $e");
    }

    if (!mounted) return;

    // ✅ pindah ke NavScreen setelah data siap
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const NavScreen(),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 800),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: Image.asset(
        'assets/images/Logo.png',
        fit: BoxFit
            .fill, // Perubahan di sini: mengisi sepenuhnya tanpa mempertahankan rasio aspek
        width: MediaQuery.of(
          context,
        ).size.width, // Memastikan lebar mengisi layar
        height: MediaQuery.of(
          context,
        ).size.height, // Memastikan tinggi mengisi layar
      ),
    );
  }
}
