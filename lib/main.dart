import 'package:flutter/material.dart';
import 'package:tugas_pbm/pages/login_page.dart';
import 'package:tugas_pbm/pages/catalog_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Task PBM',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.dark(
          primary: const Color(0xFF00E5FF),
          surface: const Color(0xFF0D0D0D),
          onSurface: Colors.white,
        ),
        scaffoldBackgroundColor: const Color(0xFF0D0D0D),
        useMaterial3: true,
      ),
      routes: {
        '/': (context) => const LoginPage(),
        '/catalog': (context) => const CatalogPage(),
      },
    );
  }
}