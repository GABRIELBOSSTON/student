// lib/screens/teacher_submissions_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class TeacherSubmissionsScreen extends StatelessWidget {
  const TeacherSubmissionsScreen({super.key});

  // Theme Constants (Updated Design)
  final Color _bgColor = const Color(0xFF1F1D2B);
  final Color _cardColor = const Color(0xFF252836);
  // Mengganti ungu dengan Cyan/Blue
  final Color _accentColor = const Color(0xFF00B4DB);
  final Color _textColor = const Color(0xFFFFFFFF);
  final Color _subTextColor = const Color(0xFF9CA3AF);

  // Gradient untuk elemen UI
  final Gradient _mainGradient = const LinearGradient(
    colors: [Color(0xFF0083B0), Color(0xFF00B4DB)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  Future<void> _gradeSubmission(String subId, double grade) async {
    await FirebaseFirestore.instance
        .collection('submissions')
        .doc(subId)
        .update({'grade': grade});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: BoxDecoration(gradient: _mainGradient),
        ),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Student Submissions',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('tasks').snapshots(),
        builder: (context, taskSnapshot) {
          if (!taskSnapshot.hasData) {
            return Center(
              child: CircularProgressIndicator(color: _accentColor),
            );
          } else {
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: taskSnapshot.data!.docs.length,
              itemBuilder: (context, index) {
                var taskDoc = taskSnapshot.data!.docs[index];

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: _cardColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _accentColor.withOpacity(0.1), // Efek border tipis
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Theme(
                    data: Theme.of(
                      context,
                    ).copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      iconColor: _accentColor,
                      collapsedIconColor: _subTextColor,
                      title: Text(
                        taskDoc['title'] ?? 'No Title',
                        style: TextStyle(
                          color: _textColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      children: [
                        Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: _bgColor.withOpacity(0.5),
                            borderRadius: const BorderRadius.only(
                                bottomLeft: Radius.circular(16),
                                bottomRight: Radius.circular(16)),
                          ),
                          child: StreamBuilder<QuerySnapshot>(
                            stream: FirebaseFirestore.instance
                                .collection('submissions')
                                .where('task_id', isEqualTo: taskDoc.id)
                                .snapshots(),
                            builder: (context, subSnapshot) {
                              if (!subSnapshot.hasData) {
                                return const Center(
                                  child: Padding(
                                    padding: EdgeInsets.all(8.0),
                                    child: CircularProgressIndicator(),
                                  ),
                                );
                              }
                              if (subSnapshot.data!.docs.isEmpty) {
                                return Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Text(
                                    "No submissions yet.",
                                    style: TextStyle(color: _subTextColor),
                                  ),
                                );
                              }
                              return ListView.separated(
                                separatorBuilder: (ctx, i) => Divider(
                                  color: _subTextColor.withOpacity(0.1),
                                ),
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: subSnapshot.data!.docs.length,
                                itemBuilder: (context, subIndex) {
                                  var subDoc = subSnapshot.data!.docs[subIndex];
                                  var sub =
                                      subDoc.data() as Map<String, dynamic>;
                                  double? grade = sub['grade'];

                                  return ListTile(
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 8,
                                    ),
                                    title: Text(
                                      'Student ID: ${sub['user_id']}',
                                      style: TextStyle(
                                        color: _accentColor,
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    subtitle: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const SizedBox(height: 4),
                                        Text(
                                          'Ans: ${sub['answer']}',
                                          style: TextStyle(color: _textColor),
                                        ),
                                        Text(
                                          'Desc: ${sub['description']}',
                                          style: TextStyle(
                                            color: _subTextColor,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                    trailing: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        // Gradasi untuk nilai
                                        gradient: grade != null
                                            ? const LinearGradient(colors: [
                                                Colors.green,
                                                Colors.lightGreenAccent
                                              ])
                                            : const LinearGradient(colors: [
                                                Colors.orange,
                                                Colors.deepOrangeAccent
                                              ]),
                                        borderRadius: BorderRadius.circular(8),
                                        boxShadow: [
                                          BoxShadow(
                                            color: (grade != null
                                                    ? Colors.green
                                                    : Colors.orange)
                                                .withOpacity(0.4),
                                            blurRadius: 6,
                                            offset: const Offset(0, 2),
                                          )
                                        ],
                                      ),
                                      child: InkWell(
                                        onTap: () async {
                                          final controller =
                                              TextEditingController();
                                          final newGrade =
                                              await showDialog<double>(
                                            context: context,
                                            builder: (ctx) => AlertDialog(
                                              backgroundColor: _cardColor,
                                              title: const Text(
                                                'Enter Grade',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                ),
                                              ),
                                              content: TextField(
                                                controller: controller,
                                                keyboardType:
                                                    TextInputType.number,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                ),
                                                decoration: InputDecoration(
                                                  labelText: 'Grade (0-100)',
                                                  labelStyle: TextStyle(
                                                    color: _subTextColor,
                                                  ),
                                                  enabledBorder:
                                                      UnderlineInputBorder(
                                                    borderSide: BorderSide(
                                                      color: _subTextColor,
                                                    ),
                                                  ),
                                                  focusedBorder:
                                                      UnderlineInputBorder(
                                                    borderSide: BorderSide(
                                                      color: _accentColor,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              actions: [
                                                TextButton(
                                                  onPressed: () =>
                                                      Navigator.pop(
                                                    ctx,
                                                    double.tryParse(
                                                      controller.text,
                                                    ),
                                                  ),
                                                  child: Text(
                                                    'Save',
                                                    style: TextStyle(
                                                        color: _accentColor),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                          if (newGrade != null) {
                                            await _gradeSubmission(
                                              subDoc.id,
                                              newGrade,
                                            );
                                          }
                                        },
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              grade != null
                                                  ? '$grade'
                                                  : 'Grade',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            const SizedBox(width: 4),
                                            const Icon(
                                              Icons.edit,
                                              size: 14,
                                              color: Colors.white,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          }
        },
      ),
    );
  }
}
