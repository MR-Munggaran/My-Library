import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:library_mobile/model/book.dart';

class BookProvider with ChangeNotifier {
  final CollectionReference _bookRef = FirebaseFirestore.instance.collection(
    'books',
  );

  final List<Book> _books = [];
  List<Book> get books => _books;

  DocumentSnapshot? _lastDoc;
  bool _hasMore = true;
  bool _isFetching = false;

  Future<void> fetchBooks({int limit = 10, bool reset = false}) async {
    if (_isFetching || (!_hasMore && !reset)) return;

    _isFetching = true;

    try {
      if (reset) {
        _books.clear();
        _lastDoc = null;
        _hasMore = true;
      }

      Query query = _bookRef.orderBy('judul').limit(limit);
      if (_lastDoc != null) query = query.startAfterDocument(_lastDoc!);

      final snapshot = await query.get();

      if (snapshot.docs.isNotEmpty) {
        _lastDoc = snapshot.docs.last;
        _books.addAll(
          snapshot.docs
              .map(
                (doc) =>
                    Book.fromMap(doc.data() as Map<String, dynamic>, doc.id),
              )
              .toList(),
        );

        if (snapshot.docs.length < limit) _hasMore = false;
      } else {
        _hasMore = false;
      }
    } catch (e) {
      // ignore: avoid_print
      print("Error fetchBooks: $e");
    }

    _isFetching = false;
    notifyListeners();
  }

  Future<void> addBook(Book book) async {
    await _bookRef.add(book.toMap());
    await fetchBooks(reset: true);
  }

  Future<void> updateBook(Book book) async {
    await _bookRef.doc(book.id).update(book.toMap());
    final index = _books.indexWhere((b) => b.id == book.id);
    if (index != -1) {
      _books[index] = book;
      notifyListeners();
    }
  }

  Future<void> deleteBook(String id) async {
    await _bookRef.doc(id).delete();
    _books.removeWhere((b) => b.id == id);
    notifyListeners();
  }

  bool get hasMore => _hasMore;
  bool get isFetching => _isFetching;
  int get totalBooks => _books.length;
}
