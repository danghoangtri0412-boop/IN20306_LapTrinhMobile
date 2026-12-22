import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:baithuchanh_6/models/user_models.dart';

class UserService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref();

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<void> registerUser({
    required String fullName,
    required String email,
    required String password,
    required String phone,
  }) async {
    UserCredential credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    User? user = credential.user;

    if (user != null) {
      await user.updateDisplayName(fullName);

      UserModel newUser = UserModel(
        id: user.uid,
        fullName: fullName,
        email: email.trim(),
        phone: phone,
        role: 'User',
        status: 'Active',
        createdAt: DateTime.now().toIso8601String(),
      );

      await _dbRef.child('users/${user.uid}').set(newUser.toMap());
    }
  }

  Future<void> loginUser({
    required String email,
    required String password,
  }) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    User? user = _auth.currentUser;

    if (user != null) {
      DatabaseEvent event = await _dbRef.child('users/${user.uid}').once();

      if (event.snapshot.value == null) {
        await _auth.signOut();
        throw Exception('Không tìm thấy hồ sơ người dùng');
      }

      Map<dynamic, dynamic> data = Map<dynamic, dynamic>.from(
        event.snapshot.value as Map,
      );

      if (data['status'] == 'Blocked') {
        await _auth.signOut();
        throw Exception('Tài khoản đã bị khóa');
      }
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> changePassword(String password) async {
    if (_auth.currentUser == null) {
      throw Exception('Chưa đăng nhập');
    }

    await _auth.currentUser!.updatePassword(password);
  }

  Future<UserModel?> getUserProfile(String uid) async {
    DatabaseEvent event = await _dbRef.child('users/$uid').once();

    if (event.snapshot.value == null) return null;

    return UserModel.fromMap(
      uid,
      Map<dynamic, dynamic>.from(event.snapshot.value as Map),
    );
  }

  Stream<UserModel?> getUserProfileStream(String uid) {
    return _dbRef.child('users/$uid').onValue.map((event) {
      if (event.snapshot.value == null) return null;

      return UserModel.fromMap(
        uid,
        Map<dynamic, dynamic>.from(event.snapshot.value as Map),
      );
    });
  }

  Stream<List<UserModel>> getAllUsersStream() {
    return _dbRef.child('users').onValue.map((event) {
      List<UserModel> users = [];

      if (event.snapshot.value != null) {
        Map<dynamic, dynamic> data = Map<dynamic, dynamic>.from(
          event.snapshot.value as Map,
        );

        data.forEach((key, value) {
          users.add(
            UserModel.fromMap(
              key.toString(),
              Map<dynamic, dynamic>.from(value as Map),
            ),
          );
        });
      }

      return users;
    });
  }

  Future<void> updateProfile({
    required String fullName,
    required String phone,
  }) async {
    User? user = _auth.currentUser;

    if (user == null) throw Exception('Chưa đăng nhập');

    await _dbRef.child('users/${user.uid}').update({
      'fullName': fullName,
      'phone': phone,
    });

    await user.updateDisplayName(fullName);
  }

  Future<void> updateUserStatus(String uid, String status) async {
    await _dbRef.child('users/$uid').update({'status': status});
  }

  Future<void> updateUserRole(String uid, String role) async {
    await _dbRef.child('users/$uid').update({'role': role});
  }

  Future<void> deleteUser(String uid) async {
    if (uid == _auth.currentUser?.uid) {
      throw Exception('Không thể tự xóa tài khoản đang đăng nhập');
    }

    await _dbRef.child('users/$uid').remove();
  }
}
