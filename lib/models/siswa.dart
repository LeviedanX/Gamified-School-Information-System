class Siswa {
  final String id;
  final String nis;
  final String nama;
  final String kelas;
  final String jurusan;

  Siswa({
    required this.id,
    required this.nis,
    required this.nama,
    required this.kelas,
    required this.jurusan,
  });

  // Konversi dari Dokumen Firestore ke Object Dart
  factory Siswa.fromMap(String id, Map<String, dynamic> data) {
    return Siswa(
      id: id,
      nis: data['nis'] ?? '',
      nama: data['nama'] ?? '',
      kelas: data['kelas'] ?? '',
      jurusan: data['jurusan'] ?? '',
    );
  }

  // Konversi dari Object Dart ke Map untuk disimpan ke Firestore
  Map<String, dynamic> toMap() {
    return {'nis': nis, 'nama': nama, 'kelas': kelas, 'jurusan': jurusan};
  }
}
