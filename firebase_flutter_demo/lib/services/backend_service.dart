import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../models/app_user.dart';
import '../models/note_item.dart';

/// Kết quả trả về sau khi tải ảnh lên Firebase Storage (Chương 5.4)
class StorageUploadResult {
  final String downloadUrl;
  final String storagePath;
  final Uint8List? localBytes;

  const StorageUploadResult({
    required this.downloadUrl,
    required this.storagePath,
    this.localBytes,
  });
}

/// Giao diện dịch vụ thống nhất cho cả Chế độ Firebase Live và Chế độ Demo Offline
abstract class BackendService {
  bool get isFirebaseLive;
  String get modeLabel;
  String get projectInfo;

  // --- Chương 5.2: Firebase Authentication ---
  Stream<AppUser?> authStateChanges();
  AppUser? get currentUser;

  Future<AppUser> signInWithEmail({
    required String email,
    required String password,
  });

  Future<AppUser> registerWithEmail({
    required String email,
    required String password,
    required String displayName,
  });

  Future<void> sendPasswordResetEmail(String email);
  Future<void> signOut();

  // --- Chương 5.3: Cloud Firestore CRUD & Real-time ---
  Stream<List<NoteItem>> watchNotes(String userId);

  Future<void> createNote({
    required String userId,
    required String title,
    required String content,
    required String category,
    required bool isPinned,
    String? imageUrl,
    String? storagePath,
    Uint8List? localImageBytes,
  });

  Future<void> updateNote(NoteItem note);
  Future<void> togglePin(NoteItem note);
  Future<void> deleteNote(NoteItem note);

  // --- Chương 5.4: Firebase Cloud Storage ---
  Future<StorageUploadResult> uploadNoteImage({
    required String userId,
    required Uint8List bytes,
    required String fileName,
    void Function(double progress)? onProgress,
  });

  Future<AppUser> uploadAvatar({
    required Uint8List bytes,
    required String fileName,
    void Function(double progress)? onProgress,
  });

  Future<void> deleteStorageFile(String storagePath);
}

/// ============================================================================
/// TRIỂN KHAI THỰC TẾ VỚI GOOGLE FIREBASE SDK (Chương 5.1 -> 5.4)
/// Sử dụng trực tiếp: FirebaseAuth, FirebaseFirestore, FirebaseStorage
/// ============================================================================
class FirebaseBackendService implements BackendService {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;
  final String _projectId;
  final bool _useStorageEmulator;

  FirebaseBackendService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
    required String projectId,
    bool useStorageEmulator = false,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance,
        _storage = storage ?? FirebaseStorage.instance,
        _projectId = projectId,
        _useStorageEmulator = useStorageEmulator;

  @override
  bool get isFirebaseLive => true;

  @override
  String get modeLabel => _useStorageEmulator
      ? 'Firebase Live (Auth & Firestore) + Storage Emulator'
      : 'Firebase Cloud Live';

  @override
  String get projectInfo => _useStorageEmulator
      ? 'Project: $_projectId • Storage Emulator :9199'
      : 'Project ID: $_projectId';

  AppUser? _mapUser(User? user) {
    if (user == null) return null;
    return AppUser(
      uid: user.uid,
      email: user.email ?? '',
      displayName: (user.displayName != null && user.displayName!.isNotEmpty)
          ? user.displayName!
          : (user.email?.split('@').first ?? 'Người dùng'),
      photoUrl: user.photoURL,
      createdAt: user.metadata.creationTime,
    );
  }

  /// Ánh xạ mã lỗi FirebaseAuthException sang thông báo tiếng Việt dễ hiểu
  String _mapAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Địa chỉ email không đúng định dạng.';
      case 'user-disabled':
        return 'Tài khoản này đã bị vô hiệu hóa.';
      case 'user-not-found':
        return 'Không tìm thấy tài khoản với email này.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email hoặc mật khẩu không chính xác.';
      case 'email-already-in-use':
        return 'Email này đã được đăng ký trước đó.';
      case 'weak-password':
        return 'Mật khẩu quá yếu (tối thiểu 6 ký tự).';
      case 'too-many-requests':
        return 'Thử quá nhiều lần. Vui lòng đợi ít phút rồi thử lại.';
      case 'network-request-failed':
        return 'Lỗi kết nối mạng. Vui lòng kiểm tra Internet.';
      default:
        return 'Lỗi xác thực Firebase (${e.code}): ${e.message ?? ''}';
    }
  }

  // -------------------- 5.2 FIREBASE AUTHENTICATION --------------------

  @override
  Stream<AppUser?> authStateChanges() {
    return _auth.userChanges().map(_mapUser);
  }

  @override
  AppUser? get currentUser => _mapUser(_auth.currentUser);

  @override
  Future<AppUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final mapped = _mapUser(cred.user);
      if (mapped == null) {
        throw Exception('Không thể lấy thông tin người dùng sau đăng nhập.');
      }
      return mapped;
    } on FirebaseAuthException catch (e) {
      throw Exception(_mapAuthError(e));
    }
  }

  @override
  Future<AppUser> registerWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await cred.user?.updateDisplayName(displayName.trim());
      await cred.user?.reload();
      final refreshed = _auth.currentUser;

      // Đồng bộ hồ sơ người dùng vào collection `users/{uid}` trên Firestore
      if (refreshed != null) {
        await _firestore.collection('users').doc(refreshed.uid).set({
          'uid': refreshed.uid,
          'email': refreshed.email ?? email.trim(),
          'displayName': displayName.trim(),
          'photoUrl': refreshed.photoURL,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }

      final mapped = _mapUser(refreshed);
      if (mapped == null) {
        throw Exception('Đăng ký thành công nhưng chưa tải được phiên.');
      }
      return mapped;
    } on FirebaseAuthException catch (e) {
      throw Exception(_mapAuthError(e));
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw Exception(_mapAuthError(e));
    }
  }

  @override
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // -------------------- 5.3 CLOUD FIRESTORE --------------------

  CollectionReference<Map<String, dynamic>> get _notesRef =>
      _firestore.collection('notes');

  @override
  Stream<List<NoteItem>> watchNotes(String userId) {
    // Lắng nghe thay đổi thời gian thực bằng snapshots()
    return _notesRef
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      final list = snapshot.docs.map(NoteItem.fromFirestore).toList();
      // Sắp xếp phía client để không đòi hỏi Composite Index ngay khi mới demo
      list.sort((a, b) {
        if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
        return b.updatedAt.compareTo(a.updatedAt);
      });
      return list;
    });
  }

  @override
  Future<void> createNote({
    required String userId,
    required String title,
    required String content,
    required String category,
    required bool isPinned,
    String? imageUrl,
    String? storagePath,
    Uint8List? localImageBytes,
  }) async {
    final now = DateTime.now();
    final draft = NoteItem(
      id: '',
      userId: userId,
      title: title.trim(),
      content: content.trim(),
      category: category,
      isPinned: isPinned,
      imageUrl: imageUrl,
      storagePath: storagePath,
      createdAt: now,
      updatedAt: now,
    );
    await _notesRef.add(draft.toFirestoreCreateMap());
  }

  @override
  Future<void> updateNote(NoteItem note) async {
    await _notesRef.doc(note.id).update(note.toFirestoreUpdateMap());
  }

  @override
  Future<void> togglePin(NoteItem note) async {
    await _notesRef.doc(note.id).update({
      'isPinned': !note.isPinned,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> deleteNote(NoteItem note) async {
    // Nếu ghi chú có ảnh trên Firebase Storage thì xóa luôn ảnh để tránh rác dung lượng
    if (note.storagePath != null && note.storagePath!.isNotEmpty) {
      await deleteStorageFile(note.storagePath!);
    }
    await _notesRef.doc(note.id).delete();
  }

  // -------------------- 5.4 FIREBASE CLOUD STORAGE --------------------

  @override
  Future<StorageUploadResult> uploadNoteImage({
    required String userId,
    required Uint8List bytes,
    required String fileName,
    void Function(double progress)? onProgress,
  }) async {
    final safeName = '${DateTime.now().millisecondsSinceEpoch}_$fileName';
    final path = 'notes/$userId/$safeName';
    final ref = _storage.ref().child(path);

    final uploadTask = ref.putData(
      bytes,
      SettableMetadata(contentType: _detectMimeType(fileName)),
    );

    final sub = uploadTask.snapshotEvents.listen((TaskSnapshot snap) {
      if (snap.totalBytes > 0) {
        onProgress?.call(snap.bytesTransferred / snap.totalBytes);
      }
    });

    try {
      final snapshot = await uploadTask;
      final url = await snapshot.ref.getDownloadURL();
      return StorageUploadResult(downloadUrl: url, storagePath: path);
    } finally {
      await sub.cancel();
    }
  }

  @override
  Future<AppUser> uploadAvatar({
    required Uint8List bytes,
    required String fileName,
    void Function(double progress)? onProgress,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Bạn cần đăng nhập trước.');

    final path = 'avatars/${user.uid}/avatar_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final ref = _storage.ref().child(path);
    final uploadTask = ref.putData(
      bytes,
      SettableMetadata(contentType: _detectMimeType(fileName)),
    );

    final sub = uploadTask.snapshotEvents.listen((TaskSnapshot snap) {
      if (snap.totalBytes > 0) {
        onProgress?.call(snap.bytesTransferred / snap.totalBytes);
      }
    });

    try {
      final snapshot = await uploadTask;
      final url = await snapshot.ref.getDownloadURL();
      await user.updatePhotoURL(url);
      await user.reload();
      await _firestore.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'email': user.email ?? '',
        'displayName': user.displayName ?? '',
        'photoUrl': url,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      return _mapUser(_auth.currentUser)!;
    } finally {
      await sub.cancel();
    }
  }

  @override
  Future<void> deleteStorageFile(String storagePath) async {
    try {
      await _storage.ref().child(storagePath).delete();
    } on FirebaseException catch (e) {
      if (e.code != 'object-not-found') rethrow;
    }
  }

  String _detectMimeType(String fileName) {
    final lower = fileName.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    return 'image/jpeg';
  }
}
