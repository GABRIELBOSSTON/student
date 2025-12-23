// lib/screens/student_profile_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutterstudent/screens/student_home_screen.dart';

class StudentProfileScreen extends StatefulWidget {
  const StudentProfileScreen({super.key});

  @override
  State<StudentProfileScreen> createState() => _StudentProfileScreenState();
}

class _StudentProfileScreenState extends State<StudentProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _studentIdController = TextEditingController();
  final _classController = TextEditingController();

  // Theme Constants (Dark Blue Theme)
  final Color _bgColor = const Color(0xFF0D1B2A); // Biru Tua Gelap
  final Color _cardColor = const Color(0xFF1B263B); // Biru Navy
  final Color _accentColor = const Color(0xFF00B4DB); // Cyan Blue
  final Color _textColor = const Color(0xFFFFFFFF);
  final Color _subTextColor = const Color(0xFF9CA3AF);

  Future<void> _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .update({
          'name': _nameController.text,
          'student_id': _studentIdController.text,
          'class': _classController.text,
          'profile_complete': true,
        });
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const StudentHomeScreen()),
          );
        }
      }
    }
  }

  InputDecoration _buildInputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: _subTextColor),
      prefixIcon: Icon(icon, color: _accentColor), // Icon jadi aksen
      filled: true,
      fillColor: _cardColor,
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: _accentColor.withOpacity(0.2)),
        borderRadius: BorderRadius.circular(16),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: _accentColor),
        borderRadius: BorderRadius.circular(16),
      ),
      errorBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Colors.redAccent),
        borderRadius: BorderRadius.circular(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: _bgColor,
        elevation: 0,
        title: const Text(
          'Complete Profile',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Avatar placeholder styled
              Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  color: _cardColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: _accentColor, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: _accentColor.withOpacity(0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    )
                  ],
                ),
                child: Icon(Icons.person, size: 60, color: _subTextColor),
              ),
              const SizedBox(height: 32),

              TextFormField(
                controller: _nameController,
                style: TextStyle(color: _textColor),
                decoration: _buildInputDecoration(
                  'Full Name',
                  Icons.person_outline,
                ),
                validator: (value) => value!.isEmpty ? 'Enter name' : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _studentIdController,
                style: TextStyle(color: _textColor),
                decoration: _buildInputDecoration(
                  'Student ID (NIM)',
                  Icons.badge_outlined,
                ),
                validator: (value) =>
                    value!.isEmpty ? 'Enter student ID' : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _classController,
                style: TextStyle(color: _textColor),
                decoration: _buildInputDecoration(
                  'Class / Major',
                  Icons.school_outlined,
                ),
                validator: (value) => value!.isEmpty ? 'Enter class' : null,
              ),
              const SizedBox(height: 40),

              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0083B0), Color(0xFF00B4DB)],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: _accentColor.withOpacity(0.4),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: _saveProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Save Profile',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
