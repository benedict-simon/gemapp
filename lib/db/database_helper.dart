import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/transaction_model.dart';
import '../models/note_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  static Database? _db;

  DatabaseHelper._internal();

  Future<Database> get database async {
    _db ??= await _initDB();
    return _db!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'transactions.db');
    return await openDatabase(
      path,
      version: 4,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        type INTEGER NOT NULL,
        customer_name TEXT,
        total REAL NOT NULL,
        created_at TEXT NOT NULL,
        paid_at TEXT,
        edited_at TEXT,
        claimed_at TEXT,
        status INTEGER NOT NULL DEFAULT 0,
        print_type INTEGER,
        gcash_type INTEGER,
        charge REAL,
        description TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE notes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        content TEXT NOT NULL,
        tags TEXT NOT NULL DEFAULT '[]',
        created_at TEXT NOT NULL,
        edited_at TEXT NOT NULL
      )
    ''');
  }

  // SAFE MIGRATIONS
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE transactions ADD COLUMN edited_at TEXT');
    }
    if (oldVersion < 3) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS notes (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          title TEXT NOT NULL,
          content TEXT NOT NULL,
          tags TEXT NOT NULL DEFAULT '[]',
          created_at TEXT NOT NULL,
          edited_at TEXT NOT NULL
        )
      ''');
    }
    if (oldVersion < 4) {
      await db.execute('ALTER TABLE transactions ADD COLUMN claimed_at TEXT');
    }
  }

  Future<int> insertTransaction(TransactionModel t) async {
    final db = await database;
    return await db.insert('transactions', t.toMap());
  }

  Future<List<TransactionModel>> getAllTransactions() async {
    final db = await database;
    final maps = await db.query('transactions', orderBy: 'created_at DESC');
    return maps.map((m) => TransactionModel.fromMap(m)).toList();
  }

  // TODAY: created_at only
  Future<List<TransactionModel>> getTodayTransactions() async {
    final db = await database;
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day).toIso8601String();
    final end = DateTime(now.year, now.month, now.day, 23, 59, 59).toIso8601String();

    final maps = await db.query(
      'transactions',
      where: 'created_at >= ? AND created_at <= ?',
      whereArgs: [start, end],
      orderBy: 'created_at DESC',
    );
    return maps.map((m) => TransactionModel.fromMap(m)).toList();
  }

  // ARCHIVE: created before today
  Future<List<TransactionModel>> getArchivedTransactions() async {
    final db = await database;
    final now = DateTime.now();
    final startOfToday = DateTime(now.year, now.month, now.day).toIso8601String();

    final maps = await db.query(
      'transactions',
      where: 'created_at < ?',
      whereArgs: [startOfToday],
      orderBy: 'created_at DESC',
    );
    return maps.map((m) => TransactionModel.fromMap(m)).toList();
  }

  // UNPAID ONLY
  Future<List<TransactionModel>> getUnpaidTransactions() async {
    final db = await database;
    final maps = await db.query(
      'transactions',
      where: 'status = ?',
      whereArgs: [PaymentStatus.unpaid.index],
      orderBy: 'created_at DESC',
    );
    return maps.map((m) => TransactionModel.fromMap(m)).toList();
  }

  // UNCLAIMED CASH-OUT ONLY
  Future<List<TransactionModel>> getUnclaimedTransactions() async {
    final db = await database;
    final maps = await db.query(
      'transactions',
      where: 'status = ? AND gcash_type = ?',
      whereArgs: [PaymentStatus.unclaimed.index, GcashType.cashOut.index],
      orderBy: 'created_at DESC',
    );
    return maps.map((m) => TransactionModel.fromMap(m)).toList();
  }

  Future<int> updateTransaction(TransactionModel t) async {
    final db = await database;
    return await db.update(
      'transactions',
      t.toMap(),
      where: 'id = ?',
      whereArgs: [t.id],
    );
  }

  Future<int> deleteTransaction(int id) async {
    final db = await database;
    return await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  // MONTHLY TOTALS
  Future<Map<String, double>> getMonthlyTotals() async {
    final db = await database;
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, 1).toIso8601String();
    final end = DateTime(now.year, now.month + 1, 0, 23, 59, 59).toIso8601String();

    final maps = await db.query(
      'transactions',
      where: '''
        (status = ? OR status = ?) AND
        created_at >= ? AND created_at <= ?
      ''',
      whereArgs: [
        PaymentStatus.paid.index,
        PaymentStatus.unclaimed.index,
        start,
        end,
      ],
    );

    double printTotal = 0, cashInCharge = 0, cashOutCharge = 0, gastosTotal = 0;

    for (final m in maps) {
      final t = TransactionModel.fromMap(m);
      if (t.type == TransactionType.print) {
        printTotal += t.total;
      } else if (t.type == TransactionType.gcash) {
        if (t.gcashType == GcashType.cashIn) cashInCharge += (t.charge ?? 0);
        if (t.gcashType == GcashType.cashOut) cashOutCharge += (t.charge ?? 0);
      } else if (t.type == TransactionType.gastos) {
        gastosTotal += t.total;
      }
    }

    return {
      'print': printTotal,
      'cashIn': cashInCharge,
      'cashOut': cashOutCharge,
      'gastos': gastosTotal,
    };
  }

  // NOTES METHODS
  Future<int> insertNote(NoteModel n) async {
    final db = await database;
    return await db.insert('notes', n.toMap());
  }

  Future<List<NoteModel>> getAllNotes() async {
    final db = await database;
    final maps = await db.query('notes', orderBy: 'edited_at DESC');
    return maps.map((m) => NoteModel.fromMap(m)).toList();
  }

  Future<int> updateNote(NoteModel n) async {
    final db = await database;
    return await db.update(
      'notes',
      n.toMap(),
      where: 'id = ?',
      whereArgs: [n.id],
    );
  }

  Future<int> deleteNote(int id) async {
    final db = await database;
    return await db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }
}