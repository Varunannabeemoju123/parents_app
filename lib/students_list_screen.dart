import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'student_details_screen.dart';

class StudentsListScreen extends StatelessWidget {
  const StudentsListScreen({super.key});

  void _showRollNoDialog(BuildContext context, Map<String, dynamic> student) {
    final TextEditingController controller = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Enter Roll No'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.text,
          decoration: const InputDecoration(
            hintText: 'Enter Roll No',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              // Convert both to string and trim spaces for comparison
              if (controller.text.trim() == student['rollNo'].toString().trim()) {
                Navigator.pop(context); // close dialog
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => StudentDetailsScreen(student: student),
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Incorrect Roll No')),
                );
              }
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Students List')),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('students').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          final students = snapshot.data!.docs;
          return ListView.builder(
            itemCount: students.length,
            itemBuilder: (context, index) {
              final student = students[index].data() as Map<String, dynamic>;
              return Card(
                child: ListTile(
                  title: Text(student['name'] ?? ''),
                  // Removed roll number display
                  trailing: ElevatedButton(
                    child: const Text('Add'),
                    onPressed: () => _showRollNoDialog(context, student),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
