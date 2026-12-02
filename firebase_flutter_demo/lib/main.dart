import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'package:flutter/material.dart';
import 'firebase_options.dart';
import 'models/app_user.dart';
import 'screens/auth_screen.dart';
import 'screens/home_screen.dart';
import 'services/backend_service.dart';
import 'services/demo_mock_service.dart';

/// Bật = true để sử dụng Firebase Storage Emulator cục bộ (cổng 9199)
/// Giúp chạy thật 100% FirebaseStorage SDK hoàn toàn MIỄN PHÍ (không cần nâng cấp Blaze),
/// trong khi Authentication và Cloud Firestore vẫn kết nối trực tiếp lên Firebase Cloud!
const bool kUseStorageEmulator = true;
const int kStorageEmulatorPort = 9199;

/// ============================================================================
/// CHƯƠNG 5.1.2: KẾT NỐI & KHỞI TẠO FIREBASE TRONG ỨNG DỤNG FLUTTER
/// 1. Gọi WidgetsFlutterBinding.ensureInitialized() trước các tác vụ bất đồng bộ
/// 2. Khởi tạo Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)
/// 3. Kết nối FirebaseStorage với Storage Emulator (nếu kUseStorageEmulator = true)
/// 4. Fallback an toàn sang DemoMockBackendService nếu chưa cấu hình khóa thật
/// ============================================================================
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  late final BackendService backend;

  if (DefaultFirebaseOptions.isConfigured) {
    try {
      final app = await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );

      if (kUseStorageEmulator) {
        final emulatorHost = (!kIsWeb &&
                defaultTargetPlatform == TargetPlatform.android)
            ? '10.0.2.2' // Địa chỉ localhost của máy tính nhìn từ Android Emulator
            : '127.0.0.1';
        await FirebaseStorage.instance
            .useStorageEmulator(emulatorHost, kStorageEmulatorPort);
        debugPrint(
          'Firebase Storage Emulator connected at $emulatorHost:$kStorageEmulatorPort',
        );
      }

      backend = FirebaseBackendService(
        projectId: app.options.projectId,
        useStorageEmulator: kUseStorageEmulator,
      );
    } catch (e) {
      debugPrint(
          'Không thể kết nối Firebase Live ($e) -> Chuyển sang Demo Mode.');
      backend = DemoMockBackendService();
    }
  } else {
    backend = DemoMockBackendService();
  }

  runApp(EduCloudApp(backend: backend));
}

class EduCloudApp extends StatelessWidget {
  final BackendService backend;
  const EduCloudApp({super.key, required this.backend});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EduCloud Notes • Chương 5 Firebase & Flutter',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFF57C00),
          primary: const Color(0xFFF57C00),
          secondary: const Color(0xFF0284C7),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF8FAFC),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFF57C00), width: 2),
          ),
        ),
      ),
      // Lắng nghe trạng thái xác thực thời gian thực (Mục 5.2.2)
      home: StreamBuilder<AppUser?>(
        stream: backend.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          final user = snapshot.data;
          if (user == null) {
            return AuthScreen(backend: backend);
          }
          return HomeScreen(backend: backend, user: user);
        },
      ),
    );
  }
}
