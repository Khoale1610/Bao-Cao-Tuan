import 'dart:typed_data';

/// Mô hình thông tin người dùng Firebase Authentication (Chương 5.2)
class AppUser {
  final String uid;
  final String email;
  final String displayName;
  final String? photoUrl;
  final Uint8List? localPhotoBytes;
  final DateTime? createdAt;

  const AppUser({
    required this.uid,
    required this.email,
    required this.displayName,
    this.photoUrl,
    this.localPhotoBytes,
    this.createdAt,
  });

  AppUser copyWith({
    String? displayName,
    String? photoUrl,
    Uint8List? localPhotoBytes,
  }) {
    return AppUser(
      uid: uid,
      email: email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      localPhotoBytes: localPhotoBytes ?? this.localPhotoBytes,
      createdAt: createdAt,
    );
  }

  String get initials {
    final parts = displayName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) {
      return email.isNotEmpty ? email[0].toUpperCase() : 'U';
    }
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }
}
