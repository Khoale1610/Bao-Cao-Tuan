import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_flutter_demo/main.dart';
import 'package:firebase_flutter_demo/services/demo_mock_service.dart';

void main() {
  testWidgets('EduCloud Notes demo login & Firestore real-time flow test',
      (WidgetTester tester) async {
    final mockBackend = DemoMockBackendService();
    await tester.pumpWidget(EduCloudApp(backend: mockBackend));
    await tester.pumpAndSettle();

    // Kiểm tra màn hình đăng nhập hiển thị đúng
    expect(find.text('EduCloud Notes'), findsOneWidget);
    expect(find.text('ĐĂNG NHẬP FIREBASE'), findsOneWidget);

    // Cuộn tới nút điền nhanh tài khoản demo và nhấn
    final quickFillBtn = find.textContaining('Điền nhanh tài khoản Demo');
    await tester.ensureVisible(quickFillBtn);
    await tester.pumpAndSettle();
    await tester.tap(quickFillBtn);
    await tester.pumpAndSettle();

    // Nhấn Đăng nhập
    final loginBtn = find.text('ĐĂNG NHẬP FIREBASE');
    await tester.ensureVisible(loginBtn);
    await tester.pumpAndSettle();
    await tester.tap(loginBtn);
    await tester.pumpAndSettle(const Duration(seconds: 2));

    // Xác minh chuyển sang màn hình Cloud Firestore Notes thành công
    expect(find.text('EduCloud Firestore'), findsOneWidget);
    expect(find.text('5.1 Cấu hình & Kết nối Firebase Android'), findsOneWidget);

    // Chuyển sang tab Hồ sơ & Inspector để kiểm tra thông tin Firebase
    await tester.tap(find.text('Hồ sơ & Inspector'));
    await tester.pumpAndSettle();
    expect(find.text('Firebase Inspector'), findsOneWidget);
    expect(find.text('Nguyễn Văn Khoa'), findsOneWidget);
  });
}
