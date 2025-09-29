import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:library_mobile/provider/book_provider.dart';
import 'package:library_mobile/screen/book_detail_screen.dart';
import 'package:library_mobile/screen/book_filter_screen.dart';
import 'package:provider/provider.dart';

class BookListScreen extends StatefulWidget {
  const BookListScreen({super.key});

  @override
  State<BookListScreen> createState() => _BookListScreenState();
}

class _BookListScreenState extends State<BookListScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    // Load pertama (ditunda supaya tidak bentrok dengan build)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BookProvider>().fetchBooks(reset: true);
    });

    // Setup infinite scroll
    _scrollController.addListener(() {
      final provider = context.read<BookProvider>();
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 200 &&
          !provider.isFetching &&
          provider.hasMore) {
        provider.fetchBooks();
      }
    });
  }

  Future<String> getPenulisName(String penulisId) async {
    if (penulisId.isEmpty) return "Tanpa Penulis";
    final doc = await FirebaseFirestore.instance
        .collection('authors')
        .doc(penulisId)
        .get();
    return doc.data()?['nama_penulis'] ?? "Tanpa Penulis";
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BookProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text("📚 Daftar Buku"),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const BookFilterScreen()),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await provider.fetchBooks(reset: true);
        },
        child: provider.books.isEmpty && provider.isFetching
            ? const Center(child: CircularProgressIndicator())
            : ListView.separated(
                controller: _scrollController,
                padding: const EdgeInsets.all(12),
                itemCount: provider.books.length + (provider.hasMore ? 1 : 0),
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (ctx, i) {
                  if (i == provider.books.length) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(12),
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }

                  final book = provider.books[i];

                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BookDetailScreen(book: book),
                        ),
                      );
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            blurRadius: 8,
                            spreadRadius: 1,
                            offset: const Offset(0, 3),
                            // ignore: deprecated_member_use
                            color: Colors.black.withOpacity(0.05),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: Theme.of(
                                context,
                              ).colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: Text(
                                book.judul.isNotEmpty
                                    ? book.judul[0].toUpperCase()
                                    : "?",
                                style: TextStyle(
                                  fontSize: 22,
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onPrimaryContainer,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  book.judul,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.person,
                                      size: 14,
                                      color: Colors.grey,
                                    ),
                                    const SizedBox(width: 4),
                                    FutureBuilder<String>(
                                      future: getPenulisName(book.idPenulis),
                                      builder: (_, snap) {
                                        final value =
                                            snap.connectionState ==
                                                ConnectionState.waiting
                                            ? "Memuat..."
                                            : (snap.data ?? "Tanpa Penulis");
                                        return Text(
                                          value,
                                          style: Theme.of(
                                            context,
                                          ).textTheme.bodySmall,
                                        );
                                      },
                                    ),
                                  ],
                                ),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.apartment,
                                      size: 14,
                                      color: Colors.grey,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      book.penerbit,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded, size: 22),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
