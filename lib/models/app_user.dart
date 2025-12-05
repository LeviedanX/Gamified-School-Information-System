class AppUser {
  final String id;
  final String email;
  final String role; // 'admin', 'guru', 'siswa'
  final String?
  refId; // ID referensi ke koleksi siswa/guru (opsional untuk admin)

  AppUser({
    required this.id,
    required this.email,
    required this.role,
    this.refId,
  });

  factory AppUser.fromMap(String id, Map<String, dynamic> data) {
    return AppUser(
      id: id,
      email: data['email'] ?? '',
      role: data['role'] ?? 'siswa', // Default fallback
      refId: data['refId'],
    );
  }

  Map<String, dynamic> toMap() {
    return {'email': email, 'role': role, 'refId': refId};
  }
}
