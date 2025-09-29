import 'package:flutter/material.dart';
import 'package:library_mobile/model/category.dart';
import 'package:library_mobile/provider/category_provider.dart';
import 'package:provider/provider.dart';

class CategoryFormScreen extends StatefulWidget {
  final Category? category;
  const CategoryFormScreen({super.key, this.category});

  @override
  State<CategoryFormScreen> createState() => _CategoryFormScreenState();
}

class _CategoryFormScreenState extends State<CategoryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late String namaKategori, deskripsi;

  @override
  void initState() {
    super.initState();
    namaKategori = widget.category?.namaKategori ?? '';
    deskripsi = widget.category?.deskripsi ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final categoryProvider = Provider.of<CategoryProvider>(
      context,
      listen: false,
    );

    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.category == null ? "Tambah Kategori" : "Edit Kategori",
          style: textTheme.titleLarge?.copyWith(
            color: colorScheme.onPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: colorScheme.primary,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Nama Kategori
              TextFormField(
                initialValue: namaKategori,
                decoration: InputDecoration(
                  labelText: "Nama Kategori",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (v) => (v == null || v.isEmpty)
                    ? "Nama kategori wajib diisi"
                    : null,
                onSaved: (v) => namaKategori = v!,
              ),
              const SizedBox(height: 16),

              // Deskripsi
              TextFormField(
                initialValue: deskripsi,
                decoration: InputDecoration(
                  labelText: "Deskripsi",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                maxLines: 3,
                onSaved: (v) => deskripsi = v ?? '',
              ),
              const SizedBox(height: 24),

              // Tombol Simpan
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      _formKey.currentState!.save();

                      if (widget.category == null) {
                        categoryProvider.addCategory(
                          Category(
                            id: '',
                            namaKategori: namaKategori,
                            deskripsi: deskripsi,
                          ),
                        );
                      } else {
                        categoryProvider.updateCategory(
                          Category(
                            id: widget.category!.id,
                            namaKategori: namaKategori,
                            deskripsi: deskripsi,
                          ),
                        );
                      }

                      Navigator.pop(context);
                    }
                  },
                  child: Text(
                    "Simpan",
                    style: textTheme.labelLarge?.copyWith(color: Colors.black),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
