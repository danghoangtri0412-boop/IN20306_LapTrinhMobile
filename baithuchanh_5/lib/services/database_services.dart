import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:baithuchanh_5/models/user_models.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._internal();

  factory DatabaseService() {
    return instance;
  }

  DatabaseService._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await initDatabase();
    return _database!;
  }

  Future<Database> initDatabase() async {
    String path = join(await getDatabasesPath(), 'users.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE Users (
            id TEXT PRIMARY KEY,
            name TEXT,
            email TEXT,
            age INTEGER
          )
        ''');
      },
    );
  }

  Future<int> insertUser(UserModel user) async {
    try {
      final db = await database;

      return await db.insert('Users', user.toMap());
    } catch (e) {
      print('Lỗi thêm người dùng: $e');
      rethrow;
    }
  }

  Future<List<UserModel>> getUsers() async {
    try {
      final db = await database;

      final maps = await db.query('Users');

      return maps.map((e) => UserModel.fromJson(e)).toList();
    } catch (e) {
      print('Lỗi lấy danh sách: $e');
      rethrow;
    }
  }

  Future<int> editUser(UserModel user) async {
    try {
      final db = await database;

      return await db.update(
        'Users',
        user.toMap(),
        where: 'id = ?',
        whereArgs: [user.id],
      );
    } catch (e) {
      print('Lỗi cập nhật người dùng: $e');
      rethrow;
    }
  }

  Future<int> deleteUser(String id) async {
    try {
      final db = await database;

      return await db.delete('Users', where: 'id = ?', whereArgs: [id]);
    } catch (e) {
      print('Lỗi xóa người dùng: $e');
      rethrow;
    }
  }
}
