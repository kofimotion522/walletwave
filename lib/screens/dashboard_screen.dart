import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/sample_transactions.dart';
import '../models/transaction.dart';

import 'package:intl/intl.dart';

import '../widgets/transaction_tile.dart';
import '../widgets/category_chips.dart';
import 'add_transaction_screen.dart';

class DashboardScreen extends StatefulWidget {
  final VoidCallback? onToggleTheme;
  const DashboardScreen({super.key, this.onToggleTheme});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<Transaction> transactions = List.of(sampleTransactions);
  String? category;
  String query = '';
  bool loading = true;
  bool saving = false;
  final storage = SharedPreferencesAsync();
  static const key = 'walletwave_transactions_v1';
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final raw = await storage.getString(key);
      if (!mounted) return;
      if (raw != null) {
        final items = (jsonDecode(raw) as List)
            .map(
              (e) => Transaction(
                title: e['title'] as String,
                amount: (e['amount'] as num).toDouble(),
                category: e['category'] as String,
                date: DateTime.parse(e['date'] as String),
                isExpense: e['isExpense'] as bool,
              ),
            )
            .toList();
        setState(() => transactions = items);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not load saved transactions.')),
        );
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<bool> commit(List<Transaction> next) async {
    if (saving) return false;
    setState(() => saving = true);
    try {
      await storage.setString(
        key,
        jsonEncode(
          next
              .map(
                (t) => {
                  'title': t.title,
                  'amount': t.amount,
                  'category': t.category,
                  'date': t.date.toIso8601String(),
                  'isExpense': t.isExpense,
                },
              )
              .toList(),
        ),
      );
      if (!mounted) return false;
      setState(() {
        transactions = next;
        if (!next.any((t) => t.category == category)) category = null;
      });
      return true;
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not save changes. Please try again.'),
          ),
        );
      }
      return false;
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> edit([Transaction? old, bool? initialExpense]) async {
    if (saving) return;
    final result = await Navigator.push<Transaction>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            AddTransactionScreen(old: old, initialExpense: initialExpense),
      ),
    );
    if (!mounted || result == null) return;
    final next = List<Transaction>.of(transactions);
    if (old == null) {
      next.insert(0, result);
    } else {
      final i = next.indexOf(old);
      if (i < 0) return;
      next[i] = result;
    }
    await commit(next);
  }

  Future<void> removeTransaction(Transaction t) async {
    if (saving) return;
    final index = transactions.indexOf(t);
    if (index < 0) return;
    final next = List<Transaction>.of(transactions)..removeAt(index);
    if (!await commit(next) || !mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${t.title} deleted'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () async {
              if (saving || transactions.contains(t)) return;
              final restored = List<Transaction>.of(transactions);
              restored.insert(index.clamp(0, restored.length).toInt(), t);
              await commit(restored);
            },
          ),
        ),
      );
  }

  String money(double n) => NumberFormat.currency(
    locale: 'en_IN',
    symbol: '\u20B9',
    decimalDigits: 2,
  ).format(n);

  Widget panel(Widget child) => Card(
    elevation: 0,
    margin: EdgeInsets.zero,
    child: Padding(padding: const EdgeInsets.all(20), child: child),
  );

  Widget metric(
    String label,
    double value,
    IconData icon,
    Color color, {
    bool primary = false,
  }) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: primary
          ? const Color(0xFF123C48)
          : Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(22),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: primary ? Colors.white : color),
        const SizedBox(height: 18),
        Text(label, style: TextStyle(color: primary ? Colors.white70 : null)),
        const SizedBox(height: 6),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            money(value),
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: primary ? Colors.white : null,
            ),
          ),
        ),
      ],
    ),
  );

  Widget bar(String label, double value, double max, Color color) => Padding(
    padding: const EdgeInsets.only(top: 14),
    child: Column(
      children: [
        Row(
          children: [
            Expanded(child: Text(label)),
            Text(
              money(value),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: max == 0 ? 0 : (value / max).clamp(0.0, 1.0).toDouble(),
          color: color,
          minHeight: 10,
          borderRadius: BorderRadius.circular(8),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final income = transactions
        .where((t) => !t.isExpense)
        .fold<double>(0, (s, t) => s + t.amount.abs());
    final expenses = transactions
        .where((t) => t.isExpense)
        .fold<double>(0, (s, t) => s + t.amount.abs());
    final visible =
        transactions
            .where(
              (t) =>
                  (category == null || t.category == category) &&
                  '${t.title} ${t.category}'.toLowerCase().contains(
                    query.toLowerCase(),
                  ),
            )
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));
    final spending = <String, double>{};
    for (final t in transactions.where((t) => t.isExpense)) {
      spending.update(
        t.category,
        (v) => v + t.amount.abs(),
        ifAbsent: () => t.amount.abs(),
      );
    }
    final ranked = spending.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final scheme = Theme.of(context).colorScheme;
    final green = Theme.of(context).brightness == Brightness.dark
        ? Colors.tealAccent
        : const Color(0xFF087F65);
    final red = scheme.error;
    final disabled = loading || saving;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                'assets/images/walletwave_icon.png',
                width: 36,
                height: 36,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'WalletWave',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Toggle theme',
            onPressed: widget.onToggleTheme,
            icon: Icon(
              Theme.of(context).brightness == Brightness.dark
                  ? Icons.light_mode
                  : Icons.dark_mode,
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: disabled ? null : () => edit(),
        icon: const Icon(Icons.add),
        label: const Text('Add transaction'),
      ),
      body: SafeArea(
        child: loading
            ? const Center(child: CircularProgressIndicator())
            : LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 900;
                  final cards = [
                    metric(
                      'Total balance',
                      income - expenses,
                      Icons.account_balance_wallet_outlined,
                      green,
                      primary: true,
                    ),
                    metric('Total income', income, Icons.south_west, green),
                    metric('Total expenses', expenses, Icons.north_east, red),
                  ];
                  final insights = Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      panel(
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Cash flow',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Text('All recorded transactions'),
                            bar(
                              'Income',
                              income,
                              income > expenses ? income : expenses,
                              green,
                            ),
                            bar(
                              'Expenses',
                              expenses,
                              income > expenses ? income : expenses,
                              red,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      panel(
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Spending breakdown',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Text('Expenses by category'),
                            if (ranked.isEmpty)
                              const Padding(
                                padding: EdgeInsets.only(top: 16),
                                child: Text('No expenses yet.'),
                              ),
                            for (final e in ranked)
                              bar(e.key, e.value, expenses, scheme.primary),
                          ],
                        ),
                      ),
                    ],
                  );
                  final activity = panel(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Transactions (${visible.length})',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text('Tap to edit or swipe left to delete.'),
                        const SizedBox(height: 16),
                        TextField(
                          onChanged: (v) => setState(() => query = v),
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.search),
                            hintText: 'Search transactions',
                            filled: true,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        CategoryChips(
                          transactions: transactions,
                          selected: category,
                          onSelected: (v) => setState(() => category = v),
                        ),
                        const SizedBox(height: 16),
                        if (visible.isEmpty)
                          const Padding(
                            padding: EdgeInsets.all(24),
                            child: Center(
                              child: Text('No transactions found.'),
                            ),
                          ),
                        for (final t in visible)
                          Dismissible(
                            key: ObjectKey(t),
                            direction: saving
                                ? DismissDirection.none
                                : DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.all(20),
                              color: red,
                              child: Icon(
                                Icons.delete_outline,
                                color: scheme.onError,
                              ),
                            ),
                            confirmDismiss: (_) async {
                              await removeTransaction(t);
                              return false;
                            },
                            child: TransactionTile(
                              transaction: t,
                              onTap: saving ? null : () => edit(t),
                              onDelete: saving
                                  ? null
                                  : () => removeTransaction(t),
                            ),
                          ),
                      ],
                    ),
                  );
                  return SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      wide ? 32 : 16,
                      24,
                      wide ? 32 : 16,
                      100,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1280),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'YOUR MONEY • YOUR CONTROL',
                              style: TextStyle(
                                color: green,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.4,
                                fontSize: 11,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Financial dashboard',
                              style: TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Text(
                              'Manage your money, one transaction at a time.',
                            ),
                            const SizedBox(height: 22),
                            if (wide)
                              Row(
                                children: [
                                  for (var i = 0; i < cards.length; i++) ...[
                                    if (i > 0) const SizedBox(width: 14),
                                    Expanded(child: cards[i]),
                                  ],
                                ],
                              )
                            else ...[
                              for (final card in cards)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: card,
                                ),
                            ],
                            const SizedBox(height: 18),
                            Wrap(
                              spacing: 12,
                              runSpacing: 10,
                              children: [
                                FilledButton.icon(
                                  onPressed: disabled
                                      ? null
                                      : () => edit(null, false),
                                  icon: const Icon(Icons.add_circle_outline),
                                  label: const Text('Add income'),
                                ),
                                OutlinedButton.icon(
                                  onPressed: disabled
                                      ? null
                                      : () => edit(null, true),
                                  icon: const Icon(Icons.remove_circle_outline),
                                  label: const Text('Add expense'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            if (wide)
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(flex: 3, child: activity),
                                  const SizedBox(width: 20),
                                  Expanded(flex: 2, child: insights),
                                ],
                              )
                            else ...[
                              activity,
                              const SizedBox(height: 16),
                              insights,
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
