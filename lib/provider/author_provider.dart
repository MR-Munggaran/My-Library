import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:library_mobile/model/author.dart';

class AuthorProvider with ChangeNotifier {
  final CollectionReference _ref = FirebaseFirestore.instance.collection(
    'authors',
  );

  List<Author> _authors = [];
  List<Author> get authors => _authors;

  Future<void> fetchAuthors() async {
    final snapshot = await _ref.get();
    _authors = snapshot.docs
        .map(
          (doc) => Author.fromMap(doc.id, doc.data() as Map<String, dynamic>),
        )
        .toList();
    notifyListeners();
  }

  Future<void> addAuthor(Author author) async {
    await _ref.add(author.toMap());
    await fetchAuthors();
  }

  Future<void> updateAuthor(Author author) async {
    await _ref.doc(author.id).update(author.toMap());
    await fetchAuthors();
  }

  Future<void> deleteAuthor(String id) async {
    await _ref.doc(id).delete();
    await fetchAuthors();
  }
}
