import 'package:flutter/material.dart';
import 'services/local_storage_service.dart';
import 'views/login_page.dart';
import 'views/provinsi_page.dart';

void main() {
  runApp(const PesantrenApp());
}

class PesantrenApp extends StatelessWidget {
  const PesantrenApp({super.key});

  @override
  Widget build(BuildContext context) {
    const Color darkTeal = Color(0xFF1A6B5A);
    const Color headerGreen = Color(0xFF1B7B6A);
    const Color lightGreenBg = Color(0xFFE8F5E9);

    return MaterialApp(
      title: 'Jelajah Pesantren Indonesia',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: lightGreenBg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: darkTeal,
          primary: darkTeal,
          secondary: headerGreen,
          surface: Colors.white,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: darkTeal,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      home: const AuthGate(),
      debugShowCheckedModeBanner: false,
    );
   }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late Future<Map<String, String>?> _sessionFuture;

  @override
  void initState() {
    super.initState();
    _sessionFuture = LocalStorageService.getCurrentUser();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, String>?>(
      future: _sessionFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: Color(0xFFE8F5E9),
            body: Center(
              child: CircularProgressIndicator(color: Color(0xFF1A6B5A)),
            ),
          );
        }
        if (snapshot.data != null) {
          return const ProvinsiPage();
        }
        return const LoginPage();
      },
    );
  }
}
