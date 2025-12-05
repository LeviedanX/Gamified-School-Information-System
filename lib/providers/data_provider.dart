import 'package:flutter/material.dart';
import '../models/siswa.dart';
import '../models/guru.dart';
import '../models/jadwal.dart';
import '../models/nilai.dart';
import '../models/pengumuman.dart';
import '../services/firestore_service.dart';

class DataProvider extends ChangeNotifier {
  final FirestoreService _service = FirestoreService();

  // ================== SISWA ==================

  Stream<List<Siswa>> get listSiswaStream => _service.streamSiswa();

  Future<String> tambahSiswa(Siswa siswa) async {
    try {
      return await _service.addSiswa(siswa);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> editSiswa(Siswa siswa) async {
    try {
      await _service.updateSiswa(siswa);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> hapusSiswa(String id) async {
    try {
      await _service.deleteSiswa(id);
    } catch (e) {
      rethrow;
    }
  }

  // ================== GURU ==================

  Stream<List<Guru>> get listGuruStream => _service.streamGuru();

  Future<String> tambahGuru(Guru guru) async {
    return await _service.addGuru(guru);
  }

  Future<void> editGuru(Guru guru) async => await _service.updateGuru(guru);
  Future<void> hapusGuru(String id) async => await _service.deleteGuru(id);

  // ================== JADWAL ==================

  Stream<List<Jadwal>> get listJadwalStream => _service.streamJadwal();

  Future<void> tambahJadwal(Jadwal jadwal) async =>
      await _service.addJadwal(jadwal);
  Future<void> editJadwal(Jadwal jadwal) async =>
      await _service.updateJadwal(jadwal);
  Future<void> hapusJadwal(String id) async => await _service.deleteJadwal(id);

  // ================== LOGIC GURU & NILAI ==================

  Stream<List<Jadwal>> streamJadwalGuru(String guruId) =>
      _service.streamJadwalByGuru(guruId);

  Stream<List<Siswa>> streamSiswaPerKelas(String kelas) =>
      _service.streamSiswaByKelas(kelas);

  Future<Nilai?> ambilNilaiSiswa(String siswaId, String mapel) async {
    return await _service.getNilaiBySiswaMapel(siswaId, mapel);
  }

  Future<void> simpanNilai(Nilai nilai) async {
    await _service.saveNilai(nilai);
  }

  // ================== LOGIC SISWA ==================

  Stream<List<Jadwal>> streamJadwalSiswa(String kelas) =>
      _service.streamJadwalByKelas(kelas);

  Stream<List<Nilai>> streamNilaiSiswa(String siswaId) =>
      _service.streamNilaiBySiswa(siswaId);

  // ✅ BARU: Stream untuk Grafik Rata-rata Per Semester
  // Mengambil semua nilai siswa, mengelompokkan berdasarkan semester, dan menghitung rata-ratanya.
  Stream<Map<String, double>> streamRataRataNilaiPerSemester(String siswaId) {
    return _service.streamNilaiBySiswa(siswaId).map((listNilai) {
      if (listNilai.isEmpty) return {};

      // 1. Grouping nilai berdasarkan string semester
      final Map<String, List<double>> grouper = {};
      for (var nilai in listNilai) {
        // Pastikan model Nilai sudah memiliki field 'semester'
        if (!grouper.containsKey(nilai.semester)) {
          grouper[nilai.semester] = [];
        }
        grouper[nilai.semester]!.add(nilai.nilaiAkhir);
      }

      // 2. Hitung rata-rata per group
      final Map<String, double> result = {};
      grouper.forEach((semester, listNilaiAkhir) {
        if (listNilaiAkhir.isNotEmpty) {
          double total = listNilaiAkhir.reduce((a, b) => a + b);
          double avg = total / listNilaiAkhir.length;
          result[semester] = avg;
        }
      });

      return result;
    });
  }

  Future<Siswa?> getSiswaProfile(String id) async =>
      await _service.getSiswaById(id);

  // ================== LOGIC PENGUMUMAN ==================

  Stream<List<Pengumuman>> get listPengumumanStream =>
      _service.streamPengumuman();

  Future<void> tambahPengumuman(Pengumuman p) async =>
      await _service.addPengumuman(p);

  Future<void> hapusPengumuman(String id) async =>
      await _service.deletePengumuman(id);
}
