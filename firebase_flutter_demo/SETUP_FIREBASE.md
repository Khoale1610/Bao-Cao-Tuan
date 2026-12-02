# Trạng thái Kết nối Firebase — Dự án `educloud-notes-demo` (Cách 2 — Miễn phí 100%)

## Trạng thái hoàn thành (TẤT CẢ ĐÃ CẤU HÌNH XONG 100%)
- [x] **Bước 1 — Firebase Console (`educloud-notes-demo`):**
  - Authentication → **Email/Password** đã **Enabled**.
  - Cloud Firestore `(default)` → đã **Publish** toàn bộ quy tắc bảo mật từ `firestore.rules`.
  - Đã đăng ký cả **EduCloud Web** và **EduCloud Android** (`com.educloud.firebase_flutter_demo`).
- [x] **Bước 2 — Cấu hình trong mã nguồn Flutter:**
  - Đã gắn khóa thật của `educloud-notes-demo` vào `lib/firebase_options.dart` (`isConfigured => true`).
  - Đã đặt `android/app/google-services.json` và cấu hình Gradle (`minSdk >= 23`).
- [x] **Bước 3 — Firebase Storage Emulator (thay cho gói Blaze trả phí):**
  - Đã cấu hình `firebase.json`, `.firebaserc`, `storage.rules` và script `start_storage_emulator.ps1` (tự dùng OpenJDK 21 của Android Studio).
  - Đã tải sẵn runtime cache — khởi động lại chỉ mất ~2–3 giây.

---

## Cách chạy Demo nhanh nhất (Chỉ 1 lệnh duy nhất!)

> **LƯU Ý QUAN TRỌNG:** Khi chạy `flutter run`, **KHÔNG chọn `[1]: Windows`** vì Firebase trên Windows phải tải & biên dịch thư viện C++ (`firebase_cpp_sdk_windows`) bằng CMake rất lâu (5–10 phút). Hãy luôn chạy trên **Chrome (`-d chrome`)** hoặc **Android Emulator**!

### Cách A — Chạy bằng 1 lệnh trên Chrome *(Khuyên dùng khi thuyết trình)*:
```powershell
cd e:\LuuDuLieuSinhVien\KHOA\firebase_flutter_demo
.\run_demo_chrome.ps1
```
Script này tự kiểm tra & bật **Firebase Storage Emulator** (nếu chưa bật) rồi mở thẳng app trên Chrome trong ~10–15 giây!

### Cách B — Chạy trên máy ảo Android (Android Emulator):
1. Mở **Android Studio → Device Manager → Start** một máy ảo Android.
2. Bật Storage Emulator (nếu chưa bật):
   ```powershell
   .\start_storage_emulator.ps1
   ```
3. Chạy app trên Android:
   ```powershell
   flutter run
   ```
   *(Chọn số tương ứng với máy ảo Android, không chọn Windows).*

---

## Đường dẫn kiểm tra trực tiếp khi thuyết trình
- **Firebase Authentication & Cloud Firestore (Cloud thật):** https://console.firebase.google.com/project/educloud-notes-demo
- **Firebase Storage Emulator UI (xem ảnh vừa tải lên):** http://127.0.0.1:4000/storage
