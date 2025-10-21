import 'package:sqflite/sqflite.dart';
import '../../models/playing_card.dart';
import '../database_helper.dart';

class CardRepository {
  final Future<Database> _db = DatabaseHelper.instance.database;

  Future<List<PlayingCard>> getAllCards() async {
    final db = await _db;
    final rows = await db.query('cards', orderBy: 'suit ASC, name ASC');
    return rows.map((e) => PlayingCard.fromMap(e)).toList();
    }

  Future<List<PlayingCard>> getCardsByFolder(int folderId) async {
    final db = await _db;
    final rows = await db.query('cards',
        where: 'folderId = ?', whereArgs: [folderId], orderBy: 'createdAt DESC');
    return rows.map((e) => PlayingCard.fromMap(e)).toList();
  }

  Future<List<PlayingCard>> getUnassignedCards() async {
    final db = await _db;
    final rows = await db.query('cards',
        where: 'folderId IS NULL', orderBy: 'suit ASC, name ASC');
    return rows.map((e) => PlayingCard.fromMap(e)).toList();
  }

  Future<int> insertCard(PlayingCard card) async {
    final db = await _db;
    return db.insert('cards', card.toMap());
  }

  Future<int> updateCard(PlayingCard card) async {
    final db = await _db;
    return db.update('cards', card.toMap(), where: 'id = ?', whereArgs: [card.id]);
  }

  Future<int> deleteCard(int id) async {
    final db = await _db;
    return db.delete('cards', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> assignCardToFolder({required int cardId, required int folderId}) async {
    final db = await _db;
    await db.update('cards', {'folderId': folderId}, where: 'id = ?', whereArgs: [cardId]);
  }

  Future<void> removeCardFromFolder(int cardId) async {
    final db = await _db;
    await db.update('cards', {'folderId': null}, where: 'id = ?', whereArgs: [cardId]);
  }
}
