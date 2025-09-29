import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:library_mobile/model/book.dart';
import 'package:library_mobile/provider/book_provider.dart';
import 'package:provider/provider.dart';

class BookFormScreen extends StatefulWidget {
  final Book? book;
  const BookFormScreen({super.key, this.book});

  @override
  State<BookFormScreen> createState() => _BookFormScreenState();
}

class _BookFormScreenState extends State<BookFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late String judul, penerbit, statusBaca, idKategori, idPenulis, position;
  late int tahunTerbit;

  @override
  void initState() {
    super.initState();
    judul = widget.book?.judul ?? '';
    penerbit = widget.book?.penerbit ?? '';
    statusBaca = widget.book?.statusBaca ?? '';
    tahunTerbit = widget.book?.tahunTerbit ?? 0;
    idKategori = widget.book?.idKategori ?? '';
    idPenulis = widget.book?.idPenulis ?? '';
    position = widget.book?.position ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final bookProvider = Provider.of<BookProvider>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.book == null ? "➕ Tambah Buku" : "✏️ Edit Buku"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Judul
              TextFormField(
                initialValue: judul,
                // 'const' dihapus dari InputDecoration
                decoration: const InputDecoration(
                  labelText: "Judul",
                  prefixIcon: Icon(Icons.book_outlined),
                ),
                onSaved: (v) => judul = v!,
                validator: (v) =>
                    v == null || v.isEmpty ? "Judul wajib diisi" : null,
              ),

              const SizedBox(height: 16),

              // Penerbit
              TextFormField(
                initialValue: penerbit,
                decoration: const InputDecoration(
                  labelText: "Penerbit",
                  prefixIcon: Icon(Icons.business_outlined),
                ),
                onSaved: (v) => penerbit = v!,
                validator: (v) =>
                    v == null || v.isEmpty ? "Penerbit wajib diisi" : null,
              ),

              const SizedBox(height: 16),

              // Status Baca
              TextFormField(
                initialValue: statusBaca,
                decoration: const InputDecoration(
                  labelText: "Status Baca",
                  prefixIcon: Icon(Icons.check_circle_outline),
                ),
                onSaved: (v) => statusBaca = v!,
                validator: (v) =>
                    v == null || v.isEmpty ? "Status wajib diisi" : null,
              ),

              const SizedBox(height: 16),

              // Tahun Terbit
              TextFormField(
                initialValue: tahunTerbit == 0 ? '' : tahunTerbit.toString(),
                decoration: const InputDecoration(
                  labelText: "Tahun Terbit",
                  prefixIcon: Icon(Icons.date_range_outlined),
                ),
                keyboardType: TextInputType.number,
                onSaved: (v) => tahunTerbit = int.tryParse(v!) ?? 0,
                validator: (v) => (v == null || v.isEmpty)
                    ? "Tahun terbit wajib diisi"
                    : null,
              ),

              const SizedBox(height: 16),

              // Posisi Buku
              TextFormField(
                initialValue: position,
                decoration: const InputDecoration(
                  labelText: "Posisi Buku (Contoh: Lemari A, Rak 2)",
                  // Ikon diganti dengan yang valid
                  prefixIcon: Icon(Icons.inventory_2_outlined),
                ),
                onSaved: (v) => position = v!,
                validator: (v) =>
                    v == null || v.isEmpty ? "Posisi buku wajib diisi" : null,
              ),

              const SizedBox(height: 20),

              // Dropdown Kategori
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('categories')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  var items = snapshot.data!.docs;
                  return DropdownButtonFormField<String>(
                    value: items.any((doc) => doc.id == idKategori)
                        ? idKategori
                        : null,
                    decoration: const InputDecoration(
                      labelText: "Kategori",
                      prefixIcon: Icon(Icons.category_outlined),
                    ),
                    items: items.map((doc) {
                      return DropdownMenuItem<String>(
                        value: doc.id,
                        child: Text(doc['nama_kategori']),
                      );
                    }).toList(),
                    onChanged: (value) => setState(() => idKategori = value!),
                    validator: (value) => value == null || value.isEmpty
                        ? "Pilih kategori"
                        : null,
                  );
                },
              ),

              const SizedBox(height: 20),

              // Dropdown Penulis
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('authors')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  var items = snapshot.data!.docs;
                  return DropdownButtonFormField<String>(
                    value: items.any((doc) => doc.id == idPenulis)
                        ? idPenulis
                        : null,
                    decoration: const InputDecoration(
                      labelText: "Penulis",
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    items: items.map((doc) {
                      return DropdownMenuItem<String>(
                        value: doc.id,
                        child: Text(doc['nama_penulis']),
                      );
                    }).toList(),
                    onChanged: (value) => setState(() => idPenulis = value!),
                    validator: (value) =>
                        value == null || value.isEmpty ? "Pilih penulis" : null,
                  );
                },
              ),

              const SizedBox(height: 30),

              // Tombol Simpan
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.save),
                  label: const Text("Simpan"),
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      _formKey.currentState!.save();
                      if (widget.book == null) {
                        bookProvider.addBook(
                          Book(
                            id: '',
                            judul: judul,
                            penerbit: penerbit,
                            statusBaca: statusBaca,
                            tahunTerbit: tahunTerbit,
                            idKategori: idKategori,
                            idPenulis: idPenulis,
                            position: position,
                          ),
                        );
                      } else {
                        bookProvider.updateBook(
                          Book(
                            id: widget.book!.id,
                            judul: judul,
                            penerbit: penerbit,
                            statusBaca: statusBaca,
                            tahunTerbit: tahunTerbit,
                            idKategori: idKategori,
                            idPenulis: idPenulis,
                            position: position,
                          ),
                        );
                      }
                      Navigator.pop(context);
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
