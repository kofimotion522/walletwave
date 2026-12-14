import 'package:flutter_test/flutter_test.dart';
import 'package:walletwave/providers/transaction_provider.dart';
import 'package:walletwave/data/transaction_repository.dart';
import 'package:walletwave/models/transaction.dart';

class FakeRepository extends TransactionRepository {
  final items = <Transaction>[];
  @override
  Future<List<Transaction>> getAll() async => List.of(items);
}

void main() {
  test('month selection and CSV header', () async {
    final repo = FakeRepository();
    repo.items.addAll([
      Transaction(title: 'Food', amount: 850, category: 'Food', date: DateTime(2026,12,1), isExpense: true),
      Transaction(title: 'Travel', amount: 100, category: 'Transport', date: DateTime(2026,11,1), isExpense: true),
    ]);
    double? savedBudget;
    final p = TransactionProvider(repository: repo, readBudget: () async => savedBudget, writeBudget: (value) async { savedBudget = value; });
    addTearDown(p.dispose);
    await p.load();
    expect(p.loadFailed, isFalse);
    p.selectMonth(DateTime(2026,12,15));
    expect(p.month, DateTime(2026,12));
    expect(p.expenses, 850);
    expect(p.spending, {'Food': 850.0});
    expect(p.exportCsv(), contains('Amount (INR)'));
    expect(p.exportCsv(), contains('Food'));
    expect(p.exportCsv(), isNot(contains('Travel')));
    expect(await p.setBudget(1000), isTrue);
    expect(savedBudget, 1000);
    await p.load();
    expect(p.budget, 1000);
  });
}
