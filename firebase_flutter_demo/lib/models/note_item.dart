import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Danh mục ghi chú hợp lệ (khớp với Firestore Security Rules)
const List<String> kNoteCategories = [
  'Học tập',
  'Đồ án',
  'Cá nhân',
  'Công việc',
];

/// Mô hình Document `notes/{noteId}` trên Cloud Firestore (Chương 5.3)
/// Kết hợp lưu đường dẫn hình ảnh từ Firebase Storage (Chương 5.4)
class NoteItem {
  final String id;
  final String userId;
  final String title;
  final String content;
  final String category;
  final bool isPinned;
  final String? imageUrl;
  final String? storagePath;
  final Uint8List? localImageBytes; // Dùng cho hiển thị ảnh ở Chế độ Demo Offline
  final DateTime createdAt;
  final DateTime updatedAt;

  const NoteItem({
    required this.id,
    required this.userId,
    required this.title,
    required this.content,
    required this.category,
    this.isPinned = false,
    this.imageUrl,
    this.storagePath,
    this.localImageBytes,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get hasImage =>
      (imageUrl != null && imageUrl!.isNotEmpty) || localImageBytes != null;

  /// Chuyển đổi DocumentSnapshot của Cloud Firestore thành đối tượng Dart
  factory NoteItem.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final createdTs = data['createdAt'];
    final updatedTs = data['updatedAt'];
    return NoteItem(
      id: doc.id,
      userId: (data['userId'] ?? '') as String,
      title: (data['title'] ?? '') as String,
      content: (data['content'] ?? '') as String,
      category: (data['category'] ?? 'Học tập') as String,
      isPinned: (data['isPinned'] ?? false) as bool,
      imageUrl: data['imageUrl'] as String?,
      storagePath: data['storagePath'] as String?,
      createdAt: createdTs is Timestamp ? createdTs.toDate() : DateTime.now(),
      updatedAt: updatedTs is Timestamp ? updatedTs.toDate() : DateTime.now(),
    );
  }

  /// Chuyển đổi đối tượng Dart thành Map để ghi lên Cloud Firestore
  Map<String, dynamic> toFirestoreCreateMap() {
    return {
      'userId': userId,
      'title': title,
      'content': content,
      'category': category,
      'isPinned': isPinned,
      'imageUrl': imageUrl,
      'storagePath': storagePath,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  Map<String, dynamic> toFirestoreUpdateMap() {
    return {
      'title': title,
      'content': content,
      'category': category,
      'isPinned': isPinned,
      'imageUrl': imageUrl,
      'storagePath': storagePath,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  NoteItem copyWith({
    String? title,
    String? content,
    String? category,
    bool? isPinned,
    String? imageUrl,
    String? storagePath,
    Uint8List? localImageBytes,
    bool clearImage = false,
    DateTime? updatedAt,
  }) {
    return NoteItem(
      id: id,
      userId: userId,
      title: title ?? this.title,
      content: content ?? this.content,
      category: category ?? this.category,
      isPinned: isPinned ?? this.isPinned,
      imageUrl: clearImage ? null : (imageUrl ?? this.imageUrl),
      storagePath: clearImage ? null : (storagePath ?? this.storagePath),
      localImageBytes:
          clearImage ? null : (localImageBytes ?? this.localImageBytes),
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
