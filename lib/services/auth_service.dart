import 'package:firebase_core/firebase_core.dart'; // ✅ Import Wajib
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/app_user.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Mendapatkan user saat ini (Session persistence)
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Mengambil data detail user dari Firestore berdasarkan UID
  Future<AppUser?> getUserData(String uid) async {
    try {
      final doc = await _db.collection('users').doc(uid).get();
      if (!doc.exists) return null;
      return AppUser.fromMap(doc.id, doc.data()!);
    } catch (e) {
      // Error handling bisa diperbaiki nanti (logging)
      return null;
    }
  }

  Future<AppUser?> login(String email, String password) async {
    try {
      // 1. Login ke Firebase Auth
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user == null) return null;

      // 2. Ambil data role dari Firestore
      final userDoc = await getUserData(credential.user!.uid);

      if (userDoc == null) {
        // Kasus: User ada di Auth tapi tidak ada di Firestore
        throw Exception('CAN NOT FIND USER DATA');
      }

      return userDoc;
    } on FirebaseAuthException catch (e) {
      throw Exception(e.message ?? 'Login gagal');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  // FUNGSI BARU: Buat akun user lain tanpa logout Admin
  Future<void> registerUserByAdmin({
    required String email,
    required String password,
    required String role,
    required String? refId, // ID Siswa atau ID Guru
  }) async {
    FirebaseApp? tempApp;
    try {
      // 1. Inisialisasi App Sekunder (Bayangan)
      // Ini penting agar saat create user, admin tidak ter-logout
      tempApp = await Firebase.initializeApp(
        name: 'tempRegisterApp',
        options: Firebase.app().options,
      );

      // 2. Buat User di Auth menggunakan App Sekunder
      UserCredential uc = await FirebaseAuth.instanceFor(
        app: tempApp,
      ).createUserWithEmailAndPassword(email: email, password: password);

      if (uc.user != null) {
        // 3. Simpan Data ke Firestore (Pakai instance utama _db karena Admin yang punya izin tulis)
        await _db.collection('users').doc(uc.user!.uid).set({
          'email': email,
          'role': role,
          'refId': refId, // Link ke data profil
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      rethrow; // Lempar error ke UI
    } finally {
      // 4. Hapus App Sekunder (Wajib, biar tidak memory leak)
      await tempApp?.delete();
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }
}
