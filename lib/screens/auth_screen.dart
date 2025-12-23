// lib/screens/auth_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutterstudent/screens/edit_profile_screen.dart';
import 'package:flutterstudent/screens/student_home_screen.dart';
import 'package:flutterstudent/screens/teacher_home_screen.dart';
import 'package:flutterstudent/services/auth_service.dart';

class AuthScreen extends StatefulWidget {
  final bool isLogin;
  const AuthScreen({super.key, required this.isLogin});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  String _role = 'student';
  late bool _isLogin;
  String? _errorMessage;

  // Cyber Mint Theme
  final Color _bgDark = const Color(0xFF121212);
  final Color _cardColor = const Color(0xFF25252D);
  final Color _accentColor = const Color(0xFF00F5D4); // Mint
  final Color _secondaryAccent = const Color(0xFF00BBF9); // Blue

  @override
  void initState() {
    super.initState();
    _isLogin = widget.isLogin;
  }

  Future<void> _submit() async {
    setState(() => _errorMessage = null);
    if (_formKey.currentState!.validate()) {
      try {
        User? user;
        if (_isLogin) {
          user = await AuthService()
              .signIn(_emailController.text, _passwordController.text);
        } else {
          user = await AuthService()
              .register(_emailController.text, _passwordController.text);
          if (user != null) {
            await FirebaseFirestore.instance
                .collection('users')
                .doc(user.uid)
                .set({
              'email': _emailController.text,
              'role': _role,
              'name': _nameController.text,
              'profile_complete': false,
            });
          }
        }
        if (user != null) {
          final doc = await FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .get();
          final role = doc.data()?['role'] as String?;
          final profileComplete =
              doc.data()?['profile_complete'] as bool? ?? false;

          if (!mounted) return;

          if (profileComplete) {
            if (role == 'student') {
              Navigator.pushReplacement(context,
                  MaterialPageRoute(builder: (_) => const StudentHomeScreen()));
            } else if (role == 'teacher') {
              Navigator.pushReplacement(context,
                  MaterialPageRoute(builder: (_) => const TeacherHomeScreen()));
            }
          } else {
            Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                    builder: (_) => const EditProfileScreen(isInitial: true)));
          }
        }
      } catch (e) {
        if (mounted) setState(() => _errorMessage = e.toString());
      }
    }
  }

  InputDecoration _buildDecor(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.grey),
      prefixIcon: Icon(icon, color: _accentColor),
      filled: true,
      fillColor: _bgDark, // Input lebih gelap dari card
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.05))),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: _accentColor)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_bgDark, const Color(0xFF1E1E24)],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // --- LOGO BARU (Rocket Launch) ---
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [_accentColor, _secondaryAccent],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: _accentColor.withOpacity(0.4),
                        blurRadius: 30,
                        offset: const Offset(0, 10),
                      )
                    ],
                  ),
                  child: const Icon(
                    Icons.rocket_launch_rounded,
                    size: 60,
                    color: Colors.black, // Kontras dengan background terang
                  ),
                ),
                const SizedBox(height: 40),

                // --- CARD LOGIN/REGISTER ---
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: _cardColor,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white.withOpacity(0.05)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.5),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      )
                    ],
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        // Toggle Switch Title
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            GestureDetector(
                              onTap: () => setState(() => _isLogin = true),
                              child: Column(
                                children: [
                                  Text(
                                    "LOGIN",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color:
                                          _isLogin ? _accentColor : Colors.grey,
                                    ),
                                  ),
                                  if (_isLogin)
                                    Container(
                                      margin: const EdgeInsets.only(top: 4),
                                      height: 2,
                                      width: 40,
                                      color: _accentColor,
                                    )
                                ],
                              ),
                            ),
                            const SizedBox(width: 30),
                            GestureDetector(
                              onTap: () => setState(() => _isLogin = false),
                              child: Column(
                                children: [
                                  Text(
                                    "REGISTER",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: !_isLogin
                                          ? _secondaryAccent
                                          : Colors.grey,
                                    ),
                                  ),
                                  if (!_isLogin)
                                    Container(
                                      margin: const EdgeInsets.only(top: 4),
                                      height: 2,
                                      width: 60,
                                      color: _secondaryAccent,
                                    )
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 30),

                        // Error Message
                        if (_errorMessage != null)
                          Container(
                            padding: const EdgeInsets.all(12),
                            margin: const EdgeInsets.only(bottom: 20),
                            decoration: BoxDecoration(
                                color: Colors.red.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.redAccent)),
                            child: Row(
                              children: [
                                const Icon(Icons.error_outline,
                                    color: Colors.redAccent, size: 20),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(_errorMessage!,
                                      style: const TextStyle(
                                          color: Colors.redAccent,
                                          fontSize: 12)),
                                ),
                              ],
                            ),
                          ),

                        // Input Fields
                        TextFormField(
                          controller: _emailController,
                          style: const TextStyle(color: Colors.white),
                          decoration:
                              _buildDecor('Email', Icons.email_outlined),
                          validator: (value) =>
                              value!.isEmpty ? 'Enter email' : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _passwordController,
                          style: const TextStyle(color: Colors.white),
                          decoration:
                              _buildDecor('Password', Icons.lock_outline),
                          obscureText: true,
                          validator: (value) =>
                              value!.isEmpty ? 'Enter password' : null,
                        ),

                        // Register Only Fields
                        if (!_isLogin) ...[
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _nameController,
                            style: const TextStyle(color: Colors.white),
                            decoration:
                                _buildDecor('Full Name', Icons.person_outline),
                            validator: (value) =>
                                value!.isEmpty ? 'Enter name' : null,
                          ),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                                color: _bgDark,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                    color: Colors.white.withOpacity(0.05))),
                            child: DropdownButtonFormField<String>(
                              value: _role,
                              dropdownColor: _cardColor,
                              style: const TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                  border: InputBorder.none,
                                  prefixIcon: Icon(Icons.badge_outlined,
                                      color: _accentColor)),
                              items: const [
                                DropdownMenuItem(
                                    value: 'student', child: Text('Student')),
                                DropdownMenuItem(
                                    value: 'teacher', child: Text('Teacher'))
                              ],
                              onChanged: (value) =>
                                  setState(() => _role = value!),
                            ),
                          ),
                        ],
                        const SizedBox(height: 30),

                        // Action Button
                        Container(
                          width: double.infinity,
                          height: 55,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: _isLogin
                                  ? [_accentColor, const Color(0xFF00C4B4)]
                                  : [_secondaryAccent, const Color(0xFF0090C0)],
                            ),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color:
                                    (_isLogin ? _accentColor : _secondaryAccent)
                                        .withOpacity(0.3),
                                blurRadius: 20,
                                offset: const Offset(0, 5),
                              )
                            ],
                          ),
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12))),
                            onPressed: _submit,
                            child: Text(
                              _isLogin ? 'LOGIN' : 'CREATE ACCOUNT',
                              style: const TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
