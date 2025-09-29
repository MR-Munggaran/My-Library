class Book {
  String id;
  String judul;
  String penerbit;
  String statusBaca;
  int tahunTerbit;
  String idPenulis;
  String idKategori;
  String position;

  Book({
    required this.id,
    required this.judul,
    required this.penerbit,
    required this.statusBaca,
    required this.tahunTerbit,
    required this.idPenulis,
    required this.idKategori,
    required this.position,
  });

  factory Book.fromMap(Map<String, dynamic> data, String id) {
    return Book(
      id: id,
      judul: data['judul'] ?? '',
      penerbit: data['penerbit'] ?? '',
      statusBaca: data['status_baca'] ?? '',
      tahunTerbit: data['tahun_terbit'] ?? 0,
      idPenulis: data['id_penulis'] ?? '',
      idKategori: data['id_kategori'] ?? '',
      position: data['position'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'judul': judul,
      'penerbit': penerbit,
      'status_baca': statusBaca,
      'tahun_terbit': tahunTerbit,
      'id_penulis': idPenulis,
      'id_kategori': idKategori,
      'position': position,
    };
  }
}
