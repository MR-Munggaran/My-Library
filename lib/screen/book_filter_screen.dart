import 'package:flutter/material.dart';
import 'package:library_mobile/model/book.dart';
import 'package:library_mobile/provider/book_provider.dart';
import 'package:library_mobile/screen/book_detail_screen.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class BookFilterScreen extends StatefulWidget {
  const BookFilterScreen({super.key});

  @override
  State<BookFilterScreen> createState() => _BookFilterScreenState();
}

class _BookFilterScreenState extends State<BookFilterScreen> {
  String searchText = "";
  String? selectedCategory;
  String? selectedAuthor;

  List<Map<String, dynamic>> categories = [];
  List<Map<String, dynamic>> authors = [];

  @override
  void initState() {
    super.initState();
    loadFilters();
    context.read<BookProvider>().fetchBooks();
  }

  Future<void> loadFilters() async {
    final categorySnap = await FirebaseFirestore.instance
        .collection('categories')
        .get();
    final authorSnap = await FirebaseFirestore.instance
        .collection('authors')
        .get();

    setState(() {
      categories = categorySnap.docs
          .map(
            (e) => {'id': e.id, 'name': e['nama_kategori'] ?? 'Tanpa Kategori'},
          )
          .toList();
      authors = authorSnap.docs
          .map(
            (e) => {'id': e.id, 'name': e['nama_penulis'] ?? 'Tanpa Penulis'},
          )
          .toList();
    });
  }

  List<Book> applyFilter(List<Book> books) {
    return books.where((book) {
      final matchTitle = book.judul.toLowerCase().contains(
        searchText.toLowerCase(),
      );
      final matchCategory =
          selectedCategory == null || book.idKategori == selectedCategory;
      final matchAuthor =
          selectedAuthor == null || book.idPenulis == selectedAuthor;
      return matchTitle && matchCategory && matchAuthor;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BookProvider>();
    final results = applyFilter(provider.books);

    return Scaffold(
      appBar: AppBar(title: const Text("🔍 Filter Buku")),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            TextField(
              decoration: const InputDecoration(
                labelText: "Cari Judul...",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() => searchText = v),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String?>(
              initialValue: selectedCategory,
              decoration: const InputDecoration(
                labelText: "Pilih Kategori",
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem(
                  value: null,
                  child: Text("Semua Kategori"),
                ),
                ...categories.map(
                  (e) =>
                      DropdownMenuItem(value: e['id'], child: Text(e['name'])),
                ),
              ],
              onChanged: (v) => setState(() => selectedCategory = v),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String?>(
              initialValue: selectedAuthor,
              decoration: const InputDecoration(
                labelText: "Pilih Penulis",
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem(
                  value: null,
                  child: Text("Semua Penulis"),
                ),
                ...authors.map(
                  (e) =>
                      DropdownMenuItem(value: e['id'], child: Text(e['name'])),
                ),
              ],
              onChanged: (v) => setState(() => selectedAuthor = v),
            ),
            const SizedBox(height: 15),
            Expanded(
              child: provider.books.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : results.isEmpty
                  ? const Center(child: Text("Tidak ada hasil"))
                  : ListView.separated(
                      itemCount: results.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, i) {
                        final book = results[i];
                        return ListTile(
                          tileColor: Colors.grey.shade200,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          title: Text(book.judul),
                          subtitle: Text(
                            "Penulis ID: ${book.idPenulis}",
                          ), // bisa tambahkan future untuk nama
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => BookDetailScreen(book: book),
                              ),
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
