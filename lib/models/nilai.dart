class Nilai {
  final String id;
  final String siswaId;
  final String guruId;
  final String mapel;
  final String semester; // ✅ BARU: Penanda waktu (cth: "Ganjil 2024")
  final double tugas;
  final double uts;
  final double uas;
  final double nilaiAkhir;
  final String predikat;

  Nilai({
    required this.id,
    required this.siswaId,
    required this.guruId,
    required this.mapel,
    required this.semester, // ✅ Wajib diisi
    required this.tugas,
    required this.uts,
    required this.uas,
    required this.nilaiAkhir,
    required this.predikat,
  });

  static double hitungAkhir(double tugas, double uts, double uas) {
    return (tugas * 0.3) + (uts * 0.3) + (uas * 0.4);
  }

  static String konversiPredikat(double nilaiAkhir) {
    if (nilaiAkhir >= 85) return 'A';
    if (nilaiAkhir >= 75) return 'B';
    if (nilaiAkhir >= 65) return 'C';
    return 'D';
  }

  factory Nilai.fromMap(String id, Map<String, dynamic> data) {
    return Nilai(
      id: id,
      siswaId: data['siswaId'] ?? '',
      guruId: data['guruId'] ?? '',
      mapel: data['mapel'] ?? '',
      semester: data['semester'] ?? 'Ganjil 2024', // ✅ Default jika null
      tugas: (data['tugas'] ?? 0).toDouble(),
      uts: (data['uts'] ?? 0).toDouble(),
      uas: (data['uas'] ?? 0).toDouble(),
      nilaiAkhir: (data['nilaiAkhir'] ?? 0).toDouble(),
      predikat: data['predikat'] ?? '-',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'siswaId': siswaId,
      'guruId': guruId,
      'mapel': mapel,
      'semester': semester, // ✅ Simpan ke DB
      'tugas': tugas,
      'uts': uts,
      'uas': uas,
      'nilaiAkhir': nilaiAkhir,
      'predikat': predikat,
    };
  }
}
