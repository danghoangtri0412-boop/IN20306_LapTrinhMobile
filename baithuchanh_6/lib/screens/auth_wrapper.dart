import 'package:material_ui/material_ui.dart';
import 'package:baithuchanh_6/screens/login_screen.dart';
import 'package:baithuchanh_6/screens/profile_screen.dart';
import 'package:baithuchanh_6/screens/user_management_screen.dart';
import 'package:baithuchanh_6/services/user_services.dart';
import 'package:baithuchanh_6/models/user_models.dart';

class AuthWrapper extends StatelessWidget {
  AuthWrapper({super.key});

  final UserService _service = UserService();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: _service.authStateChanges,
      builder: (context, authSnapshot) {
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final user = authSnapshot.data;

        if (user == null) {
          return const LoginScreen();
        }

        return StreamBuilder<UserModel?>(
          stream: _service.getUserProfileStream(user.uid),
          builder: (context, profileSnapshot) {
            if (profileSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            if (profileSnapshot.hasError) {
              return Scaffold(
                body: Center(child: Text('Lỗi: ${profileSnapshot.error}')),
              );
            }

            final profile = profileSnapshot.data;

            if (profile == null) {
              return Scaffold(
                body: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Không tìm thấy hồ sơ tài khoản'),
                      ElevatedButton(
                        onPressed: () => _service.logout(),
                        child: const Text('Đăng xuất'),
                      ),
                    ],
                  ),
                ),
              );
            }

            if (profile.status == 'Blocked') {
              return Scaffold(
                body: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.block, color: Colors.red, size: 60),
                      const SizedBox(height: 15),
                      const Text('Tài khoản đã bị khóa'),
                      ElevatedButton(
                        onPressed: () => _service.logout(),
                        child: const Text('Đăng xuất'),
                      ),
                    ],
                  ),
                ),
              );
            }

            if (profile.role == 'Admin') {
              return const UserManagementScreen();
            }

            return const ProfileScreen();
          },
        );
      },
    );
  }
}
