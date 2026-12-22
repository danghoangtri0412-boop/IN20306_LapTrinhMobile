import 'package:material_ui/material_ui.dart';
import 'package:baithuchanh_6/models/user_models.dart';
import 'package:baithuchanh_6/services/user_services.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  final _service = UserService();

  Future<void> _updateStatus(UserModel user) async {
    String status = user.status == 'Active' ? 'Blocked' : 'Active';

    try {
      await _service.updateUserStatus(user.id, status);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            status == 'Active'
                ? 'Mở khóa tài khoản thành công'
                : 'Khóa tài khoản thành công',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Lỗi: $e')));
    }
  }

  Future<void> _updateRole(UserModel user) async {
    String role = user.role == 'Admin' ? 'User' : 'Admin';

    try {
      await _service.updateUserRole(user.id, role);

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Đã đổi vai trò thành $role')));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Lỗi: $e')));
    }
  }

  Future<void> _deleteUser(UserModel user) async {
    bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa người dùng'),
        content: Text('Bạn có chắc muốn xóa ${user.fullName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await _service.deleteUser(user.id);

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Xóa hồ sơ thành công')));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Lỗi: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý người dùng'),
        actions: [
          IconButton(
            onPressed: () async => await _service.logout(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: StreamBuilder<List<UserModel>>(
        stream: _service.getAllUsersStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Lỗi: ${snapshot.error}'));
          }

          final users = snapshot.data ?? [];

          if (users.isEmpty) {
            return const Center(child: Text('Chưa có người dùng nào'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index];
              final isCurrentUser = user.id == _service.currentUser?.uid;

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            child: Text(
                              user.fullName.isNotEmpty
                                  ? user.fullName[0].toUpperCase()
                                  : '?',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user.fullName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                Text(user.email),
                                Text('Điện thoại: ${user.phone}'),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Chip(
                            label: Text(user.role),
                            backgroundColor: user.role == 'Admin'
                                ? Colors.orange.shade100
                                : Colors.blue.shade100,
                          ),
                          Chip(
                            label: Text(user.status),
                            backgroundColor: user.status == 'Active'
                                ? Colors.green.shade100
                                : Colors.red.shade100,
                          ),
                        ],
                      ),
                      Wrap(
                        alignment: WrapAlignment.end,
                        children: [
                          IconButton(
                            tooltip: 'Đổi vai trò',
                            onPressed: isCurrentUser
                                ? null
                                : () => _updateRole(user),
                            icon: const Icon(Icons.admin_panel_settings),
                          ),
                          IconButton(
                            tooltip: 'Khóa/Mở khóa',
                            onPressed: isCurrentUser
                                ? null
                                : () => _updateStatus(user),
                            icon: Icon(
                              user.status == 'Active'
                                  ? Icons.lock
                                  : Icons.lock_open,
                              color: Colors.orange,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Xóa hồ sơ',
                            onPressed: isCurrentUser
                                ? null
                                : () => _deleteUser(user),
                            icon: const Icon(Icons.delete, color: Colors.red),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
