import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/transaction.dart';

class TransactionRepository {
  Box<dynamic>? _box;
  static const _key = 'transactions';
  Future<Box<dynamic>> _open() async {
    if (_box != null && _box!.isOpen) return _box!;
    await Hive.initFlutter();
    final box = await Hive.openBox<dynamic>('walletwave_week3');
    if (!box.containsKey(_key)) {
      final raw = await SharedPreferencesAsync().getString('walletwave_transactions_v1');
      final items = raw == null ? <Transaction>[] : (jsonDecode(raw) as List)
          .map((e) => Transaction.fromMap(e as Map)).toList();
      await box.put(_key, items.map((t) => t.toMap()).toList());
    }
    return _box = box;
  }
  Future<List<Transaction>> getAll() async {
    final box = await _open();
    return (box.get(_key) as List).map((e) => Transaction.fromMap(e as Map)).toList();
  }
  Future<void> _save(List<Transaction> items) async {
    final box = await _open();
    await box.put(_key, items.map((t) => t.toMap()).toList());
  }
  Future<void> add(Transaction t) async {
    final items = await getAll();
    if (items.any((e) => e.id == t.id)) throw StateError('Duplicate transaction');
    await _save([t, ...items]);
  }
  Future<void> update(Transaction t) async {
    final items = await getAll();
    final i = items.indexWhere((e) => e.id == t.id);
    if (i == -1) throw StateError('Transaction not found');
    items[i] = t;
    await _save(items);
  }
  Future<void> delete(String id) async {
    final items = await getAll();
    items.removeWhere((e) => e.id == id);
    await _save(items);
  }
  Future<void> clear() => _save([]);
}
