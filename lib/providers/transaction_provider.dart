import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/transaction_repository.dart';
import '../models/transaction.dart';

class TransactionProvider extends ChangeNotifier {
  TransactionProvider({TransactionRepository? repository,
    Future<double?> Function()? readBudget,
    Future<void> Function(double)? writeBudget,
  }) : repository = repository ?? TransactionRepository(),
       _readBudget = readBudget ?? _readSavedBudget,
       _writeBudget = writeBudget ?? _writeSavedBudget;
  final TransactionRepository repository;
  final Future<double?> Function() _readBudget;
  final Future<void> Function(double) _writeBudget;
  static Future<double?> _readSavedBudget() => SharedPreferencesAsync().getDouble('walletwave_monthly_budget');
  static Future<void> _writeSavedBudget(double value) => SharedPreferencesAsync().setDouble('walletwave_monthly_budget', value);
  List<Transaction> _transactions = [];
  List<Transaction> get transactions => List.unmodifiable(_transactions);
  bool loading = true, saving = false, loadFailed = false;
  DateTime month = DateTime(DateTime.now().year, DateTime.now().month);
  double budget = 0;
  List<Transaction> get monthly => transactions.where((t) => t.date.year == month.year && t.date.month == month.month).toList();
  double get expenses => monthly.where((t) => t.isExpense).fold(0.0, (s,t) => s+t.amount.abs());
  Map<String,double> get spending {
    final result = <String,double>{};
    for (final t in monthly.where((t) => t.isExpense && t.amount.abs() > 0)) { result.update(t.category, (v)=>v+t.amount.abs(), ifAbsent: ()=>t.amount.abs()); }
    return result;
  }
  Future<void> load() async {
    loading = true; loadFailed = false; notifyListeners();
    try { _transactions = await repository.getAll(); budget = await _readBudget() ?? 0; }
    catch (_) { loadFailed = true; }
    finally { loading = false; notifyListeners(); }
  }
  void selectMonth(DateTime value) { month = DateTime(value.year,value.month); notifyListeners(); }
  Future<bool> commit(Future<void> Function() action) async {
    if (saving || loading || loadFailed) return false;
    saving = true; notifyListeners();
    try { await action(); _transactions = await repository.getAll(); return true; }
    catch (_) { return false; }
    finally { saving = false; notifyListeners(); }
  }
  Future<bool> setBudget(double value) async {
    if (!value.isFinite || value < 0 || saving || loading || loadFailed) return false;
    saving = true; notifyListeners();
    try { await _writeBudget(value); budget=value; return true; }
    catch (_) { return false; }
    finally { saving=false; notifyListeners(); }
  }
  String exportCsv() {
    String cell(String v) { if (RegExp(r'^[=+@\-\t\r]').hasMatch(v)) v="'$v"; return '"${v.replaceAll('"','""')}"'; }
    return ['Title,Type,Amount (INR),Category,Date', ...monthly.map((t)=>[cell(t.title),t.isExpense?'Expense':'Income',t.amount.abs().toStringAsFixed(2),cell(t.category),t.date.toIso8601String()].join(','))].join('\r\n');
  }
}
