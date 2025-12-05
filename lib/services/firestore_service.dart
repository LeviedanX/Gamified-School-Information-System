import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/siswa.dart';
import '../models/guru.dart';
import '../models/jadwal.dart';
import '../models/nilai.dart';
import '../models/pengumuman.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ================== SISWA (ADMIN) ==================

  Stream<List<Siswa>> streamSiswa() {
    return _db.collection('siswa').orderBy('nama').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return Siswa.fromMap(doc.id, doc.data());
      }).toList();
    });
  }

  // ✅ WAJIB: Return String ID agar bisa dipakai Auth
  Future<String> addSiswa(Siswa siswa) async {
    DocumentReference docRef = await _db.collection('siswa').add(siswa.toMap());
    return docRef.id;
  }

  Future<void> updateSiswa(Siswa siswa) async {
    await _db.collection('siswa').doc(siswa.id).update(siswa.toMap());
  }

  Future<void> deleteSiswa(String id) async {
    await _db.collection('siswa').doc(id).delete();
  }

  // ================== GURU (ADMIN) ==================

  Stream<List<Guru>> streamGuru() {
    return _db.collection('guru').orderBy('nama').snapshots().map((snap) {
      return snap.docs.map((doc) => Guru.fromMap(doc.id, doc.data())).toList();
    });
  }

  // ✅ WAJIB: Return String ID agar bisa dipakai Auth
  Future<String> addGuru(Guru guru) async {
    DocumentReference docRef = await _db.collection('guru').add(guru.toMap());
    return docRef.id;
  }

  Future<void> updateGuru(Guru guru) async {
    await _db.collection('guru').doc(guru.id).update(guru.toMap());
  }

  Future<void> deleteGuru(String id) async {
    await _db.collection('guru').doc(id).delete();
  }

  // ================== JADWAL (ADMIN) ==================

  Stream<List<Jadwal>> streamJadwal() {
    return _db.collection('jadwal').orderBy('hari').snapshots().map((snap) {
      return snap.docs
          .map((doc) => Jadwal.fromMap(doc.id, doc.data()))
          .toList();
    });
  }

  Future<void> addJadwal(Jadwal jadwal) async {
    await _db.collection('jadwal').add(jadwal.toMap());
  }

  Future<void> updateJadwal(Jadwal jadwal) async {
    await _db.collection('jadwal').doc(jadwal.id).update(jadwal.toMap());
  }

  Future<void> deleteJadwal(String id) async {
    await _db.collection('jadwal').doc(id).delete();
  }

  // ================== QUERY KHUSUS (GURU & NILAI) ==================

  Stream<List<Siswa>> streamSiswaByKelas(String kelas) {
    // CATATAN: orderBy('nama') dihapus jika belum buat index composite
    // Jika sudah buat index, boleh tambahkan .orderBy('nama')
    return _db
        .collection('siswa')
        .where('kelas', isEqualTo: kelas)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => Siswa.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  Stream<List<Jadwal>> streamJadwalByGuru(String guruId) {
    return _db
        .collection('jadwal')
        .where('guruId', isEqualTo: guruId)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => Jadwal.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  Future<Nilai?> getNilaiBySiswaMapel(String siswaId, String mapel) async {
    final snap = await _db
        .collection('nilai')
        .where('siswaId', isEqualTo: siswaId)
        .where('mapel', isEqualTo: mapel)
        .limit(1)
        .get();

    if (snap.docs.isEmpty) return null;
    return Nilai.fromMap(snap.docs.first.id, snap.docs.first.data());
  }

  Future<void> saveNilai(Nilai nilai) async {
    if (nilai.id.isEmpty) {
      await _db.collection('nilai').add(nilai.toMap());
    } else {
      await _db.collection('nilai').doc(nilai.id).set(nilai.toMap());
    }
  }

  // ================== QUERY KHUSUS (SISWA) ==================

  Stream<List<Jadwal>> streamJadwalByKelas(String kelas) {
    return _db
        .collection('jadwal')
        .where('kelas', isEqualTo: kelas)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => Jadwal.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  Stream<List<Nilai>> streamNilaiBySiswa(String siswaId) {
    return _db
        .collection('nilai')
        .where('siswaId', isEqualTo: siswaId)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => Nilai.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  Future<Siswa?> getSiswaById(String id) async {
    try {
      final doc = await _db.collection('siswa').doc(id).get();
      if (!doc.exists) return null;
      return Siswa.fromMap(doc.id, doc.data()!);
    } catch (e) {
      return null;
    }
  }

  // ================== PENGUMUMAN ==================

  Stream<List<Pengumuman>> streamPengumuman() {
    return _db
        .collection('pengumuman')
        .orderBy('tanggal', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => Pengumuman.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  Future<void> addPengumuman(Pengumuman p) async {
    await _db.collection('pengumuman').add(p.toMap());
  }

  Future<void> deletePengumuman(String id) async {
    await _db.collection('pengumuman').doc(id).delete();
  }
}
