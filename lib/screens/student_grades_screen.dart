// lib/screens/student_grades_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class StudentGradesScreen extends StatefulWidget {
  const StudentGradesScreen({super.key});

  @override
  State<StudentGradesScreen> createState() => _StudentGradesScreenState();
}

class _StudentGradesScreenState extends State<StudentGradesScreen> {
  String? _selectedTeacherId;

  // Blue Theme Styles
  final Color _cardColor = const Color(0xFF1B263B).withOpacity(0.8);
  final Color _textColor = const Color(0xFFFFFFFF);
  final Color _accentColor = const Color(0xFF00B4DB);

  Widget _buildListContainer(Widget child) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            'Your Performance',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('submissions')
                .where(
                  'user_id',
                  isEqualTo: FirebaseAuth.instance.currentUser?.uid,
                )
                .snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData)
                return Center(
                    child: CircularProgressIndicator(color: _accentColor));
              return ListView.builder(
                itemCount: snapshot.data!.docs.length,
                itemBuilder: (context, index) {
                  var subDoc = snapshot.data!.docs[index];
                  var sub = subDoc.data() as Map<String, dynamic>;
                  double? grade = sub['grade'];
                  return FutureBuilder<DocumentSnapshot>(
                    future: FirebaseFirestore.instance
                        .collection('tasks')
                        .doc(sub['task_id'])
                        .get(),
                    builder: (context, taskSnapshot) {
                      if (!taskSnapshot.hasData) return const SizedBox.shrink();
                      var task =
                          taskSnapshot.data!.data() as Map<String, dynamic>;
                      return _buildListContainer(
                        ListTile(
                          title: Text(
                            task['title'] ?? 'No Title',
                            style: TextStyle(
                              color: _textColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: grade != null
                                  ? Colors.green.withOpacity(0.2)
                                  : Colors.orange.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: grade != null
                                    ? Colors.green.withOpacity(0.5)
                                    : Colors.orange.withOpacity(0.5),
                              ),
                            ),
                            child: Text(
                              grade != null ? grade.toString() : 'Pending',
                              style: TextStyle(
                                color: grade != null
                                    ? Colors.greenAccent
                                    : Colors.orangeAccent,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              );
            },
          ),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            'Rate Teachers',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('users')
                .where('role', isEqualTo: 'teacher')
                .snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData)
                return Center(
                    child: CircularProgressIndicator(color: _accentColor));
              return ListView.builder(
                itemCount: snapshot.data!.docs.length,
                itemBuilder: (context, index) {
                  var teacherDoc = snapshot.data!.docs[index];
                  var teacher = teacherDoc.data() as Map<String, dynamic>;
                  return _buildListContainer(
                    ListTile(
                      leading: CircleAvatar(
                        backgroundColor: _accentColor,
                        child: Text(
                          teacher['name']?[0] ?? 'T',
                          style: const TextStyle(
                              color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                      title: Text(
                        teacher['name'] ?? 'No Name',
                        style: TextStyle(color: _textColor),
                      ),
                      trailing: const Icon(
                        Icons.star_rate_rounded,
                        color: Colors.amber,
                      ),
                      onTap: () =>
                          setState(() => _selectedTeacherId = teacherDoc.id),
                    ),
                  );
                },
              );
            },
          ),
        ),
        if (_selectedTeacherId != null)
          Container(
            color: const Color(0xFF0D1B2A), // Dark Navy Background
            padding: const EdgeInsets.all(16),
            child: RateTeacherWidget(
              teacherId: _selectedTeacherId!,
              onRated: () => setState(() => _selectedTeacherId = null),
            ),
          ),
      ],
    );
  }
}

class RateTeacherWidget extends StatefulWidget {
  final String teacherId;
  final VoidCallback onRated;
  const RateTeacherWidget({
    super.key,
    required this.teacherId,
    required this.onRated,
  });

  @override
  State<RateTeacherWidget> createState() => _RateTeacherWidgetState();
}

class _RateTeacherWidgetState extends State<RateTeacherWidget> {
  int _stars = 0;
  final _descriptionController = TextEditingController();

  // Constants
  final Color _accentColor = const Color(0xFF00B4DB);

  Future<void> _submitRating() async {
    final user = FirebaseAuth.instance.currentUser;
    await FirebaseFirestore.instance.collection('ratings').add({
      'teacher_id': widget.teacherId,
      'student_id': user?.uid,
      'stars': _stars,
      'description': _descriptionController.text,
      'rated_at': Timestamp.now(),
    });
    widget.onRated();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1B263B), // Navy Card
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _accentColor.withOpacity(0.5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 10,
          )
        ],
      ),
      child: Column(
        children: [
          const Text(
            "Rate this Teacher",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (index) {
              return IconButton(
                icon: Icon(
                  index < _stars ? Icons.star : Icons.star_border,
                  color: Colors.amber,
                  size: 30,
                ),
                onPressed: () => setState(() => _stars = index + 1),
              );
            }),
          ),
          TextField(
            controller: _descriptionController,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              labelText: 'Feedback',
              labelStyle: const TextStyle(color: Colors.grey),
              filled: true,
              fillColor: const Color(0xFF0D1B2A), // Darker input bg
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: _accentColor),
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _accentColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: _submitRating,
              child: const Text(
                'Submit Rating',
                style:
                    TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
