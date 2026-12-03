import 'package:material_ui/material_ui.dart';

import 'screens/dashboard_screen.dart';

void main() => runApp(const WalletWaveApp());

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
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF102D46)),
      scaffoldBackgroundColor: const Color(0xFFF5F7FA),
    ),
    darkTheme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF245C73),
        brightness: Brightness.dark,
      ),
    ),
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    home: DashboardScreen(onToggleTheme: () => setState(() => dark = !dark)),
  );
}
