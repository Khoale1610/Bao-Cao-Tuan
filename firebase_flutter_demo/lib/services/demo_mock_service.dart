import 'dart:async';
import 'dart:typed_data';
import '../models/app_user.dart';
import '../models/note_item.dart';
import 'backend_service.dart';

/// ============================================================================
/// CHẾ ĐỘ DEMO NỘI BỘ (OFFLINE / SANDBOX MODE)
/// Giúp sinh viên có thể chạy & thuyết trình đầy đủ luồng Auth -> Firestore ->
/// Storage ngay cả khi chưa gắn tệp google-services.json hoặc mất mạng trên lớp.
/// ============================================================================
class DemoMockBackendService implements BackendService {
  final _authController = StreamController<AppUser?>.broadcast();
  final _notesController = StreamController<List<NoteItem>>.broadcast();

  final Map<String, ({String password, AppUser user})> _accounts = {};
  final List<NoteItem> _notes = [];
  AppUser? _currentUser;

  DemoMockBackendService() {
    // Tài khoản demo dựng sẵn để đăng nhập nhanh khi thuyết trình
    final defaultUser = AppUser(
      uid: 'uid_sinhvien_2026',
      email: 'sinhvien@edu.vn',
      displayName: 'Nguyễn Văn Khoa',
      createdAt: DateTime.now().subtract(const Duration(days: 14)),
    );
    _accounts['sinhvien@edu.vn'] = (password: '123456', user: defaultUser);

    // Dữ liệu mẫu Cloud Firestore dựng sẵn
    final now = DateTime.now();
    _notes.addAll([
      NoteItem(
        id: 'doc_01_firebase_core',
        userId: defaultUser.uid,
        title: '5.1 Cấu hình & Kết nối Firebase Android',
        content:
            'Sử dụng FlutterFire CLI (flutterfire configure) để sinh tự động tệp firebase_options.dart và tải google-services.json vào android/app/. Khởi tạo bằng Firebase.initializeApp() trong hàm main().',
        category: 'Đồ án',
        isPinned: true,
        createdAt: now.subtract(const Duration(hours: 5)),
        updatedAt: now.subtract(const Duration(hours: 2)),
      ),
      NoteItem(
        id: 'doc_02_firebase_auth',
        userId: defaultUser.uid,
        title: '5.2 Xác thực Firebase Authentication',
        content:
            'Quản lý phiên đăng nhập theo thời gian thực thông qua Stream FirebaseAuth.instance.authStateChanges(). Hỗ trợ đăng ký, đăng nhập Email/Password, đặt lại mật khẩu và bắt lỗi FirebaseAuthException.',
        category: 'Học tập',
        isPinned: true,
        createdAt: now.subtract(const Duration(days: 1)),
        updatedAt: now.subtract(const Duration(hours: 6)),
      ),
      NoteItem(
        id: 'doc_03_cloud_firestore',
        userId: defaultUser.uid,
        title: '5.3 Cơ sở dữ liệu NoSQL Cloud Firestore',
        content:
            'Tổ chức dữ liệu theo mô hình Collection -> Document -> Fields. Dùng StreamBuilder kết hợp .snapshots() giúp giao diện Flutter tự động cập nhật ngay lập tức khi dữ liệu thay đổi trên đám mây.',
        category: 'Học tập',
        isPinned: false,
        createdAt: now.subtract(const Duration(days: 2)),
        updatedAt: now.subtract(const Duration(days: 1)),
      ),
      NoteItem(
        id: 'doc_04_firebase_storage',
        userId: defaultUser.uid,
        title: '5.4 Lưu trữ hình ảnh với Firebase Storage',
        content:
            'Chọn ảnh bằng image_picker, tải lên đường dẫn notes/{uid}/{timestamp}.jpg với putData()/putFile(), theo dõi phần trăm qua snapshotEvents, sau đó lưu DownloadURL vào document Firestore.',
        category: 'Công việc',
        isPinned: false,
        createdAt: now.subtract(const Duration(days: 3)),
        updatedAt: now.subtract(const Duration(days: 2)),
      ),
    ]);
  }

  @override
  bool get isFirebaseLive => false;

  @override
  String get modeLabel => 'Demo Mode (Mô phỏng Firebase Offline)';

  @override
  String get projectInfo => 'Local Sandbox • Gắn firebase_options.dart để chạy Live';

  @override
  Stream<AppUser?> authStateChanges() async* {
    yield _currentUser;
    yield* _authController.stream;
  }

  @override
  AppUser? get currentUser => _currentUser;

  @override
  Future<AppUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 550));
    final key = email.trim().toLowerCase();
    final record = _accounts[key];
    if (record == null) {
      throw Exception(
        'Không tìm thấy tài khoản "$key". (Thử sinhvien@edu.vn / 123456 hoặc đăng ký mới)',
      );
    }
    if (record.password != password) {
      throw Exception('Mật khẩu không chính xác.');
    }
    _currentUser = record.user;
    _authController.add(_currentUser);
    _emitNotes();
    return record.user;
  }

  @override
  Future<AppUser> registerWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    await Future.delayed(const Duration(milliseconds: 650));
    final key = email.trim().toLowerCase();
    if (_accounts.containsKey(key)) {
      throw Exception('Email này đã được đăng ký trước đó.');
    }
    if (password.length < 6) {
      throw Exception('Mật khẩu quá yếu (tối thiểu 6 ký tự).');
    }
    final newUser = AppUser(
      uid: 'uid_${DateTime.now().millisecondsSinceEpoch}',
      email: key,
      displayName: displayName.trim(),
      createdAt: DateTime.now(),
    );
    _accounts[key] = (password: password, user: newUser);
    _currentUser = newUser;
    _authController.add(_currentUser);

    // Tạo 1 ghi chú chào mừng cho tài khoản mới
    _notes.insert(
      0,
      NoteItem(
        id: 'doc_welcome_${DateTime.now().millisecondsSinceEpoch}',
        userId: newUser.uid,
        title: 'Chào mừng ${newUser.displayName} đến với EduCloud!',
        content:
            'Bạn vừa đăng ký thành công qua luồng Firebase Auth. Hãy thử tạo ghi chú mới và đính kèm hình ảnh để trải nghiệm Cloud Firestore & Firebase Storage.',
        category: 'Học tập',
        isPinned: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    );
    _emitNotes();
    return newUser;
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    await Future.delayed(const Duration(milliseconds: 400));
    if (!email.contains('@')) {
      throw Exception('Địa chỉ email không đúng định dạng.');
    }
  }

  @override
  Future<void> signOut() async {
    await Future.delayed(const Duration(milliseconds: 250));
    _currentUser = null;
    _authController.add(null);
  }

  void _emitNotes() {
    if (_currentUser == null) {
      _notesController.add([]);
      return;
    }
    final userNotes =
        _notes.where((n) => n.userId == _currentUser!.uid).toList();
    userNotes.sort((a, b) {
      if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
      return b.updatedAt.compareTo(a.updatedAt);
    });
    _notesController.add(List.unmodifiable(userNotes));
  }

  @override
  Stream<List<NoteItem>> watchNotes(String userId) async* {
    final initial = _notes.where((n) => n.userId == userId).toList()
      ..sort((a, b) {
        if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
        return b.updatedAt.compareTo(a.updatedAt);
      });
    yield List.unmodifiable(initial);
    yield* _notesController.stream
        .map((all) => all.where((n) => n.userId == userId).toList());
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
    await Future.delayed(const Duration(milliseconds: 300));
    final now = DateTime.now();
    _notes.insert(
      0,
      NoteItem(
        id: 'doc_${now.millisecondsSinceEpoch}',
        userId: userId,
        title: title.trim(),
        content: content.trim(),
        category: category,
        isPinned: isPinned,
        imageUrl: imageUrl,
        storagePath: storagePath,
        localImageBytes: localImageBytes,
        createdAt: now,
        updatedAt: now,
      ),
    );
    _emitNotes();
  }

  @override
  Future<void> updateNote(NoteItem note) async {
    await Future.delayed(const Duration(milliseconds: 250));
    final idx = _notes.indexWhere((n) => n.id == note.id);
    if (idx != -1) {
      _notes[idx] = note.copyWith(updatedAt: DateTime.now());
      _emitNotes();
    }
  }

  @override
  Future<void> togglePin(NoteItem note) async {
    final idx = _notes.indexWhere((n) => n.id == note.id);
    if (idx != -1) {
      _notes[idx] = note.copyWith(
        isPinned: !note.isPinned,
        updatedAt: DateTime.now(),
      );
      _emitNotes();
    }
  }

  @override
  Future<void> deleteNote(NoteItem note) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _notes.removeWhere((n) => n.id == note.id);
    _emitNotes();
  }

  @override
  Future<StorageUploadResult> uploadNoteImage({
    required String userId,
    required Uint8List bytes,
    required String fileName,
    void Function(double progress)? onProgress,
  }) async {
    // Mô phỏng thanh tiến trình UploadTask mượt mà (10 bước từ 10% -> 100%)
    for (int i = 1; i <= 10; i++) {
      await Future.delayed(const Duration(milliseconds: 90));
      onProgress?.call(i / 10);
    }
    final path = 'notes/$userId/${DateTime.now().millisecondsSinceEpoch}_$fileName';
    return StorageUploadResult(
      downloadUrl: 'https://firebasestorage.googleapis.com/demo/$path',
      storagePath: path,
      localBytes: bytes,
    );
  }

  @override
  Future<AppUser> uploadAvatar({
    required Uint8List bytes,
    required String fileName,
    void Function(double progress)? onProgress,
  }) async {
    if (_currentUser == null) throw Exception('Bạn cần đăng nhập trước.');
    for (int i = 1; i <= 8; i++) {
      await Future.delayed(const Duration(milliseconds: 70));
      onProgress?.call(i / 8);
    }
    final updated = _currentUser!.copyWith(
      photoUrl: 'https://firebasestorage.googleapis.com/demo/avatars/${_currentUser!.uid}/$fileName',
      localPhotoBytes: bytes,
    );
    _currentUser = updated;
    final existing = _accounts[updated.email];
    if (existing != null) {
      _accounts[updated.email] = (password: existing.password, user: updated);
    }
    _authController.add(_currentUser);
    return updated;
  }

  @override
  Future<void> deleteStorageFile(String storagePath) async {
    await Future.delayed(const Duration(milliseconds: 120));
  }
}
