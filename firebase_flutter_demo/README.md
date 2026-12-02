# EduCloud Notes — Ứng dụng Demo Chương 5: Firebase & Android (Flutter + Dart)

Ứng dụng quản lý ghi chú & hình ảnh đám mây minh họa trọn vẹn 4 nội dung cốt lõi của **Chương 5: Firebase and Android** trong môn **Phát triển Ứng dụng Di động (Flutter & Dart)**:

| Mục đề cương | Dịch vụ Firebase | Tệp mã nguồn minh họa |
|---|---|---|
| **5.1** Khái niệm, Cấu hình & Kết nối Firebase | `firebase_core`, `FlutterFire CLI` | `lib/main.dart`, `lib/firebase_options.dart`, `android/app/build.gradle.kts` |
| **5.2** Xác thực người dùng | `firebase_auth` | `lib/screens/auth_screen.dart`, `lib/services/backend_service.dart` |
| **5.3** Cơ sở dữ liệu Cloud Firestore | `cloud_firestore` | `lib/screens/home_screen.dart`, `lib/models/note_item.dart`, `firestore.rules` |
| **5.4** Lưu trữ tệp tin Firebase Storage | `firebase_storage`, `image_picker` | `lib/screens/note_editor_screen.dart`, `lib/screens/profile_inspector_screen.dart`, `storage.rules` |

---

## 1. Chạy Demo ngay lập tức (Không cần cấu hình trước)

Ứng dụng tích hợp sẵn **Chế độ Demo Nội bộ (Offline Sandbox Mode)** giúp bạn chạy mượt mà ngay trên **Android Emulator, Chrome hoặc Windows Desktop** để thuyết trình mà không lo lỗi mạng hay thiếu `google-services.json`:

```powershell
cd e:\LuuDuLieuSinhVien\KHOA\firebase_flutter_demo
flutter pub get
flutter run -d chrome      # Hoặc: flutter run -d windows / flutter run (Android)
```

- Tài khoản dựng sẵn ở Demo Mode: `sinhvien@edu.vn` / mật khẩu `123456` (có nút **"Điền nhanh tài khoản Demo"** ngay trên màn hình đăng nhập).
- Có thể thử **Đăng ký tài khoản mới**, **Thêm/Sửa/Ghim/Xóa ghi chú real-time**, **Chọn ảnh & xem thanh tiến trình Upload Firebase Storage**, và mở tab **Hồ sơ & Inspector** để trình bày kiến trúc trước giảng viên!

---

## 2. Kết nối với Firebase Project thật (Firebase Cloud Live Mode)

Xem hướng dẫn từng bước chi tiết tại tệp [SETUP_FIREBASE.md](SETUP_FIREBASE.md). Chỉ cần chạy `flutterfire configure` là ứng dụng tự động nhận cấu hình thật và chuyển sang chế độ **Firebase Live Connected** (thanh banner chuyển màu xanh ngọc)!
