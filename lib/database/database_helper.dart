import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('sentix.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getApplicationDocumentsDirectory();
    final path = join(dbPath.path, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const textTypeNullable = 'TEXT';
    
    // Table: user_profile (preferences and display name)
    await db.execute('''
CREATE TABLE user_profile (
  id $idType,
  display_name $textType,
  preferences $textTypeNullable
)
''');

    // Table: watchlist (pinned stock tickers)
    await db.execute('''
CREATE TABLE watchlist (
  id $idType,
  ticker $textType UNIQUE
)
''');
  }

  Future<void> close() async {
    final db = await instance.database;
    db.close();
  }

  // --- USER PROFILE CRUD ---

  /// Inserts or updates the user display name in the database.
  Future<void> saveUserProfile(String displayName) async {
    final db = await database;
    final List<Map<String, dynamic>> existing = await db.query(
      'user_profile',
      limit: 1,
    );

    if (existing.isNotEmpty) {
      await db.update(
        'user_profile',
        {'display_name': displayName},
        where: 'id = ?',
        whereArgs: [existing.first['id']],
      );
    } else {
      await db.insert('user_profile', {
        'display_name': displayName,
      });
    }
  }

  /// Retrieves the saved user display name from the database.
  Future<String?> getUserProfileName() async {
    final db = await database;
    final List<Map<String, dynamic>> result = await db.query(
      'user_profile',
      columns: ['display_name'],
      limit: 1,
    );

    if (result.isNotEmpty && result.first['display_name'] != null) {
      return result.first['display_name'] as String;
    }
    return null;
  }
}

