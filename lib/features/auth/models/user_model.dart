class UserModel {
  final int? id;
  final String? notelp;
  final String? nama;
  final String? email;
  final String? role;
  final String? alamat;
  final String? jeniskelamin;
  final String? googleId;
  final String? avatar;
  final bool hasPassword;

  UserModel({
    required this.id,
    required this.notelp,
    required this.nama,
    required this.email,
    required this.role,
    required this.alamat,
    required this.jeniskelamin,
    this.googleId,
    this.avatar,
    this.hasPassword = true,
  });

  int? get idAkun => id;
  bool get isGoogleLinked => googleId != null && googleId!.trim().isNotEmpty;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final rawHasPassword = json['has_password'];
    final bool parsedHasPassword =
        rawHasPassword == null
            ? true
            : (rawHasPassword == true ||
                rawHasPassword == 1 ||
                rawHasPassword == '1');

    return UserModel(
      id: json['id_akun'],
      notelp: json['notelp'],
      nama: json['nama'],
      email: json['email'] ?? '',
      role: json['role'],
      alamat: json['alamat'] ?? '',
      jeniskelamin: json['jenis_kelamin'] ?? '',
      googleId: json['google_id']?.toString(),
      avatar: json['avatar']?.toString(),
      hasPassword: parsedHasPassword,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'notelp': notelp,
      'nama': nama,
      'email': email,
      'role': role,
      'alamat': alamat,
      'jenis_kelamin': jeniskelamin,
      'google_id': googleId,
      'avatar': avatar,
      'has_password': hasPassword,
    }..removeWhere((key, value) => value == null);
  }

  UserModel logout() {
    return UserModel(
      id: null,
      notelp: null,
      nama: null,
      email: null,
      role: null,
      alamat: null,
      jeniskelamin: null,
      googleId: null,
      avatar: null,
      hasPassword: true,
    );
  }
}
