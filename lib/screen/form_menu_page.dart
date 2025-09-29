import 'package:flutter/material.dart';
import 'package:library_mobile/screen/author_form_screen.dart';
import 'package:library_mobile/screen/book_form_screen.dart';
import 'package:library_mobile/screen/category_form_screen.dart';

class FormMenuPage extends StatelessWidget {
  const FormMenuPage({super.key});

  void navigateWithAnimation(BuildContext context, Widget page) {
    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (_, animation, secondaryAnimation) => page,
        transitionsBuilder: (_, animation, __, child) {
          // Gabungan fade + slide
          final fade = Tween<double>(begin: 0, end: 1).animate(animation);
          final slide = Tween<Offset>(
            begin: const Offset(0.1, 0.1), // geser sedikit dari kanan bawah
            end: Offset.zero,
          ).animate(animation);

          return FadeTransition(
            opacity: fade,
            child: SlideTransition(position: slide, child: child),
          );
        },
      ),
    );
  }

  Widget buildMenuCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 2,
        child: Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            // ignore: deprecated_member_use
            color: color.withOpacity(0.1),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 40, color: color),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Tambah Data",
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: colorScheme.onPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: colorScheme.primary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Center(
          child: GridView.count(
            crossAxisCount: 2,
            mainAxisSpacing: 20,
            crossAxisSpacing: 20,
            shrinkWrap: true,
            children: [
              buildMenuCard(
                context: context,
                icon: Icons.book,
                title: "Tambah Buku",
                color: colorScheme.primary,
                onTap: () =>
                    navigateWithAnimation(context, const BookFormScreen()),
              ),
              buildMenuCard(
                context: context,
                icon: Icons.person,
                title: "Tambah Author",
                color: colorScheme.secondary,
                onTap: () =>
                    navigateWithAnimation(context, const AuthorFormScreen()),
              ),
              buildMenuCard(
                context: context,
                icon: Icons.category,
                title: "Tambah Category",
                color: colorScheme.tertiary,
                onTap: () =>
                    navigateWithAnimation(context, const CategoryFormScreen()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
