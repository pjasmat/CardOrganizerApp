import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static const _dbName = 'card_organizer.db';

  /// Bump this during development to rebuild and re-seed the DB.
  /// For production, implement a proper migration instead of dropping tables.
  static const _dbVersion = 2;

  Database? _db;
  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);
    return openDatabase(
      path,
      version: _dbVersion,
      onConfigure: (db) async {
        // Ensure foreign keys are enforced
        await db.execute('PRAGMA foreign_keys = ON;');
      },
      onCreate: _onCreate,
      // DEV-ONLY: drop & recreate on version bump.
      // Replace with proper migrations for production apps.
      onUpgrade: (db, oldV, newV) async {
        await db.execute('DROP TABLE IF EXISTS cards;');
        await db.execute('DROP TABLE IF EXISTS folders;');
        await _onCreate(db, newV);
      },
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Create tables
    await db.execute('''
      CREATE TABLE folders(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        previewImage TEXT,
        createdAt TEXT NOT NULL
      );
    ''');

    await db.execute('''
      CREATE TABLE cards(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        suit TEXT NOT NULL,
        imageUrl TEXT NOT NULL,
        imageBytes TEXT,
        folderId INTEGER,
        createdAt TEXT NOT NULL,
        FOREIGN KEY(folderId) REFERENCES folders(id) ON DELETE SET NULL
      );
    ''');

    // Prepopulate suits (folders)
    final suits = ['Hearts', 'Spades', 'Diamonds', 'Clubs'];
    final nowIso = DateTime.now().toIso8601String();

    for (final s in suits) {
      await db.insert('folders', {
        'name': s,
        'previewImage': null,
        'createdAt': nowIso,
      });
    }

    // ---- Helper functions for real playing card image URLs ----
    String cardCode(String rank, String suit) {
      final r = switch (rank) {
        'Ace' => 'A',
        'Jack' => 'J',
        'Queen' => 'Q',
        'King' => 'K',
        '10' => '0', // DeckOfCards uses '0' for ten
        _ => rank,   // "2".."9"
      };
      final s = switch (suit) {
        'Hearts' => 'H',
        'Spades' => 'S',
        'Diamonds' => 'D',
        'Clubs' => 'C',
        _ => 'S',
      };
      return '$r$s';
    }

    String cardImageUrl(String rank, String suit) {
      final code = cardCode(rank, suit);
      return 'https://deckofcardsapi.com/static/img/$code.png';
    }

    // ---- Prepopulate all 52 cards with real images ----
    final ranks = [
      'Ace', '2', '3', '4', '5', '6', '7', '8', '9', '10', 'Jack', 'Queen', 'King'
    ];

    final batch = db.batch();
    for (final suit in suits) {
      for (final rank in ranks) {
        batch.insert('cards', {
          'name': rank,
          'suit': suit,
          'imageUrl': cardImageUrl(rank, suit),
          'imageBytes': null,
          'folderId': null, // unassigned initially; assign via UI
          'createdAt': nowIso,
        });
      }
    }
    await batch.commit(noResult: true);
  }
}
