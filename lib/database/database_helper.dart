import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  // Singleton: فقط یک نمونه دیتابیس در اپلیکیشن وجود دارد
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  // دسترسی به دیتابیس
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('tasks.db'); // نام فایل دیتابیس
    return _database!;
  }

  // ایجاد یا باز کردن دیتابیس
  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath(); // مسیر پیش‌فرض دیتابیس
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  // ساخت جدول
  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE tasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT NOT NULL
      )
    ''');
  }

  // --------------------
  // متدهای CRUD
  // --------------------

  // اضافه کردن کار جدید
  Future<int> insertTask(Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.insert('tasks', row);
  }

  // گرفتن همه کارها
  Future<List<Map<String, dynamic>>> getTasks() async {
    final db = await instance.database;
    return await db.query('tasks');
  }

  // حذف کار
  Future<int> deleteTask(int id) async {
    final db = await instance.database;
    return await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }

  // ویرایش کار
  Future<int> updateTask(Map<String, dynamic> row) async {
    final db = await instance.database;
    int id = row['id'];
    return await db.update('tasks', row, where: 'id = ?', whereArgs: [id]);
  }
}
