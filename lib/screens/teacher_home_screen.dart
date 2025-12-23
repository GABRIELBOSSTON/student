// lib/screens/teacher_home_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutterstudent/screens/add_task_screen.dart';
import 'package:flutterstudent/screens/edit_event_screen.dart';
import 'package:flutterstudent/screens/edit_profile_screen.dart';
import 'package:flutterstudent/screens/edit_task_screen.dart';
import 'package:flutterstudent/screens/event_charts_screen.dart';
import 'package:flutterstudent/screens/teacher_submissions_screen.dart';
import 'package:flutterstudent/services/auth_service.dart';
import 'package:flutterstudent/screens/add_event_screen.dart';

class TeacherHomeScreen extends StatefulWidget {
  const TeacherHomeScreen({super.key});

  @override
  State<TeacherHomeScreen> createState() => _TeacherHomeScreenState();
}

class _TeacherHomeScreenState extends State<TeacherHomeScreen> {
  int selectedIndex = 0;

  // Colors (Theme Updated - Blue/Cyan Gradient)
  final Color _bgColor = const Color(0xFF1F1D2B);
  final Color _cardColor = const Color(0xFF252836);
  final Color _accentColor = const Color(0xFF00B4DB); // New Cyan Blue
  final Color _textColor = const Color(0xFFFFFFFF);
  final Color _subTextColor = const Color(0xFF9CA3AF);

  final Gradient _primaryGradient = const LinearGradient(
    colors: [Color(0xFF0083B0), Color(0xFF00B4DB)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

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

  Widget _buildCustomCard({required Widget child, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _cardColor,
          borderRadius: BorderRadius.circular(20), // Lebih bulat
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
          // Sedikit efek border gradient tipis
          border: Border.all(color: Colors.white.withOpacity(0.05)),
        ),
        child: child,
      ),
    );
  }

  Widget _buildActionButton(String label, VoidCallback onPressed,
      {bool isPrimary = true}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      height: 55,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        gradient: isPrimary ? _primaryGradient : null,
        color: isPrimary ? null : _cardColor,
        border: isPrimary ? null : Border.all(color: _accentColor),
        boxShadow: isPrimary
            ? [
                BoxShadow(
                  color: _accentColor.withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                )
              ]
            : [],
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        ),
        onPressed: onPressed,
        child: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: isPrimary ? Colors.white : _accentColor,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      // Tasks Tab
      Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 20, 16, 12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text("Active Tasks",
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold)),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream:
                  FirebaseFirestore.instance.collection('tasks').snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData)
                  return Center(
                      child: CircularProgressIndicator(color: _accentColor));
                if (snapshot.data!.docs.isEmpty)
                  return Center(
                      child: Text("No tasks available",
                          style: TextStyle(color: _subTextColor)));

                return ListView.builder(
                  itemCount: snapshot.data!.docs.length,
                  itemBuilder: (context, index) {
                    var taskDoc = snapshot.data!.docs[index];
                    var task = taskDoc.data() as Map<String, dynamic>;
                    return _buildCustomCard(
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  EditTaskScreen(taskId: taskDoc.id))),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  _accentColor.withOpacity(0.2),
                                  _accentColor.withOpacity(0.05)
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(Icons.assignment_outlined,
                                color: _accentColor),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(task['title'] ?? 'No Title',
                                    style: TextStyle(
                                        color: _textColor,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16)),
                                const SizedBox(height: 4),
                                Text(
                                    '${task['subject'] ?? ''} • ${task['class'] ?? ''}',
                                    style: TextStyle(
                                        color: _subTextColor, fontSize: 12)),
                              ],
                            ),
                          ),
                          Icon(Icons.chevron_right, color: _subTextColor),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _cardColor,
              borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(30), topRight: Radius.circular(30)),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 20,
                    offset: const Offset(0, -5))
              ],
            ),
            child: Column(
              children: [
                _buildActionButton(
                    'Add New Task',
                    () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const AddTaskScreen()))),
                _buildActionButton(
                    'View Submissions',
                    () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const TeacherSubmissionsScreen())),
                    isPrimary: false),
              ],
            ),
          ),
        ],
      ),

      // Campus News Tab
      Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 20, 16, 12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text("Campus News",
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold)),
            ),
          ),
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
                          style: TextStyle(color: _subTextColor)));

                return ListView.builder(
                  itemCount: snapshot.data!.docs.length,
                  itemBuilder: (context, index) {
                    var eventDoc = snapshot.data!.docs[index];
                    var eventData = eventDoc.data() as Map<String, dynamic>?;
                    String category = eventData?['category'] ?? 'General';

                    return _buildCustomCard(
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              getImageForCategory(category),
                              width: 70,
                              height: 70,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Container(
                                      width: 70,
                                      height: 70,
                                      color: Colors.grey),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(eventData?['title'] ?? 'No Title',
                                    style: TextStyle(
                                        color: _textColor,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16)),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                      color: _accentColor.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(4)),
                                  child: Text(category,
                                      style: TextStyle(
                                          color: _accentColor,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold)),
                                ),
                                const SizedBox(height: 4),
                                Text(eventData?['description'] ?? '',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                        color: _subTextColor, fontSize: 12)),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: Icon(Icons.edit_note, color: _accentColor),
                            onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) =>
                                        EditEventScreen(eventId: eventDoc.id))),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _cardColor,
              borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(30), topRight: Radius.circular(30)),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 20,
                    offset: const Offset(0, -5))
              ],
            ),
            child: Column(
              children: [
                _buildActionButton(
                    'Post Campus News',
                    () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const AddEventScreen()))),
                _buildActionButton(
                    'View Graphs',
                    () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const EventChartsScreen())),
                    isPrimary: false),
              ],
            ),
          ),
        ],
      ),
    ];

    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: _bgColor,
        elevation: 0,
        title: const Text('Teacher Dashboard',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        flexibleSpace: Container(
          decoration: BoxDecoration(
              gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              _bgColor,
              _bgColor
            ], // Bisa diubah jika ingin header berwarna
          )),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person, color: Colors.white),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const EditProfileScreen())),
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.redAccent),
            onPressed: () async {
              await AuthService().signOut();
              if (mounted) Navigator.pushReplacementNamed(context, '/');
            },
          ),
        ],
      ),
      body: pages[selectedIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
            color: _cardColor,
            borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(24), topRight: Radius.circular(24))),
        child: BottomNavigationBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          currentIndex: selectedIndex,
          selectedItemColor: _accentColor,
          unselectedItemColor: _subTextColor,
          type: BottomNavigationBarType.fixed,
          onTap: (index) => setState(() => selectedIndex = index),
          items: const [
            BottomNavigationBarItem(
                icon: Icon(Icons.assignment), label: 'Tasks'),
            BottomNavigationBarItem(icon: Icon(Icons.campaign), label: 'News')
          ],
        ),
      ),
    );
  }
}
