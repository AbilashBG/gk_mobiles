import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase._(this.database);

  final Database database;

  static Future<AppDatabase> open({
    String databaseName = 'shop_manager.db',
  }) async {
    final root = await getDatabasesPath();
    final database = await openDatabase(
      p.join(root, databaseName),
      version: 1,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE transactions (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            type TEXT NOT NULL CHECK(type IN ('income', 'expense')),
            income_kind TEXT NOT NULL DEFAULT 'product'
              CHECK(income_kind IN ('product', 'service')),
            item_name TEXT NOT NULL,
            category TEXT NOT NULL,
            description TEXT NOT NULL DEFAULT '',
            quantity INTEGER NOT NULL CHECK(quantity > 0),
            unit_cost_cents INTEGER NOT NULL CHECK(unit_cost_cents >= 0),
            unit_price_cents INTEGER NOT NULL CHECK(unit_price_cents >= 0),
            amount_cents INTEGER NOT NULL CHECK(amount_cents >= 0),
            paid_cents INTEGER NOT NULL CHECK(paid_cents >= 0 AND paid_cents <= amount_cents),
            payment_method TEXT NOT NULL,
            notes TEXT NOT NULL DEFAULT '',
            occurred_at TEXT NOT NULL
          )
        ''');
        await db.execute(
          'CREATE INDEX transactions_occurred_at ON transactions(occurred_at)',
        );
        await db.execute(
          'CREATE INDEX transactions_type ON transactions(type)',
        );
        await db.execute('''
          CREATE TABLE business_settings (
            key TEXT PRIMARY KEY,
            value TEXT NOT NULL
          )
        ''');
      },
    );
    return AppDatabase._(database);
  }
}
