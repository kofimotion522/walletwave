import 'package:material_ui/material_ui.dart';

import '../models/transaction.dart';

class CategoryChips extends StatelessWidget {
  final List<Transaction> transactions;
  final String? selected;
  final ValueChanged<String?> onSelected;
  const CategoryChips({
    super.key,
    required this.transactions,
    required this.selected,
    required this.onSelected,
  });
  @override
  Widget build(BuildContext context) {
    final counts = <String, int>{};
    for (final t in transactions) {
      counts.update(t.category, (n) => n + 1, ifAbsent: () => 1);
    }
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: [
        ChoiceChip(
          label: Text('All (${transactions.length})'),
          selected: selected == null,
          onSelected: (_) => onSelected(null),
        ),
        for (final e in counts.entries)
          ChoiceChip(
            label: Text('${e.key} (${e.value})'),
            selected: selected == e.key,
            onSelected: (v) => onSelected(v ? e.key : null),
          ),
      ],
    );
  }
}
