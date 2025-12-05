class Guru {
  final String id;
  final String nip;
  final String nama;
  final String mataPelajaran;

  Guru({
    required this.id,
    required this.nip,
    required this.nama,
    required this.mataPelajaran,
  });

  factory Guru.fromMap(String id, Map<String, dynamic> data) {
    return Guru(
      id: id,
      nip: data['nip'] ?? '',
      nama: data['nama'] ?? '',
      mataPelajaran: data['mataPelajaran'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {'nip': nip, 'nama': nama, 'mataPelajaran': mataPelajaran};
  }
}
