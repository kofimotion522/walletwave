import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/sample_transactions.dart';
import '../models/transaction.dart';
import '../widgets/balance_card.dart';
import '../widgets/transaction_tile.dart';
import '../widgets/category_chips.dart';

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

  Future<void> commit(List<Transaction> next) async {
    if (saving) return;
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
      if (!mounted) return;
      setState(() {
        transactions = next;
        if (!next.any((t) => t.category == category)) category = null;
      });
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not save changes. Please try again.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> edit([Transaction? old]) async {
    final result = await showDialog<Transaction>(
      context: context,
      builder: (_) => _TransactionEditor(old: old),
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

  Future<void> details(Transaction t) async {
    final action = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.title),
        content: Text(
          '${t.category}\n${DateFormat('dd MMM yyyy').format(t.date)}\n${t.isExpense ? 'Expense' : 'Income'}: ${NumberFormat.currency(locale: 'en_IN', symbol: '₹').format(t.amount)}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'delete'),
            child: const Text('Delete'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, 'edit'),
            child: const Text('Edit'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (action == 'edit') {
      await edit(t);
      return;
    }
    if (action == 'delete') {
      final yes = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Delete transaction?'),
          content: Text(t.title),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Delete'),
            ),
          ],
        ),
      );
      if (mounted && yes == true) {
        await commit(List.of(transactions)..remove(t));
      }
    }
  }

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
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                'assets/images/walletwave_icon.png',
                width: 38,
                height: 38,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'WalletWave',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
              ),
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
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: loading || saving ? null : () => edit(),
        icon: const Icon(Icons.add),
        label: const Text('Add transaction'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: loading
                ? const CircularProgressIndicator()
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
                    itemCount: visible.isEmpty ? 2 : visible.length + 1,
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Financial Overview',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Text(
                              'Keep track of your income and expenses.',
                            ),
                            const SizedBox(height: 20),
                            BalanceCard(
                              balance: income - expenses,
                              income: income,
                              expenses: expenses,
                            ),
                            const SizedBox(height: 20),
                            TextField(
                              onChanged: (v) => setState(() => query = v),
                              decoration: const InputDecoration(
                                prefixIcon: Icon(Icons.search),
                                hintText: 'Search transactions',
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Categories',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            CategoryChips(
                              transactions: transactions,
                              selected: category,
                              onSelected: (v) => setState(() => category = v),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Recent Transactions (${visible.length})',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                        );
                      }
                      if (visible.isEmpty) {
                        return const Padding(
                          padding: EdgeInsets.all(24),
                          child: Center(child: Text('No transactions found.')),
                        );
                      }
                      final t = visible[index - 1];
                      return TransactionTile(
                        transaction: t,
                        onTap: saving ? null : () => details(t),
                      );
                    },
                  ),
          ),
        ),
      ),
    );
  }
}

class _TransactionEditor extends StatefulWidget {
  final Transaction? old;
  const _TransactionEditor({this.old});
  @override
  State<_TransactionEditor> createState() => _TransactionEditorState();
}

class _TransactionEditorState extends State<_TransactionEditor> {
  final form = GlobalKey<FormState>();
  late final TextEditingController title, amount, category;
  late bool expense;
  late DateTime date;
  @override
  void initState() {
    super.initState();
    final t = widget.old;
    title = TextEditingController(text: t?.title);
    amount = TextEditingController(text: t?.amount.toString());
    category = TextEditingController(text: t?.category);
    expense = t?.isExpense ?? true;
    date = t?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    title.dispose();
    amount.dispose();
    category.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.old == null ? 'Add transaction' : 'Edit transaction'),
    content: SingleChildScrollView(
      child: Form(
        key: form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: title,
              decoration: const InputDecoration(labelText: 'Title'),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Enter a title' : null,
            ),
            TextFormField(
              controller: amount,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(labelText: 'Amount (₹)'),
              validator: (v) {
                final n = double.tryParse(v ?? '');
                return n == null || !n.isFinite || n <= 0 || n > 1000000000
                    ? 'Enter a valid positive amount'
                    : null;
              },
            ),
            TextFormField(
              controller: category,
              decoration: const InputDecoration(labelText: 'Category'),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Enter a category' : null,
            ),
            SwitchListTile(
              title: Text(expense ? 'Expense' : 'Income'),
              value: expense,
              onChanged: (v) => setState(() => expense = v),
            ),
            TextButton.icon(
              icon: const Icon(Icons.calendar_today),
              label: Text(DateFormat('dd MMM yyyy').format(date)),
              onPressed: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: date,
                  firstDate: DateTime(1900),
                  lastDate: DateTime(2100),
                );
                if (mounted && d != null) setState(() => date = d);
              },
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () {
          if (form.currentState!.validate()) {
            Navigator.pop(
              context,
              Transaction(
                title: title.text.trim(),
                amount: double.parse(amount.text),
                category: category.text.trim(),
                date: date,
                isExpense: expense,
              ),
            );
          }
        },
        child: const Text('Save'),
      ),
    ],
  );
}
