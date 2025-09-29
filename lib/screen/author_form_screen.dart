import 'package:flutter/material.dart';
import 'package:library_mobile/model/author.dart';
import 'package:library_mobile/provider/author_provider.dart';
import 'package:provider/provider.dart';

class AuthorFormScreen extends StatefulWidget {
  final Author? author;
  const AuthorFormScreen({super.key, this.author});

  @override
  State<AuthorFormScreen> createState() => _AuthorFormScreenState();
}

class _AuthorFormScreenState extends State<AuthorFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _namaController;
  late TextEditingController _bioController;
  late TextEditingController _negaraController;

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController(
      text: widget.author?.namaPenulis ?? "",
    );
    _bioController = TextEditingController(
      text: widget.author?.bioSingkat ?? "",
    );
    _negaraController = TextEditingController(
      text: widget.author?.negaraAsal ?? "",
    );
  }

  @override
  void dispose() {
    _namaController.dispose();
    _bioController.dispose();
    _negaraController.dispose();
    super.dispose();
  }

  Future<void> _saveForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final authorProvider = Provider.of<AuthorProvider>(context, listen: false);

    final newAuthor = Author(
      id: widget.author?.id ?? "",
      namaPenulis: _namaController.text.trim(),
      bioSingkat: _bioController.text.trim(),
      negaraAsal: _negaraController.text.trim(),
    );

    if (widget.author == null) {
      await authorProvider.addAuthor(newAuthor);
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Penulis berhasil ditambahkan")),
      );
    } else {
      await authorProvider.updateAuthor(newAuthor);
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Penulis berhasil diperbarui")),
      );
    }

    if (mounted) {
      setState(() => _isSaving = false);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.author == null ? "Tambah Author" : "Edit Author",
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
              TextFormField(
                controller: _namaController,
                decoration: const InputDecoration(labelText: "Nama Penulis"),
                validator: (v) =>
                    v == null || v.isEmpty ? "Nama wajib diisi" : null,
              ),
              TextFormField(
                controller: _bioController,
                decoration: const InputDecoration(labelText: "Bio Singkat"),
              ),
              TextFormField(
                controller: _negaraController,
                decoration: const InputDecoration(labelText: "Negara Asal"),
              ),
              const SizedBox(height: 20),
              _isSaving
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                      onPressed: _saveForm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colorScheme.onPrimary,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        "Simpan",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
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
