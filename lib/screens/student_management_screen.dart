import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/student.dart';
import '../providers/student_provider.dart';
import '../utils/class_utils.dart';
import 'add_edit_student_screen.dart';
import 'student_attendance_screen.dart';

class StudentManagementScreen extends StatefulWidget {
  const StudentManagementScreen({super.key});

  @override
  State<StudentManagementScreen> createState() =>
      _StudentManagementScreenState();
}

class _StudentManagementScreenState extends State<StudentManagementScreen> {
  String _selectedClass = 'all';
  String _selectedSection = 'all';

  @override
  void initState() {
    super.initState();
    // Load students when screen is opened
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final studentProvider = Provider.of<StudentProvider>(
        context,
        listen: false,
      );
      studentProvider.loadStudents();
    });
  }

  void _addStudent() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddEditStudentScreen()),
    ).then((_) => _refreshStudents());
  }

  void _editStudent(Student student) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditStudentScreen(student: student),
      ),
    ).then((_) => _refreshStudents());
  }

  void _viewStudentAttendance(Student student) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => StudentAttendanceScreen(studentId: student.id),
      ),
    );
  }

  void _deleteStudent(Student student) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Student'),
          content: Text('Are you sure you want to delete ${student.name}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                final studentProvider = Provider.of<StudentProvider>(
                  context,
                  listen: false,
                );
                bool success = await studentProvider.deleteStudent(student.id);
                if (success) {
                  if (mounted) {
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Student deleted successfully'),
                      ),
                    );
                  }
                } else {
                  if (mounted) {
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Failed to delete student')),
                    );
                  }
                }
              },
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  void _refreshStudents() {
    final studentProvider = Provider.of<StudentProvider>(
      context,
      listen: false,
    );
    studentProvider.loadStudents();
  }

  List<Student> _filterStudents(List<Student> students) {
    List<Student> filtered = List.from(
      students,
    ); // Create a copy to avoid modifying original list

    print('Filtering students. Total students: ${students.length}');
    print(
      'Selected class: $_selectedClass, Selected section: $_selectedSection',
    );

    if (_selectedClass != 'all') {
      filtered = filtered
          .where((student) => student.className == _selectedClass)
          .toList();
      print('After class filter: ${filtered.length} students');
    }

    if (_selectedSection != 'all') {
      filtered = filtered
          .where((student) => student.section == _selectedSection)
          .toList();
      print('After section filter: ${filtered.length} students');
    }

    print('Final filtered count: ${filtered.length}');
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              // TODO: Implement search functionality
            },
          ),
        ],
      ),
      body: Consumer<StudentProvider>(
        builder: (context, studentProvider, child) {
          List<Student> filteredStudents = _filterStudents(
            studentProvider.students,
          );

          return Column(
            children: [
              // Show error message if there is one
              if (studentProvider.errorMessage != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16.0),
                  color: Colors.red.shade100,
                  child: Text(
                    studentProvider.errorMessage!,
                    style: const TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              // Filters
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        decoration: const InputDecoration(
                          labelText: 'Class',
                          border: OutlineInputBorder(),
                        ),
                        items: [
                          const DropdownMenuItem(
                            value: 'all',
                            child: Text('All Classes'),
                          ),
                          ...ClassUtils.availableClasses.map(
                            (classData) => DropdownMenuItem<String>(
                              value: classData['name'] as String,
                              child: Text(classData['name'] as String),
                            ),
                          ),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedClass = value ?? 'all';
                          });
                        },
                        initialValue: _selectedClass,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        decoration: const InputDecoration(
                          labelText: 'Section',
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'all',
                            child: Text('All Sections'),
                          ),
                          DropdownMenuItem(value: 'A', child: Text('A')),
                          DropdownMenuItem(value: 'B', child: Text('B')),
                          DropdownMenuItem(value: 'C', child: Text('C')),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedSection = value ?? 'all';
                          });
                        },
                        initialValue: _selectedSection,
                      ),
                    ),
                  ],
                ),
              ),
              // Student list
              if (studentProvider.isLoading)
                const Expanded(
                  child: Center(child: CircularProgressIndicator()),
                )
              else
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      _refreshStudents();
                    },
                    child: ListView.builder(
                      itemCount: filteredStudents.length,
                      itemBuilder: (context, index) {
                        final student = filteredStudents[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 16.0,
                            vertical: 8.0,
                          ),
                          child: ListTile(
                            leading: CircleAvatar(child: Text(student.name[0])),
                            title: Text(student.name),
                            subtitle: Text(
                              '${student.className} - ${student.section} (Roll: ${student.rollNumber})',
                            ),
                            onTap: () => _viewStudentAttendance(student),
                            trailing: PopupMenuButton<String>(
                              onSelected: (String result) {
                                if (result == 'attendance') {
                                  _viewStudentAttendance(student);
                                } else if (result == 'edit') {
                                  _editStudent(student);
                                } else if (result == 'delete') {
                                  _deleteStudent(student);
                                }
                              },
                              itemBuilder: (BuildContext context) =>
                                  <PopupMenuEntry<String>>[
                                    const PopupMenuItem<String>(
                                      value: 'attendance',
                                      child: ListTile(
                                        leading: Icon(Icons.check_circle),
                                        title: Text('View Attendance'),
                                      ),
                                    ),
                                    const PopupMenuItem<String>(
                                      value: 'edit',
                                      child: ListTile(
                                        leading: Icon(Icons.edit),
                                        title: Text('Edit'),
                                      ),
                                    ),
                                    const PopupMenuItem<String>(
                                      value: 'delete',
                                      child: ListTile(
                                        leading: Icon(Icons.delete),
                                        title: Text('Delete'),
                                      ),
                                    ),
                                  ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addStudent,
        child: const Icon(Icons.add),
      ),
    );
  }
}
