import 'package:admin/pages/splash.page.dart';
import 'package:admin/widgets/auth_notifier.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  @override
  Widget build(BuildContext context) {
    final ThemeData jiujitsuDarkTheme = ThemeData(
      useMaterial3: false,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF151612),
      primaryColor: const Color(0xFFB71C1C),
      // Vermelho escuro
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFFB71C1C), // Vermelho escuro
        secondary: Color(0xFFFF5252), // Vermelho vibrante
        background: Color(0xFF222222),
        surface: Color(0xFF333333),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF222222),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: Colors.white),
        bodyMedium: TextStyle(color: Colors.white70),
        titleLarge: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      iconTheme: const IconThemeData(color: Colors.redAccent),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: Color(0xFFB71C1C),
        foregroundColor: Colors.white,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFB71C1C),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: const Color(0xFFCCCCCC), // Vermelho vibrante
          textStyle: const TextStyle(fontSize: 16),
        ),
      ),
    );

    return ChangeNotifierProvider(
      create: (_) => AuthNotifier(),
      child: MaterialApp(
        title: 'Admin',
        home: SplashPage(),
        theme: jiujitsuDarkTheme,
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
