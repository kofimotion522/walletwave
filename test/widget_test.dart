import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:walletwave/main.dart';
import 'package:walletwave/providers/transaction_provider.dart';
import 'week4_provider_test.dart' show FakeRepository;

void main() {
  testWidgets('WalletWave loads successfully', (tester) async {
    final p = TransactionProvider(repository: FakeRepository(), readBudget: () async => null);
    addTearDown(p.dispose);
    await p.load();
    expect(p.loadFailed, isFalse);
    await tester.pumpWidget(ChangeNotifierProvider.value(value: p, child: const WalletWaveApp()));
    await tester.pumpAndSettle();
    expect(find.text('WalletWave'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
