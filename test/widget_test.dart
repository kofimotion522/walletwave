import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:walletwave/main.dart';

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  testWidgets('WalletWave loads successfully', (tester) async {
    await tester.pumpWidget(const WalletWaveApp());
    await tester.pumpAndSettle();

    expect(find.text('WalletWave'), findsOneWidget);
    expect(find.text('Financial dashboard'), findsOneWidget);
    expect(find.text('Total balance'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
