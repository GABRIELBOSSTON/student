// lib/screens/edit_profile_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutterstudent/screens/student_home_screen.dart';
import 'package:flutterstudent/screens/teacher_home_screen.dart';

class EditProfileScreen extends StatefulWidget {
  final bool isInitial;
  const EditProfileScreen({super.key, this.isInitial = false});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _nimController = TextEditingController();
  String _class = 'IT 1';
  String? _role;
  List<String> _subjects = [];
  bool _isLoading = true;

  final List<String> _availableSubjects = [
    'Web Programming',
    'Database Management',
    'Networking',
    'Software Engineering',
    'Data Structures',
    'Algorithms',
  ];

  // Theme Colors
  final Color _inputFill = const Color(0xFF25252D);
  final Color _accentColor = const Color(0xFF00F5D4); // Mint
  final Color _textColor = Colors.white;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      if (mounted) {
        setState(() {
          _role = doc.data()?['role'];
          _nameController.text = doc.data()?['name'] ?? '';
          _nimController.text = doc.data()?['nim'] ?? '';
          _class = doc.data()?['class'] ?? 'IT 1';
          _subjects = List<String>.from(doc.data()?['subjects'] ?? []);
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final updates = {
          'name': _nameController.text,
          'profile_complete': true,
        };
        if (_role == 'student') {
          updates.addAll({
            'nim': _nimController.text,
            'class': _class,
          });
        } else if (_role == 'teacher') {
          updates['subjects'] = _subjects;
        }
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .update(updates);
        if (!mounted) return;
        if (_role == 'student') {
          Navigator.pushReplacement(context,
              MaterialPageRoute(builder: (_) => const StudentHomeScreen()));
        } else {
          Navigator.pushReplacement(context,
              MaterialPageRoute(builder: (_) => const TeacherHomeScreen()));
        }
      }
    }
  }

  InputDecoration _buildDecor(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.grey),
      filled: true,
      fillColor: _inputFill,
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
    if (_isLoading)
      return const Scaffold(
          backgroundColor: Color(0xFF121212),
          body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title:
            const Text('Edit Profile', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF121212), Color(0xFF1E1E24)],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 80),
                Center(
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: _inputFill,
                      shape: BoxShape.circle,
                      border: Border.all(color: _accentColor, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: _accentColor.withOpacity(0.2),
                          blurRadius: 15,
                        ),
                      ],
                    ),
                    child: const Icon(Icons.person,
                        size: 50, color: Colors.white70),
                  ),
                ),
                const SizedBox(height: 30),
                TextFormField(
                  controller: _nameController,
                  style: TextStyle(color: _textColor),
                  decoration: _buildDecor('Full Name'),
                  validator: (value) => value!.isEmpty ? 'Enter name' : null,
                ),
                const SizedBox(height: 20),
                if (_role == 'teacher') ...[
                  Text('Subjects Taught',
                      style: TextStyle(
                          color: _textColor,
                          fontSize: 16,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Container(
                    decoration: BoxDecoration(
                        color: _inputFill,
                        borderRadius: BorderRadius.circular(12),
                        border:
                            Border.all(color: Colors.white.withOpacity(0.05))),
                    child: Column(
                      children: _availableSubjects
                          .map((sub) => CheckboxListTile(
                                title: Text(sub,
                                    style: TextStyle(color: _textColor)),
                                activeColor: _accentColor,
                                checkColor: Colors.black,
                                value: _subjects.contains(sub),
                                onChanged: (bool? value) {
                                  setState(() {
                                    if (value!) {
                                      _subjects.add(sub);
                                    } else {
                                      _subjects.remove(sub);
                                    }
                                  });
                                },
                              ))
                          .toList(),
                    ),
                  ),
                ],
                if (_role == 'student') ...[
                  TextFormField(
                    controller: _nimController,
                    style: TextStyle(color: _textColor),
                    decoration: _buildDecor('Student ID (NIM)'),
                    validator: (value) => value!.isEmpty ? 'Enter NIM' : null,
                  ),
                  const SizedBox(height: 20),
                  Text('Class / Major',
                      style: TextStyle(
                          color: _textColor,
                          fontSize: 16,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Container(
                    decoration: BoxDecoration(
                        color: _inputFill,
                        borderRadius: BorderRadius.circular(12),
                        border:
                            Border.all(color: Colors.white.withOpacity(0.05))),
                    child: Column(
                      children: ['IT 1', 'IT 2', 'IT 3', 'IT 4', 'IT 5', 'IT 6']
                          .map((cls) {
                        return RadioListTile<String>(
                          title: Text(cls, style: TextStyle(color: _textColor)),
                          value: cls,
                          groupValue: _class,
                          activeColor: _accentColor,
                          onChanged: (value) => setState(() => _class = value!),
                        );
                      }).toList(),
                    ),
                  ),
                ],
                const SizedBox(height: 40),
                Container(
                  width: double.infinity,
                  height: 50,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                        colors: [Color(0xFF00F5D4), Color(0xFF00BBF9)]),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent),
                    onPressed: _saveProfile,
                    child: const Text('Save Changes',
                        style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: 16)),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
