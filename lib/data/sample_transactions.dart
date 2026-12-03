import '../models/transaction.dart';

final List<Transaction> sampleTransactions = [
  Transaction(
    title: 'Monthly Salary',
    amount: 25000,
    category: 'Salary',
    date: DateTime(2026, 12, 1),
    isExpense: false,
  ),
  Transaction(
    title: 'Groceries',
    amount: 1500,
    category: 'Food',
    date: DateTime(2026, 12, 1),
    isExpense: true,
  ),
  Transaction(
    title: 'Freelance Project',
    amount: 5000,
    category: 'Freelance',
    date: DateTime(2026, 12, 2),
    isExpense: false,
  ),
  Transaction(
    title: 'Internet Bill',
    amount: 800,
    category: 'Bills',
    date: DateTime(2026, 12, 2),
    isExpense: true,
  ),
  Transaction(
    title: 'Transport',
    amount: 450,
    category: 'Transport',
    date: DateTime(2026, 12, 2),
    isExpense: true,
  ),
  Transaction(
    title: 'Online Shopping',
    amount: 2200,
    category: 'Shopping',
    date: DateTime(2026, 12, 3),
    isExpense: true,
  ),
  Transaction(
    title: 'Restaurant',
    amount: 650,
    category: 'Food',
    date: DateTime(2026, 12, 3),
    isExpense: true,
  ),
  Transaction(
    title: 'Electricity Bill',
    amount: 1200,
    category: 'Bills',
    date: DateTime(2026, 12, 3),
    isExpense: true,
  ),
];
