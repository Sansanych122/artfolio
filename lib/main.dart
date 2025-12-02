import 'package:art_gallery/notifiers/gallery_notifier.dart';
import 'package:art_gallery/repositories/auth_repository.dart';
import 'package:art_gallery/screens/gallery_page.dart';
import 'package:art_gallery/screens/login_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide User; // Додано
import 'firebase_options.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Ініціалізація Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await Supabase.initialize(
    url: 'https://bwdtyjrrrhcczuwkhocu.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJ3ZHR5anJycmhjY3p1d2tob2N1Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjQxOTU5MTYsImV4cCI6MjA3OTc3MTkxNn0.1HrpR6W9rLtF12XIbMXp2O7-aY2zMeCuQsu-SPFxgew',
  );

  runApp(ArtFolioApp());
}

class ArtFolioApp extends StatelessWidget {
  final AuthRepository _authRepository = AuthRepository();

  ArtFolioApp({super.key});

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = Color(0xFF6366F1);

    return MaterialApp(
      title: 'ArtFolio',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: primaryColor,
        scaffoldBackgroundColor: Color(0xFFF9FAFB),
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryColor,
          background: Color(0xFFF9FAFB),
          brightness: Brightness.light,
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: primaryColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: primaryColor, width: 2),
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        useMaterial3: true,
      ),
      home: StreamBuilder<User?>(
        stream: _authRepository.authStateChanges,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Scaffold(body: Center(child: CircularProgressIndicator()));
          }

          if (snapshot.hasData) {
            return ChangeNotifierProvider(
              create: (context) => GalleryNotifier()..fetchArtworks(), // Одразу вантажимо дані
              child: GalleryPage(onLogout: _authRepository.signOut),
            );
          }

          return LoginPage();
        },
      ),
    );
  }
}