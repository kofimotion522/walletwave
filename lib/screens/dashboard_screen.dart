import 'package:flutter/material.dart';

import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';
import 'insights_screen.dart';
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
  String? category;
  String query = '';
  TransactionProvider get state => context.read<TransactionProvider>();
  bool get saving => state.saving;
  bool get loading => state.loading;
  bool get loadFailed => state.loadFailed;
  DateTime get month => state.month;
  Future<void> load() => state.load();
  Future<bool> commit(Future<void> Function() action) async {
    final ok = await state.commit(action);
    if (!mounted) return false;
    if (ok) { setState(() => category = null); }
    else { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not save changes. Please try again.'))); }
    return ok;
  }

  Future<void> edit([Transaction? old, bool? initialExpense]) async {
    if (saving || loading || loadFailed) return;
    final result = await Navigator.push<Transaction>(context, MaterialPageRoute(
      builder: (_) => AddTransactionScreen(old: old, initialExpense: initialExpense)));
    if (!mounted || result == null) return;
    if (await commit(() => old == null ? state.repository.add(result) : state.repository.update(result)) && mounted) {
      state.selectMonth(result.date);
    }
  }

  Future<void> removeTransaction(Transaction t) async {
    if (!await commit(() => state.repository.delete(t.id)) || !mounted) return;
    ScaffoldMessenger.of(context)..hideCurrentSnackBar()..showSnackBar(SnackBar(
      content: Text('${t.title} deleted'), action: SnackBarAction(label: 'Undo',
        onPressed: () async { await commit(() => state.repository.add(t)); })));
  }

  void changeMonth(int offset) => setState(() {
    state.selectMonth(DateTime(month.year, month.month + offset)); category = null;
  });

  Future<void> settings() async {
    await Navigator.push<void>(context, MaterialPageRoute(builder: (pageContext) => Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListTile(leading: const Icon(Icons.delete_forever), title: const Text('Clear all transactions'),
        subtitle: const Text('Permanently remove saved financial records'), onTap: () async {
          final confirmed = await showDialog<bool>(context: pageContext, builder: (dialogContext) => AlertDialog(
            title: const Text('Clear all data?'), content: const Text('This cannot be undone.'),
            actions: [
TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
              FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Clear all'))]));
          if (confirmed == true && pageContext.mounted) {
            ScaffoldMessenger.of(context).clearSnackBars();
            if (await commit(state.repository.clear) && pageContext.mounted) Navigator.pop(pageContext);
          }
        }),
    )));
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
    final provider = context.watch<TransactionProvider>();
    final monthly = provider.monthly;
    final income = monthly
        .where((t) => !t.isExpense)
        .fold<double>(0, (s, t) => s + t.amount.abs());
    final expenses = monthly
        .where((t) => t.isExpense)
        .fold<double>(0, (s, t) => s + t.amount.abs());
    final visible =
        monthly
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
    for (final t in monthly.where((t) => t.isExpense)) {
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
    final disabled = loading || saving || loadFailed;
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
          IconButton(tooltip: 'Insights and budget', onPressed: disabled ? null : () => Navigator.push<void>(context, MaterialPageRoute(builder: (_) => const InsightsScreen())), icon: const Icon(Icons.pie_chart_outline)),
          IconButton(tooltip: 'Settings', onPressed: disabled ? null : settings, icon: const Icon(Icons.settings_outlined)),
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
            : loadFailed ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [const Text('Could not load saved transactions.'), TextButton(onPressed: load, child: const Text('Retry'))])) : LayoutBuilder(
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
                            const Text('Selected month transactions'),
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
                          transactions: monthly,
                          selected: category,
                          onSelected: (v) => setState(() => category = v),
                        ),
                        const SizedBox(height: 16),
                        if (visible.isEmpty)
                          Padding(
                            padding: const EdgeInsets.all(24),
                            child: Center(
                              child: Text(monthly.isEmpty ? 'No transactions this month.' : 'No matching transactions.'),
                            ),
                          ),
                        for (final t in visible)
                          Dismissible(
                            key: ValueKey(t.id),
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
                            Row(children: [
                              IconButton(tooltip: 'Previous month', onPressed: () => changeMonth(-1), icon: const Icon(Icons.chevron_left)),
                              Expanded(child: Text(DateFormat('MMMM yyyy').format(month), textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
                              IconButton(tooltip: 'Next month', onPressed: () => changeMonth(1), icon: const Icon(Icons.chevron_right)),
                            ]),
                            const SizedBox(height: 12),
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
                            const BudgetPanel(),
                            const SizedBox(height: 12),
                            OutlinedButton.icon(onPressed: () => Navigator.push<void>(context, MaterialPageRoute(builder: (_) => const InsightsScreen())), icon: const Icon(Icons.pie_chart_outline), label: const Text("Spending insights and CSV export")),
                            const SizedBox(height: 12),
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
