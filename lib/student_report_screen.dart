import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class StudentReportScreen extends StatefulWidget {
  final String studentId;
  final String testId;

  const StudentReportScreen({
    super.key,
    required this.studentId,
    required this.testId,
  });

  @override
  State<StudentReportScreen> createState() => _StudentReportScreenState();
}

class _StudentReportScreenState extends State<StudentReportScreen> {
  final subjects = ['chemistry', 'mat', 'mathematics', 'physics'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Student Report")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ------------------ STUDENT REPORT ------------------
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('studentReports')
                  .where('studentId', isEqualTo: widget.studentId)
                  .where('testId', isEqualTo: widget.testId)
                  .snapshots(),
              builder: (context, reportSnapshot) {
                if (reportSnapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!reportSnapshot.hasData || reportSnapshot.data!.docs.isEmpty) {
                  return const Text("No report found.");
                }

                final reportDoc = reportSnapshot.data!.docs.first;
                final data = reportDoc.data() as Map<String, dynamic>;

                List<Widget> subjectWidgets = [];

                for (var subject in subjects) {
                  subjectWidgets.add(Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        subject[0].toUpperCase() + subject.substring(1),
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Expanded(
                              child: Text(
                                  "Marks: ${data[subject]?.toString() ?? ''}")),
                          Expanded(
                              child: Text(
                                  "Rank: ${data['${subject}Rank']?.toString() ?? ''}")),
                          Expanded(
                              child: Text(
                                  "Percentile: ${data['${subject}Percentile']?.toString() ?? ''}")),
                          Expanded(
                              child: Text(
                                  "Grade: ${data['${subject}Grade']?.toString() ?? ''}")),
                          Expanded(
                              child: Text(
                                  "GPA: ${data['${subject}GPA']?.toString() ?? ''}")),
                        ],
                      ),
                      const Divider(thickness: 1),
                    ],
                  ));
                }

                // Overall summary
                subjectWidgets.add(Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Overall Summary",
                      style:
                      TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Expanded(
                            child: Text(
                                "Total Marks: ${data['totalMarks']?.toString() ?? ''}")),
                        Expanded(
                            child: Text(
                                "Rank: ${data['overallRank']?.toString() ?? ''}")),
                        Expanded(
                            child: Text(
                                "Percentile: ${data['overallPercentile']?.toString() ?? ''}")),
                        Expanded(
                            child: Text(
                                "Grade: ${data['overallGrade']?.toString() ?? ''}")),
                        Expanded(
                            child: Text(
                                "GPA: ${data['overallGPA']?.toString() ?? ''}")),
                      ],
                    ),
                    const Divider(thickness: 2),
                  ],
                ));

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Student Report",
                      style:
                      TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                    const SizedBox(height: 8),
                    ...subjectWidgets,
                    const SizedBox(height: 16),
                  ],
                );
              },
            ),

            // ------------------ AGGREGATES ------------------
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('aggregates')
                  .where('testId', isEqualTo: widget.testId)
                  .snapshots(),
              builder: (context, aggSnapshot) {
                if (aggSnapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!aggSnapshot.hasData || aggSnapshot.data!.docs.isEmpty) {
                  return const Text("No aggregates available.");
                }

                List<DataRow> aggRows = [];
                for (var aggDoc in aggSnapshot.data!.docs) {
                  final aggData = aggDoc.data() as Map<String, dynamic>;
                  aggRows.add(DataRow(cells: [
                    DataCell(Text(aggData['subjectName']?.toString() ?? '')),
                    DataCell(Text("${aggData['lowestMark'] ?? ''}")),
                    DataCell(Text("${aggData['highestMark'] ?? ''}")),
                    DataCell(Text("${aggData['averageMark'] ?? ''}")),
                  ]));
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Aggregates",
                      style:
                      TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        columns: const [
                          DataColumn(label: Text("Subject")),
                          DataColumn(label: Text("Lowest")),
                          DataColumn(label: Text("Highest")),
                          DataColumn(label: Text("Average")),
                        ],
                        rows: aggRows,
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
