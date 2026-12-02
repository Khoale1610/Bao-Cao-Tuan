import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/app_user.dart';
import '../models/note_item.dart';
import '../services/backend_service.dart';

/// ============================================================================
/// MÀN HÌNH HỒ SƠ & FIREBASE LIVE INSPECTOR (TỔNG HỢP CHƯƠNG 5.1 -> 5.4)
/// Giúp sinh viên thuyết trình trực quan kiến trúc & trạng thái 4 dịch vụ Firebase
/// ============================================================================
class ProfileInspectorScreen extends StatefulWidget {
  final BackendService backend;
  final AppUser user;

  const ProfileInspectorScreen({
    super.key,
    required this.backend,
    required this.user,
  });

  @override
  State<ProfileInspectorScreen> createState() => _ProfileInspectorScreenState();
}

class _ProfileInspectorScreenState extends State<ProfileInspectorScreen> {
  bool _uploadingAvatar = false;
  double _avatarProgress = 0;

  Future<void> _changeAvatar() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 600,
      imageQuality: 85,
    );
    if (picked == null) return;
    final bytes = await picked.readAsBytes();

    setState(() {
      _uploadingAvatar = true;
      _avatarProgress = 0;
    });
    try {
      await widget.backend.uploadAvatar(
        bytes: bytes,
        fileName: picked.name,
        onProgress: (p) {
          if (mounted) setState(() => _avatarProgress = p);
        },
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đã cập nhật ảnh đại diện lên Firebase Storage!'),
          backgroundColor: Colors.teal,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lỗi cập nhật ảnh đại diện: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _uploadingAvatar = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user;

    return StreamBuilder<List<NoteItem>>(
      stream: widget.backend.watchNotes(user.uid),
      builder: (context, snap) {
        final notes = snap.data ?? [];
        final storageFiles = notes.where((n) => n.hasImage).length;

        return ListView(
          padding: const EdgeInsets.all(18),
          children: [
            // Thẻ hồ sơ người dùng + Upload Avatar
            Card(
              elevation: 0,
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        CircleAvatar(
                          radius: 44,
                          backgroundColor: const Color(0xFF0284C7),
                          backgroundImage: user.localPhotoBytes != null
                              ? MemoryImage(user.localPhotoBytes!)
                              : (user.photoUrl != null &&
                                      widget.backend.isFirebaseLive
                                  ? NetworkImage(user.photoUrl!)
                                      as ImageProvider
                                  : null),
                          child: user.localPhotoBytes == null &&
                                  (user.photoUrl == null ||
                                      !widget.backend.isFirebaseLive)
                              ? Text(
                                  user.initials,
                                  style: const TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                )
                              : null,
                        ),
                        CircleAvatar(
                          radius: 16,
                          backgroundColor: const Color(0xFFF57C00),
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            icon: const Icon(Icons.camera_alt_rounded,
                                size: 16, color: Colors.white),
                            onPressed: _uploadingAvatar ? null : _changeAvatar,
                            tooltip: 'Đổi ảnh đại diện (Firebase Storage)',
                          ),
                        ),
                      ],
                    ),
                    if (_uploadingAvatar) ...[
                      const SizedBox(height: 12),
                      LinearProgressIndicator(value: _avatarProgress),
                    ],
                    const SizedBox(height: 14),
                    Text(
                      user.displayName,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user.email,
                      style: const TextStyle(color: Color(0xFF64748B)),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),
            const Text(
              'FIREBASE ARCHITECTURE INSPECTOR (CHƯƠNG 5)',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.6,
                color: Color(0xFF475569),
              ),
            ),
            const SizedBox(height: 10),

            _inspectorTile(
              badge: '5.1',
              title: 'Firebase Core & Kết nối Android',
              subtitle:
                  '${widget.backend.modeLabel}\n${widget.backend.projectInfo}',
              color: const Color(0xFFF57C00),
              icon: Icons.hub_rounded,
            ),
            _inspectorTile(
              badge: '5.2',
              title: 'Firebase Authentication',
              subtitle:
                  'Provider: Email/Password\nUID: ${user.uid}\nStream: authStateChanges() Active',
              color: const Color(0xFF0284C7),
              icon: Icons.verified_user_rounded,
            ),
            _inspectorTile(
              badge: '5.3',
              title: 'Cloud Firestore (NoSQL)',
              subtitle:
                  'Collection: notes (where userId == uid)\nTổng số Documents đang đồng bộ: ${notes.length}',
              color: const Color(0xFF059669),
              icon: Icons.storage_rounded,
            ),
            _inspectorTile(
              badge: '5.4',
              title: 'Firebase Cloud Storage',
              subtitle:
                  'Bucket Path: notes/${user.uid}/* & avatars/${user.uid}/*\nSố ghi chú có ảnh đính kèm: $storageFiles',
              color: const Color(0xFF7C3AED),
              icon: Icons.cloud_upload_rounded,
            ),

            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () => widget.backend.signOut(),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red.shade700,
                side: BorderSide(color: Colors.red.shade300),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.logout_rounded),
              label: const Text(
                'ĐĂNG XUẤT FIREBASE AUTH',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _inspectorTile({
    required String badge,
    required String title,
    required String subtitle,
    required Color color,
    required IconData icon,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              margin: const EdgeInsets.only(right: 6),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                badge,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14.5,
                  color: Color(0xFF0F172A),
                ),
              ),
            ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            subtitle,
            style: const TextStyle(
              fontSize: 12.5,
              color: Color(0xFF475569),
              height: 1.4,
            ),
          ),
        ),
      ),
    );
  }
}
