import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import '../models/user.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;
  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('ponto.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dir = await getApplicationDocumentsDirectory();
    final path = join(dir.path, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
    CREATE TABLE users (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      full_name TEXT NOT NULL,
      cpf TEXT NOT NULL UNIQUE,
      password TEXT NOT NULL,
      is_admin INTEGER NOT NULL DEFAULT 0
    );
    ''');

    await db.execute('''
    CREATE TABLE punches (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      user_id INTEGER NOT NULL,
      type TEXT NOT NULL,
      ts INTEGER NOT NULL,
      FOREIGN KEY(user_id) REFERENCES users(id)
    );
    ''');
  }

  String _hash(String input) {
    return sha256.convert(utf8.encode(input)).toString();
  }

  Future<void> ensureAdmin() async {
    final db = await database;
    final email = 'rogeriosfelicio@gmail.com';
    final adminPass = '7285Rog@';
    // store admin as user with cpf=email
    final res = await db.query('users', where: 'cpf = ?', whereArgs: [email]);
    if (res.isEmpty) {
      await db.insert('users', {
        'full_name': 'Administrador',
        'cpf': email,
        'password': _hash(adminPass),
        'is_admin': 1
      });
    }
  }

  Future<int> createUser(User u) async {
    final db = await database;
    final map = u.toMap();
    map['password'] = _hash(u.password);
    return await db.insert('users', map);
  }

  Future<User?> getUserByCpf(String cpf) async {
    final db = await database;
    final res = await db.query('users', where: 'cpf = ?', whereArgs: [cpf]);
    if (res.isNotEmpty) return User.fromMap(res.first);
    return null;
  }

  Future<int> countNonAdminUsers() async {
    final db = await database;
    final res = await db.rawQuery('SELECT COUNT(*) as c FROM users WHERE is_admin = 0');
    return Sqflite.firstIntValue(res) ?? 0;
  }

  Future<User?> authenticateByCpf(String cpf, String password) async {
    final u = await getUserByCpf(cpf);
    if (u == null) return null;
    if (u.password == _hash(password)) return u;
    return null;
  }

  Future<int> addPunch(int userId, String type, int ts) async {
    final db = await database;
    return await db.insert('punches', {'user_id': userId, 'type': type, 'ts': ts});
  }

  Future<List<Map<String, dynamic>>> getPunchesForUserOnDate(int userId, DateTime date) async {
    final db = await database;
    final start = DateTime(date.year, date.month, date.day).millisecondsSinceEpoch;
    final end = DateTime(date.year, date.month, date.day, 23, 59, 59).millisecondsSinceEpoch;
    return await db.query('punches', where: 'user_id = ? AND ts BETWEEN ? AND ?', whereArgs: [userId, start, end], orderBy: 'ts ASC');
  }
}
