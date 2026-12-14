class Transaction {
  final String id;
  final String title;
  final double amount;
  final String category;
  final DateTime date;
  final bool isExpense;
  static int _sequence = 0;

  Transaction({String? id, required this.title, required this.amount,
    required this.category, required this.date, required this.isExpense})
    : id = id ?? '${DateTime.now().microsecondsSinceEpoch}-${_sequence++}';

  Map<String, dynamic> toMap() => {'id': id, 'title': title, 'amount': amount,
    'category': category, 'date': date.toIso8601String(), 'isExpense': isExpense};

  factory Transaction.fromMap(Map<dynamic, dynamic> map) => Transaction(
    id: map['id'] as String?, title: map['title'] as String,
    amount: (map['amount'] as num).toDouble(), category: map['category'] as String,
    date: DateTime.parse(map['date'] as String), isExpense: map['isExpense'] as bool);
}
