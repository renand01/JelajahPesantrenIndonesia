import 'package:flutter/material.dart';
import 'views/provinsi_page.dart';

void main() {
  runApp(const PesantrenApp());
}

class PesantrenApp extends StatelessWidget {
  const PesantrenApp({super.key});

  @override
  Widget build(BuildContext context) {
    const Color darkTeal = Color(0xFF1D4F60);
    const Color lightMint = Color(0xFFC4E6C3);

    return MaterialApp(
      title: 'Informasi Pesantren Indonesia',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF8FAF9),
        colorScheme: ColorScheme.fromSeed(
          seedColor: darkTeal,
          primary: darkTeal,
          secondary: lightMint,
          surface: Colors.white,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: darkTeal,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
      ),
      home: const ProvinsiPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}