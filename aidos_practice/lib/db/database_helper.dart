import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

/// Модель пользователя
class User {
  final int id;
  final String username;
  final String password;
  final String role;

  User({
    required this.id,
    required this.username,
    required this.password,
    required this.role,
  });

  bool get isAdmin => role == 'admin';

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] as int,
      username: map['username'] as String,
      password: map['password'] as String,
      role: map['role'] as String,
    );
  }
}

/// Модель традиции
class Tradition {
  final int? id;
  final String title;
  final String description;
  final String imagePath;

  Tradition({
    this.id,
    required this.title,
    required this.description,
    required this.imagePath,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'imagePath': imagePath,
    };
  }

  factory Tradition.fromMap(Map<String, dynamic> map) {
    return Tradition(
      id: map['id'] as int?,
      title: map['title'] as String,
      description: map['description'] as String,
      imagePath: map['imagePath'] as String,
    );
  }
}

/// Основной класс работы с базой данных
class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  // Геттер для инициализации/получения базы
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('traditions.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future _createDB(Database db, int version) async {
    // Таблица пользователей
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        role TEXT NOT NULL
      );
    ''');

    // Таблица традиций
    await db.execute('''
      CREATE TABLE traditions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        imagePath TEXT
      );
    ''');

    // Добавляем дефолтного администратора
    await db.insert(
      'users',
      {
        'username': 'admin',
        'password': 'admin123',
        'role': 'admin',
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  /// Обновление схемы БД (заготовка на будущее)
  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < newVersion) {
      // пример: await db.execute('ALTER TABLE traditions ADD COLUMN date TEXT;');
    }
  }

  // ==================== USERS ====================

  /// Регистрация нового пользователя
  Future<void> registerUser(String username, String password, String role) async {
    final db = await instance.database;

    final existing = await db.query(
      'users',
      where: 'username = ?',
      whereArgs: [username],
    );

    if (existing.isNotEmpty) {
      throw Exception('Пользователь уже существует');
    }

    await db.insert('users', {
      'username': username,
      'password': password,
      'role': role,
    });
  }

  /// Авторизация пользователя
  Future<User?> getUser(String username, String password) async {
    final db = await instance.database;
    final result = await db.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );

    if (result.isNotEmpty) {
      return User.fromMap(result.first);
    }
    return null;
  }

  // ==================== TRADITIONS ====================

  /// Получить все традиции
  Future<List<Tradition>> getAllTraditions() async {
    final db = await instance.database;
    final result = await db.query('traditions');
    return result.map((e) => Tradition.fromMap(e)).toList();
  }

  /// Добавить традицию
  Future<int> insertTradition(Tradition tradition) async {
    final db = await instance.database;
    return await db.insert('traditions', tradition.toMap());
  }

  /// Удалить традицию
  Future<int> deleteTradition(int id) async {
    final db = await instance.database;
    return await db.delete(
      'traditions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Закрыть соединение с БД
  Future close() async {
    final db = _database;
    if (db != null) {
      await db.close();
    }
  }
}
