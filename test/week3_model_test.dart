import 'package:flutter_test/flutter_test.dart';
import 'package:walletwave/models/transaction.dart';
void main() {
  test('transaction round trip preserves identity and fields', () {
    final t = Transaction(title: 'Salary', amount: 20, category: 'Salary', date: DateTime(2026, 12, 1), isExpense: false);
    final restored = Transaction.fromMap(t.toMap());
    expect(restored.toMap(), t.toMap());
    expect(Transaction.fromMap({...t.toMap(), 'id': null}).id, isNot(t.id));
  });
}
