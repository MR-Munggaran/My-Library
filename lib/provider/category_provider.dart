import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:library_mobile/model/category.dart';

class CategoryProvider with ChangeNotifier {
  final CollectionReference _ref = FirebaseFirestore.instance.collection(
    'categories',
  );

  List<Category> _categories = [];
  List<Category> get categories => _categories;

  Future<void> fetchCategories() async {
    final snapshot = await _ref.get();
    _categories = snapshot.docs
        .map(
          (doc) => Category.fromMap(doc.id, doc.data() as Map<String, dynamic>),
        )
        .toList();
    notifyListeners();
  }

  Future<void> addCategory(Category category) async {
    await _ref.add(category.toMap());
    await fetchCategories();
  }

  Future<void> updateCategory(Category category) async {
    await _ref.doc(category.id).update(category.toMap());
    await fetchCategories();
  }

  Future<void> deleteCategory(String id) async {
    await _ref.doc(id).delete();
    await fetchCategories();
  }
}
