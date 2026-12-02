import 'package:flutter/material.dart';
import '../services/backend_service.dart';

/// Thanh trạng thái hiển thị chế độ kết nối Firebase (Live Cloud hay Offline Demo)
class ModeBanner extends StatelessWidget {
  final BackendService backend;
  const ModeBanner({super.key, required this.backend});

  @override
  Widget build(BuildContext context) {
    final isLive = backend.isFirebaseLive;
    final bgColor = isLive ? const Color(0xFFD1FAE5) : const Color(0xFFFFF3E0);
    final accentColor =
        isLive ? const Color(0xFF047857) : const Color(0xFFE65100);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: bgColor,
        border: Border(
          bottom: BorderSide(color: accentColor.withValues(alpha: 0.25)),
        ),
      ),
      child: Row(
        children: [
          Icon(
            isLive ? Icons.cloud_done_rounded : Icons.science_rounded,
            size: 18,
            color: accentColor,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              isLive
                  ? 'Firebase Live Connected • ${backend.projectInfo}'
                  : 'Demo Mode (Mô phỏng Firebase Offline) • Sẵn sàng thuyết trình',
              style: TextStyle(
                color: accentColor,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          InkWell(
            onTap: () => _showInfoDialog(context, isLive),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              child: Text(
                'Chi tiết',
                style: TextStyle(
                  color: accentColor,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showInfoDialog(BuildContext context, bool isLive) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Icon(
              isLive ? Icons.cloud_done : Icons.info_outline,
              color: isLive ? Colors.teal : Colors.deepOrange,
            ),
            const SizedBox(width: 10),
            const Text('Trạng thái Firebase SDK'),
          ],
        ),
        content: Text(
          isLive
              ? 'Ứng dụng đang kết nối trực tiếp tới Google Firebase Cloud '
                  '(Authentication, Cloud Firestore, Firebase Storage).\n\n'
                  '${backend.projectInfo}'
              : 'Ứng dụng đang chạy ở Chế độ Demo Nội bộ (do chưa gắn tệp '
                  'google-services.json / cấu hình firebase_options.dart thật).\n\n'
                  'Mọi tính năng Auth, Firestore Real-time Stream và Storage Upload '
                  'Progress vẫn hoạt động đầy đủ để bạn thuyết trình.\n\n'
                  'Để chuyển sang Firebase Live Cloud:\n'
                  '1. Chạy lệnh: flutterfire configure\n'
                  '2. Đặt google-services.json vào android/app/\n'
                  '3. Khởi động lại ứng dụng!',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Đã hiểu'),
          ),
        ],
      ),
    );
  }
}
