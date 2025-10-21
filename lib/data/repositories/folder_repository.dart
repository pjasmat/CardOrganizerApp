import 'package:sqflite/sqflite.dart';
import '../../models/folder.dart';
import '../database_helper.dart';

class FolderRepository {
  final Future<Database> _db = DatabaseHelper.instance.database;

  Future<List<Folder>> getAllFolders() async {
    final db = await _db;
    final rows = await db.query('folders', orderBy: 'name ASC');
    return rows.map((e) => Folder.fromMap(e)).toList();
  }

  Future<Folder?> getFolder(int id) async {
    final db = await _db;
    final rows = await db.query('folders', where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isEmpty) return null;
    return Folder.fromMap(rows.first);
  }

  Future<int> insertFolder(Folder folder) async {
    final db = await _db;
    return db.insert('folders', folder.toMap());
  }

  Future<int> updateFolder(Folder folder) async {
    final db = await _db;
    return db.update('folders', folder.toMap(), where: 'id = ?', whereArgs: [folder.id]);
  }

  Future<int> deleteFolder(int id) async {
    final db = await _db;
    // Optionally also nullify cards.folderId or delete cards of this folder—your call:
    await db.update('cards', {'folderId': null}, where: 'folderId = ?', whereArgs: [id]);
    return db.delete('folders', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> countCardsInFolder(int folderId) async {
    final db = await _db;
    final res = await db.rawQuery(
      'SELECT COUNT(*) as c FROM cards WHERE folderId = ?',
      [folderId],
    );
    return Sqflite.firstIntValue(res) ?? 0;
  }

  Future<void> updatePreviewImageFromFirstCard(int folderId) async {
    final db = await _db;
    final rows = await db.query(
      'cards',
      columns: ['imageUrl'],
      where: 'folderId = ?',
      whereArgs: [folderId],
      orderBy: 'createdAt ASC',
      limit: 1,
    );
    final preview = rows.isNotEmpty ? rows.first['imageUrl'] as String : null;
    await db.update('folders', {'previewImage': preview}, where: 'id = ?', whereArgs: [folderId]);
  }
}
