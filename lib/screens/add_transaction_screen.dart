import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../models/transaction.dart';

class AddTransactionScreen extends StatefulWidget {
  final Transaction? old;
  final bool? initialExpense;
  const AddTransactionScreen({super.key, this.old, this.initialExpense});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final form = GlobalKey<FormState>();
  late final TextEditingController title, amount;
  late String category;
  late bool expense;
  late DateTime date;
  late final List<String> categories;

  @override
  void initState() {
    super.initState();
    final t = widget.old;
    title = TextEditingController(text: t?.title);
    amount = TextEditingController(text: t?.amount.abs().toString());
    category =
        t?.category ?? (widget.initialExpense == false ? 'Salary' : 'Food');
    categories = <String>{
      'Food',
      'Shopping',
      'Transport',
      'Salary',
      'Entertainment',
      'Bills',
      'Freelance',
      'Health',
      'Education',
      'Other',
      category,
    }.toList();
    expense = t?.isExpense ?? widget.initialExpense ?? true;
    date = t?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    title.dispose();
    amount.dispose();
    super.dispose();
  }

  void save() {
    if (!form.currentState!.validate()) return;
    Navigator.pop(
      context,
      Transaction(
        id: widget.old?.id,
        title: title.text.trim(),
        amount: double.parse(amount.text.trim()),
        category: category,
        date: date,
        isExpense: expense,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.old == null ? 'Add transaction' : 'Edit transaction'),
    ),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(
                    expense ? Icons.north_east : Icons.south_west,
                    size: 42,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.old == null
                        ? 'Record your money movement'
                        : 'Update your transaction',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 24),
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(
                        value: false,
                        label: Text('Income'),
                        icon: Icon(Icons.south_west),
                      ),
                      ButtonSegment(
                        value: true,
                        label: Text('Expense'),
                        icon: Icon(Icons.north_east),
                      ),
                    ],
                    selected: {expense},
                    onSelectionChanged: (v) =>
                        setState(() => expense = v.first),
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: title,
                    decoration: const InputDecoration(
                      labelText: 'Title',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Enter a title' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: amount,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Amount (\u20B9)',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) {
                      final n = double.tryParse(v?.trim() ?? '');
                      return n == null ||
                              !n.isFinite ||
                              n <= 0 ||
                              n > 1000000000
                          ? 'Enter a valid positive amount'
                          : null;
                    },
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: category,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      border: OutlineInputBorder(),
                    ),
                    items: categories
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => category = v);
                    },
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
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
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: save,
                    child: const Text('Save transaction'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
