import 'package:flutter_test/flutter_test.dart';
import 'package:gk_mobiles/core/database/app_database.dart';
import 'package:gk_mobiles/features/ledger/data/ledger_repository.dart';
import 'package:gk_mobiles/features/ledger/domain/ledger_entry.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late AppDatabase database;
  late LedgerRepository repository;
  late String databasePath;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    final directory = await databaseFactory.getDatabasesPath();
    databasePath = p.join(directory, 'ledger_test.db');
    await databaseFactory.deleteDatabase(databasePath);
    database = await AppDatabase.open(databaseName: 'ledger_test.db');
    repository = LedgerRepository(database);
  });

  tearDown(() async {
    await database.database.close();
    await databaseFactory.deleteDatabase(databasePath);
  });

  test('persists, updates, and deletes entries', () async {
    final entry = _sample();
    await repository.save(entry);
    var records = await repository.getAll();
    expect(records, hasLength(1));
    expect(records.single.itemName, 'Screen repair');

    await repository.save(
      LedgerEntry(
        id: records.single.id,
        type: records.single.type,
        incomeKind: records.single.incomeKind,
        itemName: 'Display repair',
        category: records.single.category,
        quantity: records.single.quantity,
        unitCostCents: records.single.unitCostCents,
        unitPriceCents: records.single.unitPriceCents,
        amountCents: records.single.amountCents,
        paidCents: records.single.paidCents,
        paymentMethod: records.single.paymentMethod,
        occurredAt: records.single.occurredAt,
      ),
    );
    records = await repository.getAll();
    expect(records.single.itemName, 'Display repair');

    await repository.delete(records.single.id!);
    expect(await repository.getAll(), isEmpty);
  });

  test('rejects updating a missing record', () async {
    await expectLater(
      repository.save(_sample(id: 500)),
      throwsA(isA<StateError>()),
    );
  });
}

LedgerEntry _sample({int? id}) => LedgerEntry(
  id: id,
  type: TransactionType.income,
  incomeKind: IncomeKind.service,
  itemName: 'Screen repair',
  category: 'Repair',
  description: 'Phone screen replacement',
  quantity: 1,
  unitCostCents: 2500,
  unitPriceCents: 8000,
  amountCents: 8000,
  paidCents: 5000,
  paymentMethod: 'UPI',
  notes: 'Balance due',
  occurredAt: DateTime(2026, 5, 10, 11),
);
