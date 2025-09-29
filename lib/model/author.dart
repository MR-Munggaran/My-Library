class Author {
  String id;
  String namaPenulis;
  String bioSingkat;
  String negaraAsal;

  Author({
    required this.id,
    required this.namaPenulis,
    required this.bioSingkat,
    required this.negaraAsal,
  });

  Map<String, dynamic> toMap() {
    return {
      'nama_penulis': namaPenulis,
      'bio_singkat': bioSingkat,
      'negara_asal': negaraAsal,
    };
  }

  factory Author.fromMap(String id, Map<String, dynamic> data) {
    return Author(
      id: id,
      namaPenulis: data['nama_penulis'] ?? '',
      bioSingkat: data['bio_singkat'] ?? '',
      negaraAsal: data['negara_asal'] ?? '',
    );
  }
}
