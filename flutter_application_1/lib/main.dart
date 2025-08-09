import 'package:flutter/material.dart';
import 'kelola_barang_page.dart';
import 'login_page.dart';
import 'keranjang_page.dart';
import 'transaksi_page.dart';
import 'reporting_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'tools_page.dart';

void main() {
  runApp(const MyApp());
}

// ...existing code...
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _isLoading = true;
  bool _isLoggedIn = false;
  Color _themeColor = const Color(0xFFFF4081);
  String? _fontFamily;
  String? _logoPath;
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    _checkLogin();
    _loadThemeSettings();
  }

  Future<void> _loadThemeSettings() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? colorValue = prefs.getInt('theme_color');
    String? font = prefs.getString('theme_font');
    String? logo = prefs.getString('logo_path');
    setState(() {
      if (colorValue != null) _themeColor = Color(colorValue);
      _fontFamily = (font != null && font.isNotEmpty) ? font : null;
      _logoPath = (logo != null && logo.isNotEmpty) ? logo : null;
    });
  }

  Future<void> _checkLogin() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
      _isLoading = false;
    });
  }

  void _handleNavigationChange() async {
    // Cek ulang status login setiap kali pindah halaman utama
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final loggedIn = prefs.getBool('isLoggedIn') ?? false;
    if (loggedIn != _isLoggedIn) {
      setState(() {
        _isLoggedIn = loggedIn;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const MaterialApp(
        home: Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }
    return MaterialApp(
      navigatorKey: _navigatorKey,
      title: 'Ayya Skincare Shop',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: _themeColor),
        fontFamily: _fontFamily != null && _fontFamily!.isNotEmpty
            ? _fontFamily
            : null,
        useMaterial3: true,
        textTheme: ThemeData.light().textTheme.apply(
          bodyColor: Color(0xFF2196F3), // biru awan
          displayColor: Color(0xFF2196F3),
        ),
      ),
      locale: const Locale('id', 'ID'),
      supportedLocales: const [Locale('id', 'ID'), Locale('en', 'US')],
      localizationsDelegates: [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      initialRoute: _isLoggedIn ? '/dashboard' : '/login',
      routes: {
        '/login': (context) =>
            LoginPage(onLogin: _handleNavigationChange, logoPath: _logoPath),
        '/dashboard': (context) =>
            KelolaBarangPage(onLogout: _handleNavigationChange),
        '/keranjang': (context) => const KeranjangPage(),
        '/transaksi': (context) => const TransaksiPage(),
        '/reporting': (context) => const ReportingPage(),
        '/tools': (context) => ToolsPage(
          onThemeChanged: () async {
            await _loadThemeSettings();
            setState(() {});
          },
        ),
      },
      debugShowCheckedModeBanner: false,
    );
  }
}
