import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  // 1. Private Constructor & Singleton Instance
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  // 2. Database Getter
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('safe_queue.db');
    return _database!;
  }

  // 3. Initialize the Database
  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2, // Bump version to trigger migration
      onCreate: _createDB,
      onUpgrade: _upgradeDB, // Add upgrade handler
    );
  }

  // 4. Create Tables (Tickets & Cached Centers)
  Future _createDB(Database db, int version) async {
    // Ticket Table: Stores the user's current active queue position
    await db.execute('''
      CREATE TABLE tickets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        ticketId TEXT NOT NULL,
        centreName TEXT NOT NULL,
        tokenNumber INTEGER NOT NULL,
        status TEXT NOT NULL,
        timestamp TEXT NOT NULL,
        service TEXT,
        time TEXT
      )
    ''');
  }

  // Add this method for migration
  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Add missing columns if not present
      await db.execute('ALTER TABLE tickets ADD COLUMN service TEXT;');
      await db.execute('ALTER TABLE tickets ADD COLUMN time TEXT;');
    }
  }

  // 5. CRUD Operations
  
  // Save a new ticket locally
  Future<int> saveTicket(Map<String, dynamic> ticket) async {
    final db = await instance.database;
    return await db.insert('tickets', ticket);
  }

  // Get the active ticket (Status: 'waiting' or 'serving')
  Future<Map<String, dynamic>?> getActiveTicket() async {
    final db = await instance.database;
    final result = await db.query(
      'tickets',
      where: 'status != ?',
      whereArgs: ['completed'],
      limit: 1,
    );
    return result.isNotEmpty ? result.first : null;
  }

  // Update ticket status
  Future<int> updateTicketStatus(String ticketId, String status) async {
    final db = await instance.database;
    return await db.update(
      'tickets',
      {'status': status},
      where: 'ticketId = ?',
      whereArgs: [ticketId],
    );
  }

  // Delete a ticket by ticketId
  Future<int> deleteTicket(String ticketId) async {
    final db = await instance.database;
    return await db.delete(
      'tickets',
      where: 'ticketId = ?',
      whereArgs: [ticketId],
    );
  }

  // Close Database
  Future close() async {
    final db = await instance.database;
    db.close();
  }
}