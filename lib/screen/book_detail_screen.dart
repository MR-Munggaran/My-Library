import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:library_mobile/model/book.dart';
import 'package:library_mobile/provider/book_provider.dart';
import 'package:library_mobile/screen/book_form_screen.dart';
import 'package:provider/provider.dart';

class BookDetailScreen extends StatelessWidget {
  final Book book;

  const BookDetailScreen({super.key, required this.book});

  Future<String> getKategoriName(String kategoriId) async {
    if (kategoriId.isEmpty) return "Tanpa Kategori";
    final doc = await FirebaseFirestore.instance
        .collection('categories')
        .doc(kategoriId)
        .get();
    return doc.data()?['nama_kategori'] ?? "Tanpa Kategori";
  }

  Future<String> getPenulisName(String penulisId) async {
    if (penulisId.isEmpty) return "Tanpa Penulis";
    final doc = await FirebaseFirestore.instance
        .collection('authors')
        .doc(penulisId)
        .get();
    return doc.data()?['nama_penulis'] ?? "Tanpa Penulis";
  }

  Widget buildInfoTile({
    required String title,
    required String value,
    IconData? icon,
  }) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        leading: Icon(icon ?? Icons.info_outline, color: Colors.blueAccent),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(value),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bookProvider = Provider.of<BookProvider>(context, listen: false);

    return Scaffold(
      appBar: AppBar(title: Text(book.judul), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // 🔹 Penulis
            FutureBuilder<String>(
              future: getPenulisName(book.idPenulis),
              builder: (context, snapshot) {
                final value =
                    snapshot.connectionState == ConnectionState.waiting
                    ? "Memuat..."
                    : (snapshot.data ?? "Tanpa Penulis");
                return buildInfoTile(
                  title: "Penulis",
                  value: value,
                  icon: Icons.person,
                );
              },
            ),

            // 🔹 Kategori
            FutureBuilder<String>(
              future: getKategoriName(book.idKategori),
              builder: (context, snapshot) {
                final value =
                    snapshot.connectionState == ConnectionState.waiting
                    ? "Memuat..."
                    : (snapshot.data ?? "Tanpa Kategori");
                return buildInfoTile(
                  title: "Kategori",
                  value: value,
                  icon: Icons.category,
                );
              },
            ),

            // 🔹 Info lainnya
            buildInfoTile(
              title: "Penerbit",
              value: book.penerbit,
              icon: Icons.business,
            ),
            buildInfoTile(
              title: "Tahun Terbit",
              value: book.tahunTerbit.toString(),
              icon: Icons.date_range,
            ),
            buildInfoTile(
              title: "Status Baca",
              value: book.statusBaca,
              icon: Icons.bookmark,
            ),

            const SizedBox(height: 30),

            // 🔹 Tombol aksi
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BookFormScreen(book: book),
                        ),
                      );
                    },
                    icon: const Icon(Icons.edit),
                    label: const Text("Edit"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amberAccent,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      bookProvider.deleteBook(book.id);
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.delete),
                    label: const Text("Hapus"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
