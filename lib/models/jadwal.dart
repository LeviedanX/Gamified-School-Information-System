class Jadwal {
  final String id;
  final String hari; // Senin, Selasa, dst
  final String jam; // 07:00 - 08:30
  final String mataPelajaran;
  final String kelas; // X IPA 1
  final String guruId; // Relasi ke tabel Guru
  final String namaGuru; // Disimpan biar gampang nampilinnya

  Jadwal({
    required this.id,
    required this.hari,
    required this.jam,
    required this.mataPelajaran,
    required this.kelas,
    required this.guruId,
    required this.namaGuru,
  });

  factory Jadwal.fromMap(String id, Map<String, dynamic> data) {
    return Jadwal(
      id: id,
      hari: data['hari'] ?? '',
      jam: data['jam'] ?? '',
      mataPelajaran: data['mataPelajaran'] ?? '',
      kelas: data['kelas'] ?? '',
      guruId: data['guruId'] ?? '',
      namaGuru: data['namaGuru'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'hari': hari,
      'jam': jam,
      'mataPelajaran': mataPelajaran,
      'kelas': kelas,
      'guruId': guruId,
      'namaGuru': namaGuru,
    };
  }
}
