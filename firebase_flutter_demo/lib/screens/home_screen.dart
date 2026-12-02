import 'package:flutter/material.dart';
import '../models/app_user.dart';
import '../models/note_item.dart';
import '../services/backend_service.dart';
import '../widgets/mode_banner.dart';
import '../widgets/note_card.dart';
import 'note_editor_screen.dart';
import 'profile_inspector_screen.dart';

/// ============================================================================
/// CHƯƠNG 5.3: MÀN HÌNH CHÍNH CLOUD FIRESTORE REAL-TIME DASHBOARD
/// Dùng StreamBuilder lắng nghe snapshots() theo thời gian thực + Tìm kiếm/Lọc
/// ============================================================================
class HomeScreen extends StatefulWidget {
  final BackendService backend;
  final AppUser user;

  const HomeScreen({
    super.key,
    required this.backend,
    required this.user,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tabIndex = 0;
  String _selectedCategory = 'Tất cả';
  String _searchQuery = '';
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _openEditor([NoteItem? existing]) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => NoteEditorScreen(
          backend: widget.backend,
          user: widget.user,
          existingNote: existing,
        ),
      ),
    );
  }

  Future<void> _confirmDelete(NoteItem note) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa ghi chú?'),
        content: Text(
          'Ghi chú "${note.title}"${note.hasImage ? ' cùng hình ảnh đính kèm trên Firebase Storage' : ''} sẽ bị xóa vĩnh viễn.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade600),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.backend.deleteNote(note);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã xóa ghi chú khỏi Cloud Firestore')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        foregroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            const Icon(Icons.local_fire_department_rounded,
                color: Color(0xFFFFCA28)),
            const SizedBox(width: 8),
            Text(
              _tabIndex == 0 ? 'EduCloud Firestore' : 'Firebase Inspector',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: CircleAvatar(
              radius: 17,
              backgroundColor: const Color(0xFFF57C00),
              backgroundImage: widget.user.localPhotoBytes != null
                  ? MemoryImage(widget.user.localPhotoBytes!)
                  : (widget.user.photoUrl != null &&
                          widget.backend.isFirebaseLive
                      ? NetworkImage(widget.user.photoUrl!) as ImageProvider
                      : null),
              child: widget.user.localPhotoBytes == null &&
                      (widget.user.photoUrl == null ||
                          !widget.backend.isFirebaseLive)
                  ? Text(
                      widget.user.initials,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    )
                  : null,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          ModeBanner(backend: widget.backend),
          Expanded(
            child: _tabIndex == 0
                ? _buildNotesTab()
                : ProfileInspectorScreen(
                    backend: widget.backend,
                    user: widget.user,
                  ),
          ),
        ],
      ),
      floatingActionButton: _tabIndex == 0
          ? FloatingActionButton.extended(
              onPressed: () => _openEditor(),
              backgroundColor: const Color(0xFFF57C00),
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_rounded),
              label: const Text(
                'Thêm ghi chú',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.cloud_queue_outlined),
            selectedIcon: Icon(Icons.cloud_done_rounded),
            label: 'Firestore Notes',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_circle_outlined),
            selectedIcon: Icon(Icons.account_circle_rounded),
            label: 'Hồ sơ & Inspector',
          ),
        ],
      ),
    );
  }

  Widget _buildNotesTab() {
    final categories = ['Tất cả', ...kNoteCategories];

    return StreamBuilder<List<NoteItem>>(
      stream: widget.backend.watchNotes(widget.user.uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Lỗi đọc Cloud Firestore:\n${snapshot.error}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
            ),
          );
        }

        final allNotes = snapshot.data ?? [];
        final filtered = allNotes.where((n) {
          final matchCat =
              _selectedCategory == 'Tất cả' || n.category == _selectedCategory;
          final q = _searchQuery.trim().toLowerCase();
          final matchQuery = q.isEmpty ||
              n.title.toLowerCase().contains(q) ||
              n.content.toLowerCase().contains(q);
          return matchCat && matchQuery;
        }).toList();

        final withImagesCount = allNotes.where((n) => n.hasImage).length;

        return Column(
          children: [
            // Thanh thống kê nhanh Real-time
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
              child: Column(
                children: [
                  Row(
                    children: [
                      _statChip(
                        Icons.description_outlined,
                        '${allNotes.length} Docs',
                        const Color(0xFF0284C7),
                      ),
                      const SizedBox(width: 8),
                      _statChip(
                        Icons.push_pin_outlined,
                        '${allNotes.where((e) => e.isPinned).length} Ghim',
                        const Color(0xFFF57C00),
                      ),
                      const SizedBox(width: 8),
                      _statChip(
                        Icons.image_outlined,
                        '$withImagesCount Storage',
                        const Color(0xFF7C3AED),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Thanh tìm kiếm
                  TextField(
                    controller: _searchCtrl,
                    onChanged: (v) => setState(() => _searchQuery = v),
                    decoration: InputDecoration(
                      hintText: 'Tìm kiếm ghi chú theo tiêu đề, nội dung...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _searchCtrl.clear();
                                setState(() => _searchQuery = '');
                              },
                              icon: const Icon(Icons.close_rounded),
                            )
                          : null,
                      isDense: true,
                      filled: true,
                      fillColor: const Color(0xFFF1F5F9),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Bộ lọc danh mục
                  SizedBox(
                    height: 36,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: categories.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (_, idx) {
                        final cat = categories[idx];
                        final selected = cat == _selectedCategory;
                        return ChoiceChip(
                          label: Text(cat),
                          selected: selected,
                          onSelected: (_) =>
                              setState(() => _selectedCategory = cat),
                          selectedColor: const Color(0xFF0284C7),
                          labelStyle: TextStyle(
                            color: selected
                                ? Colors.white
                                : const Color(0xFF334155),
                            fontWeight: FontWeight.w600,
                            fontSize: 12.5,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

            // Danh sách ghi chú từ StreamBuilder
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.note_add_outlined,
                              size: 64, color: Colors.blueGrey.shade300),
                          const SizedBox(height: 12),
                          Text(
                            allNotes.isEmpty
                                ? 'Chưa có ghi chú nào trên Cloud Firestore'
                                : 'Không tìm thấy ghi chú phù hợp',
                            style: TextStyle(
                              fontSize: 15,
                              color: Colors.blueGrey.shade600,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Nhấn nút "+ Thêm ghi chú" để tạo Document mới',
                            style: TextStyle(
                                fontSize: 13, color: Color(0xFF64748B)),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 88),
                      itemCount: filtered.length,
                      itemBuilder: (_, idx) {
                        final note = filtered[idx];
                        return NoteCard(
                          note: note,
                          onTap: () => _openEditor(note),
                          onTogglePin: () => widget.backend.togglePin(note),
                          onDelete: () => _confirmDelete(note),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _statChip(IconData icon, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 12.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
