import 'package:material_ui/material_ui.dart';
import 'package:baithuchanh_5/models/user_models.dart';
import 'package:baithuchanh_5/services/database_services.dart';
import 'package:uuid/uuid.dart';

class UserScreen extends StatefulWidget {
  const UserScreen({super.key});

  @override
  State<UserScreen> createState() => _UserScreenState();
}

class _UserScreenState extends State<UserScreen> {
  final _formKey = GlobalKey<FormState>();

  Future<List<UserModel>>? _usersFuture;

  @override
  void initState() {
    super.initState();
    loadUsers();
  }

  void loadUsers() {
    setState(() {
      _usersFuture = DatabaseService.instance.getUsers();
    });
  }

  void showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  void showUserForm({UserModel? user}) {
    final nameController = TextEditingController(text: user?.name ?? '');

    final emailController = TextEditingController(text: user?.email ?? '');

    final ageController = TextEditingController(
      text: user?.age.toString() ?? '',
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        user == null
                            ? 'Thêm người dùng'
                            : 'Cập nhật người dùng',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 20),

                      TextFormField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: 'Họ và tên',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.person),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Vui lòng nhập họ và tên';
                          }

                          if (value.trim().length < 2) {
                            return 'Họ tên phải có ít nhất 2 ký tự';
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 12),

                      TextFormField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.email),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Vui lòng nhập email';
                          }

                          final regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

                          if (!regex.hasMatch(value.trim())) {
                            return 'Email không hợp lệ';
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 12),

                      TextFormField(
                        controller: ageController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Tuổi',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.cake),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Vui lòng nhập tuổi';
                          }

                          final age = int.tryParse(value.trim());

                          if (age == null) {
                            return 'Tuổi phải là số nguyên';
                          }

                          if (age <= 0 || age > 120) {
                            return 'Tuổi phải từ 1 đến 120';
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 20),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () async {
                            if (!_formKey.currentState!.validate()) {
                              return;
                            }

                            try {
                              final name = nameController.text.trim();
                              final email = emailController.text.trim();
                              final age = int.parse(ageController.text.trim());

                              if (user == null) {
                                final newUser = UserModel(
                                  id: const Uuid().v4(),
                                  name: name,
                                  email: email,
                                  age: age,
                                );

                                await DatabaseService.instance.insertUser(
                                  newUser,
                                );
                              } else {
                                final updatedUser = UserModel(
                                  id: user.id,
                                  name: name,
                                  email: email,
                                  age: age,
                                );

                                await DatabaseService.instance.editUser(
                                  updatedUser,
                                );
                              }

                              if (!sheetContext.mounted) return;

                              Navigator.pop(sheetContext);

                              loadUsers();

                              showMessage(
                                user == null
                                    ? 'Thêm người dùng thành công!'
                                    : 'Cập nhật người dùng thành công!',
                              );
                            } catch (e) {
                              if (!sheetContext.mounted) return;

                              ScaffoldMessenger.of(sheetContext).showSnackBar(
                                SnackBar(
                                  content: Text('Thao tác thất bại: $e'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          },
                          child: Text(user == null ? 'Thêm' : 'Cập nhật'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      nameController.dispose();
      emailController.dispose();
      ageController.dispose();
    });
  }

  Future<void> deleteUser(String id) async {
    try {
      final result = await DatabaseService.instance.deleteUser(id);

      if (!mounted) return;

      if (result > 0) {
        loadUsers();
        showMessage('Xóa người dùng thành công!');
      } else {
        showMessage('Không tìm thấy người dùng cần xóa!', isError: true);
      }
    } catch (e) {
      if (!mounted) return;

      showMessage('Xóa thất bại: $e', isError: true);
    }
  }

  void confirmDelete(UserModel user) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Xác nhận xóa'),
          content: Text('Bạn có chắc muốn xóa ${user.name} không?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Hủy'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                deleteUser(user.id);
              },
              child: const Text('Xóa', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý người dùng'),
        centerTitle: true,
      ),
      body: FutureBuilder<List<UserModel>>(
        future: _usersFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Không thể tải dữ liệu'),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: loadUsers,
                    child: const Text('Thử lại'),
                  ),
                ],
              ),
            );
          }

          final userList = snapshot.data ?? [];

          if (userList.isEmpty) {
            return const Center(child: Text('Chưa có người dùng nào'));
          }

          return ListView.builder(
            itemCount: userList.length,
            itemBuilder: (context, index) {
              final user = userList[index];

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.person)),
                  title: Text(user.name),
                  subtitle: Text('${user.email}\nTuổi: ${user.age}'),
                  isThreeLine: true,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: () {
                          showUserForm(user: user);
                        },
                        icon: const Icon(Icons.edit, color: Colors.blue),
                      ),
                      IconButton(
                        onPressed: () {
                          confirmDelete(user);
                        },
                        icon: const Icon(Icons.delete, color: Colors.red),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showUserForm();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
