import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/app_user.dart';
import '../models/note_item.dart';
import '../services/backend_service.dart';

/// ============================================================================
/// CHƯƠNG 5.3 + 5.4: TẠO / SỬA GHI CHÚ FIRESTORE & UPLOAD ẢNH FIREBASE STORAGE
/// Minh họa đầy đủ: image_picker -> putData() -> snapshotEvents ProgressBar
/// -> getDownloadURL() -> Lưu liên kết vào Document Cloud Firestore
/// ============================================================================
class NoteEditorScreen extends StatefulWidget {
  final BackendService backend;
  final AppUser user;
  final NoteItem? existingNote;

  const NoteEditorScreen({
    super.key,
    required this.backend,
    required this.user,
    this.existingNote,
  });

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _contentCtrl;
  late String _category;
  late bool _isPinned;

  // Trạng thái hình ảnh (Firebase Storage 5.4)
  String? _imageUrl;
  String? _storagePath;
  Uint8List? _localBytes;
  bool _removedOldImage = false;
  String? _oldStoragePathToDelete;

  bool _isUploadingImage = false;
  double _uploadProgress = 0;
  bool _isSaving = false;

  bool get _isEdit => widget.existingNote != null;

  @override
  void initState() {
    super.initState();
    final n = widget.existingNote;
    _titleCtrl = TextEditingController(text: n?.title ?? '');
    _contentCtrl = TextEditingController(text: n?.content ?? '');
    _category = n?.category ?? kNoteCategories.first;
    _isPinned = n?.isPinned ?? false;
    _imageUrl = n?.imageUrl;
    _storagePath = n?.storagePath;
    _localBytes = n?.localImageBytes;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickAndUploadImage(ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: source,
      maxWidth: 1280,
      imageQuality: 82,
    );
    if (picked == null) return;

    final bytes = await picked.readAsBytes();
    if (bytes.lengthInBytes > 5 * 1024 * 1024) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ảnh vượt quá giới hạn 5MB của Storage Rules!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isUploadingImage = true;
      _uploadProgress = 0;
    });

    try {
      // Nếu đã có ảnh cũ trước đó thì ghi nhớ để dọn dẹp sau khi lưu
      if (_storagePath != null && _storagePath!.isNotEmpty) {
        _oldStoragePathToDelete = _storagePath;
      }

      final result = await widget.backend.uploadNoteImage(
        userId: widget.user.uid,
        bytes: bytes,
        fileName: picked.name,
        onProgress: (p) {
          if (mounted) {
            setState(() => _uploadProgress = p.clamp(0.0, 1.0));
          }
        },
      );

      if (!mounted) return;
      setState(() {
        _imageUrl = result.downloadUrl;
        _storagePath = result.storagePath;
        _localBytes = result.localBytes;
        _removedOldImage = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tải ảnh lên Firebase Storage thành công!'),
          backgroundColor: Colors.teal,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lỗi tải ảnh Storage: $e'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isUploadingImage = false);
      }
    }
  }

  void _removeImage() {
    if (_storagePath != null && _storagePath!.isNotEmpty) {
      _oldStoragePathToDelete = _storagePath;
    }
    setState(() {
      _imageUrl = null;
      _storagePath = null;
      _localBytes = null;
      _removedOldImage = true;
    });
  }

  Future<void> _saveNote() async {
    if (!_formKey.currentState!.validate()) return;
    if (_isUploadingImage) return;

    setState(() => _isSaving = true);
    try {
      if (_isEdit) {
        final updated = widget.existingNote!.copyWith(
          title: _titleCtrl.text.trim(),
          content: _contentCtrl.text.trim(),
          category: _category,
          isPinned: _isPinned,
          imageUrl: _imageUrl,
          storagePath: _storagePath,
          localImageBytes: _localBytes,
          clearImage: _removedOldImage && _imageUrl == null,
        );
        await widget.backend.updateNote(updated);
      } else {
        await widget.backend.createNote(
          userId: widget.user.uid,
          title: _titleCtrl.text.trim(),
          content: _contentCtrl.text.trim(),
          category: _category,
          isPinned: _isPinned,
          imageUrl: _imageUrl,
          storagePath: _storagePath,
          localImageBytes: _localBytes,
        );
      }

      if (_oldStoragePathToDelete != null) {
        await widget.backend.deleteStorageFile(_oldStoragePathToDelete!);
      }

      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEdit
              ? 'Đã cập nhật Document trên Cloud Firestore!'
              : 'Đã thêm Document mới vào Cloud Firestore!'),
          backgroundColor: const Color(0xFF0284C7),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lỗi lưu Firestore: $e'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasImage =
        (_imageUrl != null && _imageUrl!.isNotEmpty) || _localBytes != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        foregroundColor: Colors.white,
        title: Text(_isEdit ? 'Chỉnh sửa ghi chú' : 'Tạo ghi chú mới'),
        actions: [
          IconButton(
            tooltip: _isPinned ? 'Bỏ ghim' : 'Ghim ghi chú',
            onPressed: () => setState(() => _isPinned = !_isPinned),
            icon: Icon(
              _isPinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
              color: _isPinned ? const Color(0xFFFFCA28) : Colors.white70,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Tiêu đề
              TextFormField(
                controller: _titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Tiêu đề ghi chú *',
                  hintText: 'Ví dụ: Tóm tắt Cloud Firestore',
                  prefixIcon: Icon(Icons.title_rounded),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Vui lòng nhập tiêu đề ghi chú';
                  }
                  if (v.trim().length > 150) {
                    return 'Tiêu đề tối đa 150 ký tự';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),

              // Danh mục
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(
                  labelText: 'Danh mục phân loại',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: kNoteCategories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _category = v);
                },
              ),
              const SizedBox(height: 14),

              // Nội dung
              TextFormField(
                controller: _contentCtrl,
                maxLines: 6,
                decoration: const InputDecoration(
                  labelText: 'Nội dung chi tiết',
                  hintText: 'Nhập nội dung ghi chú lưu trên Cloud Firestore...',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 20),

              // Khu vực Firebase Storage (Chương 5.4)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color: const Color(0xFF7C3AED).withValues(alpha: 0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.cloud_upload_rounded,
                            color: Color(0xFF7C3AED)),
                        SizedBox(width: 8),
                        Text(
                          'Đính kèm hình ảnh (Firebase Storage)',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Ảnh sẽ được tải lên Bucket tại notes/{uid}/{timestamp}.jpg và lưu DownloadURL vào Firestore.',
                      style: TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
                    ),
                    const SizedBox(height: 12),

                    if (_isUploadingImage) ...[
                      Row(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value: _uploadProgress,
                                minHeight: 10,
                                backgroundColor: const Color(0xFFEDE9FE),
                                color: const Color(0xFF7C3AED),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            '${(_uploadProgress * 100).round()}%',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF7C3AED),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                    ],

                    if (hasImage) ...[
                      Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: SizedBox(
                              height: 190,
                              width: double.infinity,
                              child: _localBytes != null
                                  ? Image.memory(_localBytes!,
                                      fit: BoxFit.cover)
                                  : Image.network(_imageUrl!,
                                      fit: BoxFit.cover),
                            ),
                          ),
                          Positioned(
                            top: 8,
                            right: 8,
                            child: CircleAvatar(
                              backgroundColor: Colors.black54,
                              child: IconButton(
                                tooltip: 'Gỡ ảnh',
                                icon: const Icon(Icons.close,
                                    color: Colors.white, size: 18),
                                onPressed: _removeImage,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (_storagePath != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Path: $_storagePath',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontFamily: 'monospace',
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                    ],

                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _isUploadingImage
                                ? null
                                : () =>
                                    _pickAndUploadImage(ImageSource.gallery),
                            icon: const Icon(Icons.photo_library_outlined),
                            label: const Text('Chọn từ Thư viện'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _isUploadingImage
                                ? null
                                : () => _pickAndUploadImage(ImageSource.camera),
                            icon: const Icon(Icons.camera_alt_outlined),
                            label: const Text('Chụp Camera'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: (_isSaving || _isUploadingImage) ? null : _saveNote,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFF57C00),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.save_rounded),
                label: Text(
                  _isEdit ? 'CẬP NHẬT LÊN FIRESTORE' : 'LƯU VÀO CLOUD FIRESTORE',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
