import 'package:flutter/material.dart';

import 'screens/dashboard_screen.dart';
import 'package:provider/provider.dart';
import 'providers/transaction_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(ChangeNotifierProvider(create: (_) => TransactionProvider()..load(), child: const WalletWaveApp()));
}

class WalletWaveApp extends StatefulWidget {
  const WalletWaveApp({super.key});
  @override
  State<WalletWaveApp> createState() => _WalletWaveAppState();
}

class _WalletWaveAppState extends State<WalletWaveApp> {
  bool dark = false;
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'WalletWave',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF087F65)),
      scaffoldBackgroundColor: const Color(0xFFF0F5F4),
    ),
    darkTheme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF43BFA4),
        brightness: Brightness.dark,
      ),
    ),
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    home: DashboardScreen(onToggleTheme: () => setState(() => dark = !dark)),
  );
}
