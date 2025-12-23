// lib/screens/submit_answer_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class SubmitAnswerScreen extends StatefulWidget {
  final String taskId;
  final String? submissionId;
  const SubmitAnswerScreen({
    super.key,
    required this.taskId,
    this.submissionId,
  });

  @override
  State<SubmitAnswerScreen> createState() => _SubmitAnswerScreenState();
}

class _SubmitAnswerScreenState extends State<SubmitAnswerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _answerController = TextEditingController();
  final _descriptionController = TextEditingController();
  bool _isEdit = false;

  // Theme Constants (Updated)
  final Color _bgColor = const Color(0xFF1F1D2B);
  final Color _cardColor = const Color(0xFF252836);
  final Color _accentColor = const Color(0xFF00B4DB); // Blue Cyan
  final Color _textColor = const Color(0xFFFFFFFF);
  final Color _subTextColor = const Color(0xFF9CA3AF);

  // Gradient
  final Gradient _buttonGradient = const LinearGradient(
    colors: [Color(0xFF0083B0), Color(0xFF00B4DB)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  @override
  void initState() {
    super.initState();
    if (widget.submissionId != null) {
      _loadSubmission();
      _isEdit = true;
    }
  }

  Future<void> _loadSubmission() async {
    final doc = await FirebaseFirestore.instance
        .collection('submissions')
        .doc(widget.submissionId)
        .get();
    if (mounted) {
      setState(() {
        _answerController.text = doc.data()?['answer'] ?? '';
        _descriptionController.text = doc.data()?['description'] ?? '';
      });
    }
  }

  Future<void> _submitOrUpdate() async {
    if (_formKey.currentState!.validate()) {
      final user = FirebaseAuth.instance.currentUser;
      final data = {
        'task_id': widget.taskId,
        'user_id': user?.uid,
        'answer': _answerController.text,
        'description': _descriptionController.text,
        'submitted_at': Timestamp.now(),
      };
      if (_isEdit) {
        data['grade'] = null; // Reset grade on edit
        await FirebaseFirestore.instance
            .collection('submissions')
            .doc(widget.submissionId)
            .update(data);
      } else {
        await FirebaseFirestore.instance.collection('submissions').add(data);
      }
      if (mounted) {
        Navigator.pop(context);
      }
    }
  }

  InputDecoration _buildInputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: _subTextColor),
      filled: true,
      fillColor: _cardColor,
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.transparent),
        borderRadius: BorderRadius.circular(16),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: _accentColor, width: 2),
        borderRadius: BorderRadius.circular(16),
      ),
      errorBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.redAccent),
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
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _isEdit ? 'Edit Answer' : 'Submit Answer',
          style:
              const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [_bgColor, _bgColor],
            ),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                "Your Answer",
                style: TextStyle(
                  color: _textColor,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Please provide detailed answer regarding the task.",
                style: TextStyle(
                  color: _subTextColor,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _answerController,
                style: TextStyle(color: _textColor),
                decoration: _buildInputDecoration('Enter your answer'),
                maxLines: 2,
                validator: (value) => value!.isEmpty ? 'Enter answer' : null,
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _descriptionController,
                style: TextStyle(color: _textColor),
                decoration: _buildInputDecoration('Additional Description'),
                maxLines: 5,
                validator: (value) =>
                    value!.isEmpty ? 'Enter description' : null,
              ),
              const Spacer(),

              // Gradient Button
              Container(
                width: double.infinity,
                height: 55,
                decoration: BoxDecoration(
                  gradient: _buttonGradient,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: _accentColor.withOpacity(0.4),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: _submitOrUpdate,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    _isEdit ? 'Update Answer' : 'Submit Answer',
                    style: const TextStyle(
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
