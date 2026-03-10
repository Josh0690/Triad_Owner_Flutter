import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/app_state.dart';
import 'theme/app_theme.dart';
import 'screens/app_shell.dart';

void main() {
  runApp(const TriadCoffeeApp());
}

class TriadCoffeeApp extends StatelessWidget {
  const TriadCoffeeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppState(),
      child: Consumer<AppState>(
        builder: (context, state, _) {
          return MaterialApp(
            title: 'Triad Coffee Roaster',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.materialTheme(state.themeMode),
            home: const AppShell(),
          );
        },
      ),
    );
  }
}
