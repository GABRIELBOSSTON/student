// lib/main.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutterstudent/firebase_options.dart'; // <--- SUDAH DIPERBAIKI
import 'package:flutterstudent/screens/auth_screen.dart'; // <--- SUDAH DIPERBAIKI

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Student Manage App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        // Tambahkan dark theme agar sesuai konsep
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF1F1D2B),
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          // Jika user ada (login), cek role (opsional) atau lempar ke Home masing-masing
          // Untuk simplifikasi AuthScreen akan handle routing awal
          if (snapshot.hasData) {
            // Kita biarkan AuthScreen yang handle logika redirect kalau user sudah login
            // Tapi idealnya di sini kita cek user role dari Firestore.
            // Agar cepat, kita return AuthScreen dulu, nanti AuthScreen akan auto-redirect
            return const AuthScreen(isLogin: true);
          }
          return const AuthScreen(isLogin: true);
        },
      ),
    );
  }
}
