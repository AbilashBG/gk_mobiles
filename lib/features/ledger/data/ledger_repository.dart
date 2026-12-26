import 'package:sqflite/sqflite.dart';

import '../../../core/database/app_database.dart';
import '../domain/ledger_entry.dart';

class LedgerRepository {
  const LedgerRepository(this._database);

  final AppDatabase _database;

  Future<List<LedgerEntry>> getAll() async {
    final rows = await _database.database.query(
      'transactions',
      orderBy: 'occurred_at DESC, id DESC',
    );
    return rows.map(LedgerEntry.fromMap).toList(growable: false);
  }

  Future<void> save(LedgerEntry entry) async {
    final db = _database.database;
    await db.transaction((txn) async {
      if (entry.id == null) {
        await txn.insert(
          'transactions',
          entry.toMap(),
          conflictAlgorithm: ConflictAlgorithm.abort,
        );
      } else {
        final changed = await txn.update(
          'transactions',
          entry.toMap(),
          where: 'id = ?',
          whereArgs: [entry.id],
        );
        if (changed != 1) {
          throw StateError('The transaction no longer exists.');
        }
      }
    });
  }

  Future<void> delete(int id) async {
    final deleted = await _database.database.delete(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (deleted != 1) {
      throw StateError('The transaction no longer exists.');
    }
  }
}
