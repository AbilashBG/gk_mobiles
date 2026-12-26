import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/database/app_database.dart';
import '../data/ledger_repository.dart';
import '../domain/ledger_entry.dart';

final appDatabaseProvider = Provider<AppDatabase>(
  (ref) => throw UnimplementedError('AppDatabase was not initialized'),
);

final preferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('SharedPreferences was not initialized'),
);

final ledgerRepositoryProvider = Provider<LedgerRepository>(
  (ref) => LedgerRepository(ref.watch(appDatabaseProvider)),
);

class ShopState {
  const ShopState(this.entries);

  final List<LedgerEntry> entries;
}

final shopControllerProvider = AsyncNotifierProvider<ShopController, ShopState>(
  ShopController.new,
);

class ShopController extends AsyncNotifier<ShopState> {
  LedgerRepository get _repository => ref.read(ledgerRepositoryProvider);

  @override
  Future<ShopState> build() async => ShopState(await _repository.getAll());

  Future<void> save(LedgerEntry entry) async {
    await _repository.save(entry);
    state = AsyncData(ShopState(await _repository.getAll()));
  }

  Future<void> delete(int id) async {
    await _repository.delete(id);
    state = AsyncData(ShopState(await _repository.getAll()));
  }
}

final languageProvider = NotifierProvider<LanguageController, String>(
  LanguageController.new,
);

class LanguageController extends Notifier<String> {
  @override
  String build() => ref.read(preferencesProvider).getString('language') ?? 'en';

  Future<void> setLanguage(String language) async {
    await ref.read(preferencesProvider).setString('language', language);
    state = language;
  }
}
