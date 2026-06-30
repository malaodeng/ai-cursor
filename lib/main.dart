import 'package:flutter/material.dart';
import 'theme.dart';
import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ZhaoshengApp());
}

class ZhaoshengApp extends StatelessWidget {
  const ZhaoshengApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '招生获客助手',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const HomeScreen(),
    );
  }
}
