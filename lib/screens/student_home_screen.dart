// lib/screens/student_home_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutterstudent/screens/edit_profile_screen.dart';
import 'package:flutterstudent/screens/student_grades_screen.dart';
import 'package:flutterstudent/screens/submit_answer_screen.dart';
import 'package:flutterstudent/services/auth_service.dart';

class StudentHomeScreen extends StatefulWidget {
  const StudentHomeScreen({super.key});

  @override
  State<StudentHomeScreen> createState() => _StudentHomeScreenState();
}

class _StudentHomeScreenState extends State<StudentHomeScreen> {
  int selectedIndex = 0;
  String? className;
  String? studentName;

  // New Blue Theme Colors
  final Color _bgColor = const Color(0xFF0D1B2A); // Deep Navy
  final Color _cardColor =
      const Color(0xFF1B263B).withOpacity(0.9); // Card Navy
  final Color _accentColor = const Color(0xFF00B4DB); // Cyan
  final Color _textColor = const Color(0xFFFFFFFF);
  final Color _subTextColor = const Color(0xFF9CA3AF);

  // GAMBAR BARU (UNSPLASH)
  String getImageForCategory(String? category) {
    category ??= 'Unknown';
    switch (category) {
      case 'Academic':
        return 'https://images.unsplash.com/photo-1497633762265-9d179a990aa6?auto=format&fit=crop&w=150&q=80';
      case 'Holiday':
        return 'https://images.unsplash.com/photo-1476514525535-07fb3b4ae5f1?auto=format&fit=crop&w=150&q=80';
      case 'Urgent':
        return 'https://images.unsplash.com/photo-1590373866348-132d43cb8d23?auto=format&fit=crop&w=150&q=80';
      default:
        return 'https://images.unsplash.com/photo-1557804506-669a67965ba0?auto=format&fit=crop&w=150&q=80';
    }
  }

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      if (mounted) {
        setState(() {
          className = doc.data()?['class'];
          studentName = doc.data()?['name'] ?? 'Student';
        });
      }
    }
  }

  String _daysLeft(Timestamp? deadline) {
    if (deadline == null) return '';
    final days = deadline.toDate().difference(DateTime.now()).inDays;
    return days > 0 ? '($days days left)' : '(Overdue)';
  }

  Future<bool> _hasSubmitted(String taskId) async {
    final user = FirebaseAuth.instance.currentUser;
    final sub = await FirebaseFirestore.instance
        .collection('submissions')
        .where('task_id', isEqualTo: taskId)
        .where('user_id', isEqualTo: user?.uid)
        .limit(1)
        .get();
    return sub.docs.isNotEmpty;
  }

  Future<String?> _getSubmissionId(String taskId) async {
    final user = FirebaseAuth.instance.currentUser;
    final sub = await FirebaseFirestore.instance
        .collection('submissions')
        .where('task_id', isEqualTo: taskId)
        .where('user_id', isEqualTo: user?.uid)
        .limit(1)
        .get();
    return sub.docs.isNotEmpty ? sub.docs.first.id : null;
  }

  Widget _buildGlassCard({required Widget child}) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _accentColor.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 5))
        ],
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (className == null)
      return Scaffold(
          backgroundColor: _bgColor,
          body: Center(child: CircularProgressIndicator(color: _accentColor)));

    final pages = [
      // Tasks
      Column(children: [
        const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Align(
                alignment: Alignment.centerLeft,
                child: Text('Your Tasks',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold)))),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('tasks')
                .where('class', isEqualTo: className)
                .snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData)
                return Center(
                    child: CircularProgressIndicator(color: _accentColor));
              if (snapshot.data!.docs.isEmpty)
                return Center(
                    child: Text("No tasks assigned yet",
                        style: TextStyle(color: Colors.grey)));
              return ListView.builder(
                itemCount: snapshot.data!.docs.length,
                itemBuilder: (context, index) {
                  var taskDoc = snapshot.data!.docs[index];
                  var task = taskDoc.data() as Map<String, dynamic>;
                  return FutureBuilder<bool>(
                    future: _hasSubmitted(taskDoc.id),
                    builder: (context, subSnapshot) {
                      bool hasSubmitted = subSnapshot.data ?? false;
                      return _buildGlassCard(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                        child: Text(task['title'] ?? 'No Title',
                                            style: TextStyle(
                                                color: _textColor,
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold))),
                                    if (hasSubmitted)
                                      const Icon(Icons.check_circle,
                                          color: Colors.greenAccent),
                                  ]),
                              const SizedBox(height: 4),
                              Text(
                                  '${task['description'] ?? ''} ${_daysLeft(task['deadline'])}',
                                  style: TextStyle(color: _subTextColor)),
                              const SizedBox(height: 12),
                              Align(
                                  alignment: Alignment.centerRight,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          Color(0xFF0083B0),
                                          Color(0xFF00B4DB)
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.transparent,
                                          shadowColor: Colors.transparent,
                                          shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12))),
                                      onPressed: () async {
                                        String? subId =
                                            await _getSubmissionId(taskDoc.id);
                                        if (context.mounted) {
                                          Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                  builder: (_) =>
                                                      SubmitAnswerScreen(
                                                          taskId: taskDoc.id,
                                                          submissionId:
                                                              subId)));
                                        }
                                      },
                                      child: Text(
                                          hasSubmitted
                                              ? 'Edit Submission'
                                              : 'Submit Answer',
                                          style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold)),
                                    ),
                                  )),
                            ]),
                      );
                    },
                  );
                },
              );
            },
          ),
        ),
      ]),
      // News
      Column(children: [
        const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Align(
                alignment: Alignment.centerLeft,
                child: Text('Campus News',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold)))),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('events')
                .orderBy('created_at', descending: true)
                .snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData)
                return Center(
                    child: CircularProgressIndicator(color: _accentColor));
              if (snapshot.data!.docs.isEmpty)
                return Center(
                    child: Text("No news available",
                        style: TextStyle(color: Colors.grey)));

              return ListView.builder(
                itemCount: snapshot.data!.docs.length,
                itemBuilder: (context, index) {
                  var event =
                      snapshot.data!.docs[index].data() as Map<String, dynamic>;
                  return _buildGlassCard(
                    child: Row(children: [
                      ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                              getImageForCategory(event['category']),
                              width: 80,
                              height: 80,
                              fit: BoxFit.cover)),
                      const SizedBox(width: 16),
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(event['title'] ?? '',
                                style: TextStyle(
                                    color: _textColor,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold)),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                  color: _accentColor.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(4)),
                              child: Text(event['category'] ?? 'Info',
                                  style: TextStyle(
                                      color: _accentColor,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold)),
                            ),
                            const SizedBox(height: 8),
                            Text(event['description'] ?? '',
                                style: TextStyle(
                                    color: _subTextColor, fontSize: 12),
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis),
                          ])),
                    ]),
                  );
                },
              );
            },
          ),
        ),
      ]),
      const StudentGradesScreen(),
    ];

    return Scaffold(
      extendBody: true,
      body: Container(
        decoration: BoxDecoration(
            gradient: LinearGradient(
                colors: [_bgColor, Color(0xFF162447)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight)),
        child: SafeArea(
          child: Column(children: [
            // HEADER
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Welcome back,',
                          style: TextStyle(color: Colors.grey, fontSize: 14)),
                      Text(studentName ?? 'Student',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                  Row(
                    children: [
                      // TOMBOL PROFILE
                      GestureDetector(
                        onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const EditProfileScreen())),
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                              gradient: LinearGradient(colors: [
                                Color(0xFF0083B0),
                                Color(0xFF00B4DB)
                              ]),
                              shape: BoxShape.circle),
                          child: CircleAvatar(
                              radius: 20,
                              backgroundColor: _cardColor,
                              child: Icon(Icons.person, color: Colors.white)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // TOMBOL LOGOUT
                      IconButton(
                        icon: const Icon(Icons.logout, color: Colors.redAccent),
                        onPressed: () async {
                          await AuthService().signOut();
                          if (mounted)
                            Navigator.pushReplacementNamed(context, '/');
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),

            Expanded(child: pages[selectedIndex]),
          ]),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1B263B), // Navy lighter for TabBar
          border: Border(top: BorderSide(color: _accentColor.withOpacity(0.1))),
        ),
        child: BottomNavigationBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          currentIndex: selectedIndex,
          selectedItemColor: _accentColor,
          unselectedItemColor: Colors.grey,
          type: BottomNavigationBarType.fixed,
          onTap: (index) => setState(() => selectedIndex = index),
          items: const [
            BottomNavigationBarItem(
                icon: Icon(Icons.assignment), label: 'Tasks'),
            BottomNavigationBarItem(icon: Icon(Icons.campaign), label: 'News'),
            BottomNavigationBarItem(icon: Icon(Icons.school), label: 'Grades')
          ],
        ),
      ),
    );
  }
}
