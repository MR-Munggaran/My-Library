class Category {
  String id;
  String namaKategori;
  String deskripsi;

  Category({
    required this.id,
    required this.namaKategori,
    required this.deskripsi,
  });

  Map<String, dynamic> toMap() {
    return {'nama_kategori': namaKategori, 'deskripsi': deskripsi};
  }

  factory Category.fromMap(String id, Map<String, dynamic> data) {
    return Category(
      id: id,
      namaKategori: data['nama_kategori'] ?? '',
      deskripsi: data['deskripsi'] ?? '',
    );
  }
}
