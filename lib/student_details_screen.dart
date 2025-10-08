import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'student_report_screen.dart';

class StudentDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> student;
  const StudentDetailsScreen({super.key, required this.student});

  @override
  State<StudentDetailsScreen> createState() => _StudentDetailsScreenState();
}

class _StudentDetailsScreenState extends State<StudentDetailsScreen> {
  String? selectedTestId;

  @override
  Widget build(BuildContext context) {
    print('📘 [DEBUG] Student data received: ${widget.student}');

    return Scaffold(
      appBar: AppBar(title: const Text('Student Details')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Admission No: ${widget.student['admissionNo'] ?? 'N/A'}'),
            Text('Roll No: ${widget.student['rollNo'] ?? 'N/A'}'),
            Text('Name: ${widget.student['name'] ?? 'N/A'}'),
            Text('Student ID: ${widget.student['studentId'] ?? 'N/A'}'),
            const SizedBox(height: 20),

            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('tests').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  print('❌ [DEBUG] Error loading tests: ${snapshot.error}');
                  return const Text('Error loading tests');
                }

                final tests = snapshot.data?.docs ?? [];
                print('✅ [DEBUG] Loaded ${tests.length} tests');

                if (tests.isEmpty) {
                  return const Text('No tests available');
                }

                return DropdownButton<String>(
                  hint: const Text('Select Test'),
                  value: selectedTestId,
                  items: tests.map((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    return DropdownMenuItem(
                      value: doc.id,
                      child: Text(data['testName'] ?? 'Unnamed Test'),
                    );
                  }).toList(),
                  onChanged: (val) {
                    setState(() => selectedTestId = val);
                    if (val != null) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => StudentReportScreen(
                            studentId: widget.student['studentId'],
                            testId: val,
                          ),
                        ),
                      );
                    }
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
