import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/note_item.dart';

/// Thẻ hiển thị 1 Document ghi chú từ Cloud Firestore (kèm ảnh Firebase Storage nếu có)
class NoteCard extends StatelessWidget {
  final NoteItem note;
  final VoidCallback onTap;
  final VoidCallback onTogglePin;
  final VoidCallback onDelete;

  const NoteCard({
    super.key,
    required this.note,
    required this.onTap,
    required this.onTogglePin,
    required this.onDelete,
  });

  Color _categoryColor(String category) {
    switch (category) {
      case 'Đồ án':
        return const Color(0xFFF57C00);
      case 'Học tập':
        return const Color(0xFF0284C7);
      case 'Công việc':
        return const Color(0xFF7C3AED);
      default:
        return const Color(0xFF059669);
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = _categoryColor(note.category);
    final timeStr = DateFormat('dd/MM/yyyy • HH:mm').format(note.updatedAt);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: note.isPinned
              ? accent.withValues(alpha: 0.55)
              : const Color(0xFFE2E8F0),
          width: note.isPinned ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Dòng tiêu đề + danh mục + nút ghim / xóa
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 4,
                    height: 36,
                    decoration: BoxDecoration(
                      color: accent,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          note.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F172A),
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                note.category,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: accent,
                                ),
                              ),
                            ),
                            if (note.hasImage) ...[
                              const SizedBox(width: 6),
                              const Icon(
                                Icons.image_rounded,
                                size: 15,
                                color: Color(0xFF7C3AED),
                              ),
                              const SizedBox(width: 2),
                              const Text(
                                'Storage',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF7C3AED),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: note.isPinned ? 'Bỏ ghim' : 'Ghim lên đầu',
                    onPressed: onTogglePin,
                    icon: Icon(
                      note.isPinned
                          ? Icons.push_pin_rounded
                          : Icons.push_pin_outlined,
                      size: 20,
                      color: note.isPinned ? accent : Colors.blueGrey.shade400,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Xóa ghi chú',
                    onPressed: onDelete,
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      size: 20,
                      color: Colors.red.shade400,
                    ),
                  ),
                ],
              ),

              if (note.content.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  note.content,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF475569),
                    height: 1.4,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],

              // Ảnh đính kèm từ Firebase Storage (hoặc local bytes ở Demo Mode)
              if (note.hasImage) ...[
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    height: 150,
                    width: double.infinity,
                    child: note.localImageBytes != null
                        ? Image.memory(
                            note.localImageBytes!,
                            fit: BoxFit.cover,
                          )
                        : Image.network(
                            note.imageUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Container(
                              color: const Color(0xFFF1F5F9),
                              alignment: Alignment.center,
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.broken_image_outlined,
                                      color: Colors.grey),
                                  SizedBox(width: 6),
                                  Text('Không tải được ảnh từ Storage'),
                                ],
                              ),
                            ),
                          ),
                  ),
                ),
              ],

              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(Icons.access_time_rounded,
                      size: 14, color: Colors.blueGrey.shade400),
                  const SizedBox(width: 4),
                  Text(
                    timeStr,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: Colors.blueGrey.shade500,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'ID: ${note.id.length > 14 ? '${note.id.substring(0, 14)}…' : note.id}',
                    style: TextStyle(
                      fontSize: 11,
                      fontFamily: 'monospace',
                      color: Colors.blueGrey.shade400,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
