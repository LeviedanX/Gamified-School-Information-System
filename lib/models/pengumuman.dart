import 'package:cloud_firestore/cloud_firestore.dart';

class Pengumuman {
  final String id;
  final String judul;
  final String isi;
  final DateTime tanggal;

  Pengumuman({
    required this.id,
    required this.judul,
    required this.isi,
    required this.tanggal,
  });

  factory Pengumuman.fromMap(String id, Map<String, dynamic> data) {
    return Pengumuman(
      id: id,
      judul: data['judul'] ?? '',
      isi: data['isi'] ?? '',
      tanggal: (data['tanggal'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {'judul': judul, 'isi': isi, 'tanggal': Timestamp.fromDate(tanggal)};
  }
}
