import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/lock_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  runApp(const MeraApp());
}

class MeraApp extends StatelessWidget {
  const MeraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mera App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0A0A14),
        colorScheme: const ColorScheme.dark(
          primary:   Color(0xFFC084FC),
          secondary: Color(0xFF7C3AED),
          surface:   Color(0xFF12121F),
          error:     Color(0xFFF87171),
        ),
        textTheme: GoogleFonts.poppinsTextTheme(
          ThemeData.dark().textTheme,
        ),
        useMaterial3: true,
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
      ),
      home: const LockScreen(),
    );
  }
}

// ── App Colors ────────────────────────────────────────────────────────────────
class AppColors {
  static const bg      = Color(0xFF0A0A14);
  static const surface = Color(0xFF12121F);
  static const card    = Color(0xFF1A1A2E);
  static const accent  = Color(0xFFC084FC);
  static const accent2 = Color(0xFF7C3AED);
  static const gold    = Color(0xFFFBBF24);
  static const green   = Color(0xFF34D399);
  static const red     = Color(0xFFF87171);
  static const blue    = Color(0xFF60A5FA);
  static const muted   = Color(0xFF6B7280);
  static const border  = Color(0x12FFFFFF);
  static const text    = Color(0xFFF1F1F1);

  static const avatarColors = [
    Color(0xFFC084FC), Color(0xFF60A5FA), Color(0xFF34D399),
    Color(0xFFFBBF24), Color(0xFFF87171), Color(0xFFFB923C),
  ];

  static const spineColors = [
    Color(0xFFC084FC), Color(0xFF60A5FA), Color(0xFF34D399),
    Color(0xFF7C3AED), Color(0xFFFBBF24), Color(0xFFF87171),
  ];
}
