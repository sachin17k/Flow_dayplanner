import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'state/app_state.dart';
import 'screens/main_layout.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(
      create: (context) => AppState(),
      child: const DaybookApp(),
    ),
  );
}

class DaybookApp extends StatelessWidget {
  const DaybookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Daybook RPG Planner',
      debugShowCheckedModeBanner: false,
      home: MainLayout(),
    );
  }
}
