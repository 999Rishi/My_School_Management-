import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/student_provider.dart';
import '../providers/teacher_provider.dart';
import '../models/student.dart';
import '../models/teacher.dart';
import '../utils/class_utils.dart';

class AttendanceManagementScreen extends StatefulWidget {
  const AttendanceManagementScreen({super.key});

  @override
  State<AttendanceManagementScreen> createState() =>
      _AttendanceManagementScreenState();
}

class _AttendanceManagementScreenState extends State<AttendanceManagementScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final List<String> _tabs = ['Students', 'Teachers'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance Management'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          tabs: _tabs.map((String name) => Tab(text: name)).toList(),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [_StudentAttendanceTab(), _TeacherAttendanceTab()],
      ),
    );
  }
}

// Student Attendance Tab
class _StudentAttendanceTab extends StatefulWidget {
  const _StudentAttendanceTab();

  @override
  State<_StudentAttendanceTab> createState() => _StudentAttendanceTabState();
}

class _StudentAttendanceTabState extends State<_StudentAttendanceTab> {
  String _selectedClass = 'all';
  String _selectedSection = 'all';
  String _selectedDate = '';
  String _selectedSubject = 'Mathematics';
  List<Student> _filteredStudents = [];
  final Map<String, String> _attendanceStatus = {};
  bool _isLoading = false;
  final TextEditingController _subjectController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Set default date to today
    final now = DateTime.now();
    setState(() {
      _selectedDate = '${now.day}/${now.month}/${now.year}';
    });
    _subjectController.text = _selectedSubject;

    // Load students after the first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadStudents();
    });
  }

  @override
  void dispose() {
    _subjectController.dispose();
    super.dispose();
  }

  Future<void> _loadStudents() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final studentProvider = Provider.of<StudentProvider>(
        context,
        listen: false,
      );
      await studentProvider.loadStudents();

      _filterStudents(studentProvider.students);
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _filterStudents(List<Student> students) {
    List<Student> filtered = students;

    if (_selectedClass != 'all') {
      filtered = filtered
          .where((student) => student.className == _selectedClass)
          .toList();
    }

    if (_selectedSection != 'all') {
      filtered = filtered
          .where((student) => student.section == _selectedSection)
          .toList();
    }

    setState(() {
      _filteredStudents = filtered;

      // Initialize attendance status for new students
      for (var student in _filteredStudents) {
        if (!_attendanceStatus.containsKey(student.id)) {
          _attendanceStatus[student.id] = 'present';
        }
      }
    });
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = '${picked.day}/${picked.month}/${picked.year}';
      });
    }
  }

  void _recordAttendance() {
    if (_subjectController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a subject'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_filteredStudents.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No students to record attendance for'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Update selected subject from controller
    setState(() {
      _selectedSubject = _subjectController.text.trim();
    });

    // Record attendance for each student
    final studentProvider = Provider.of<StudentProvider>(
      context,
      listen: false,
    );

    int presentCount = 0;
    int absentCount = 0;
    int lateCount = 0;

    for (var student in _filteredStudents) {
      final status = _attendanceStatus[student.id] ?? 'present';

      // Count attendance for summary
      switch (status) {
        case 'present':
          presentCount++;
          break;
        case 'absent':
          absentCount++;
          break;
        case 'late':
          lateCount++;
          break;
      }

      // Create attendance record
      final attendanceRecord = AttendanceRecord(
        date: _selectedDate,
        subject: _selectedSubject,
        status: status,
      );

      // Add to student's records
      studentProvider.addAttendanceRecord(student.id, attendanceRecord);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Attendance recorded successfully! '
          'Present: $presentCount, Absent: $absentCount, Late: $lateCount',
        ),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.shade100),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Student Attendance',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Record attendance for students by class and section',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Attendance controls
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Attendance Session',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            decoration: InputDecoration(
                              labelText: 'Class',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              prefixIcon: const Icon(Icons.class_),
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 12,
                              ),
                            ),
                            items: [
                              const DropdownMenuItem(
                                value: 'all',
                                child: Text(
                                  'All',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              ...ClassUtils.availableClasses.map(
                                (classData) => DropdownMenuItem<String>(
                                  value: classData['name'] as String,
                                  child: Text(
                                    classData['name'] as String,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                            ],
                            onChanged: (value) {
                              setState(() {
                                _selectedClass = value ?? 'all';
                                final studentProvider =
                                    Provider.of<StudentProvider>(
                                      context,
                                      listen: false,
                                    );
                                _filterStudents(studentProvider.students);
                              });
                            },
                            initialValue: _selectedClass,
                            isExpanded: false, // This helps with overflow
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            decoration: InputDecoration(
                              labelText: 'Section',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              prefixIcon: const Icon(Icons.group),
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 12,
                              ),
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'all',
                                child: Text(
                                  'All',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              DropdownMenuItem(value: 'A', child: Text('A')),
                              DropdownMenuItem(value: 'B', child: Text('B')),
                              DropdownMenuItem(value: 'C', child: Text('C')),
                            ],
                            onChanged: (value) {
                              setState(() {
                                _selectedSection = value ?? 'all';
                                final studentProvider =
                                    Provider.of<StudentProvider>(
                                      context,
                                      listen: false,
                                    );
                                _filterStudents(studentProvider.students);
                              });
                            },
                            initialValue: _selectedSection,
                            isExpanded: false, // This helps with overflow
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: TextFormField(
                            decoration: InputDecoration(
                              labelText: 'Date',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              prefixIcon: const Icon(Icons.calendar_today),
                              suffixIcon: IconButton(
                                icon: const Icon(Icons.edit),
                                onPressed: () => _selectDate(context),
                              ),
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 16,
                              ),
                            ),
                            readOnly: true,
                            controller: TextEditingController(
                              text: _selectedDate,
                            ),
                            onTap: () => _selectDate(context),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          flex: 3,
                          child: TextFormField(
                            controller: _subjectController,
                            decoration: InputDecoration(
                              labelText: 'Subject',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              prefixIcon: const Icon(Icons.subject),
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 16,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: _recordAttendance,
                        icon: const Icon(Icons.save, size: 20),
                        label: const Text(
                          'Record Attendance',
                          style: TextStyle(fontSize: 16),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Summary cards
            if (_filteredStudents.isNotEmpty) ...[
              const Text(
                'Attendance Summary',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _buildSummaryCard(
                    'Total Students',
                    _filteredStudents.length.toString(),
                    Colors.blue,
                  ),
                  const SizedBox(width: 16),
                  _buildSummaryCard(
                    'Present',
                    _getPresentCount().toString(),
                    Colors.green,
                  ),
                  const SizedBox(width: 16),
                  _buildSummaryCard(
                    'Absent',
                    _getAbsentCount().toString(),
                    Colors.red,
                  ),
                  const SizedBox(width: 16),
                  _buildSummaryCard(
                    'Late',
                    _getLateCount().toString(),
                    Colors.orange,
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],

            // Students list header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Students',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                Text(
                  '${_filteredStudents.length} students',
                  style: const TextStyle(fontSize: 16, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Students list
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredStudents.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.people, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text(
                          'No students found',
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Try changing the class or section filters',
                          style: TextStyle(fontSize: 14, color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _filteredStudents.length,
                    itemBuilder: (context, index) {
                      final student = _filteredStudents[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 16),
                        elevation: 3,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 25,
                                backgroundColor: Colors.blue.shade100,
                                child: Text(
                                  student.name.substring(0, 1),
                                  style: const TextStyle(
                                    color: Colors.blue,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      student.name,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    // Simplified student info display
                                    Text(
                                      '${student.className} - ${student.section}',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // Attendance status selector
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: _getStatusColor(
                                    _attendanceStatus[student.id] ?? 'present',
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: DropdownButton<String>(
                                  value:
                                      _attendanceStatus[student.id] ??
                                      'present',
                                  items: const [
                                    DropdownMenuItem(
                                      value: 'present',
                                      child: Text(
                                        'Present',
                                        style: TextStyle(color: Colors.white),
                                      ),
                                    ),
                                    DropdownMenuItem(
                                      value: 'absent',
                                      child: Text(
                                        'Absent',
                                        style: TextStyle(color: Colors.white),
                                      ),
                                    ),
                                    DropdownMenuItem(
                                      value: 'late',
                                      child: Text(
                                        'Late',
                                        style: TextStyle(color: Colors.white),
                                      ),
                                    ),
                                  ],
                                  onChanged: (value) {
                                    setState(() {
                                      _attendanceStatus[student.id] = value!;
                                    });
                                  },
                                  underline: Container(),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(String title, String value, Color color) {
    return Expanded(
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 4),
              Text(title, style: TextStyle(fontSize: 14, color: color)),
            ],
          ),
        ),
      ),
    );
  }

  int _getPresentCount() {
    return _filteredStudents
        .where((student) => _attendanceStatus[student.id] == 'present')
        .length;
  }

  int _getAbsentCount() {
    return _filteredStudents
        .where((student) => _attendanceStatus[student.id] == 'absent')
        .length;
  }

  int _getLateCount() {
    return _filteredStudents
        .where((student) => _attendanceStatus[student.id] == 'late')
        .length;
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'present':
        return Colors.green;
      case 'absent':
        return Colors.red;
      case 'late':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }
}

// Teacher Attendance Tab
class _TeacherAttendanceTab extends StatefulWidget {
  const _TeacherAttendanceTab();

  @override
  State<_TeacherAttendanceTab> createState() => _TeacherAttendanceTabState();
}

class _TeacherAttendanceTabState extends State<_TeacherAttendanceTab> {
  List<Teacher> _teachers = [];
  bool _isLoading = false;
  String _selectedDate = '';
  final Map<String, String> _attendanceStatus = {};
  final TextEditingController _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Set default date to today
    final now = DateTime.now();
    _selectedDate = '${now.day}/${now.month}/${now.year}';

    // Load teachers after the first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadTeachers();
    });
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadTeachers() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final teacherProvider = Provider.of<TeacherProvider>(
        context,
        listen: false,
      );

      // Load teachers
      await teacherProvider.loadTeachers();

      // Give a small delay to ensure data is loaded
      await Future.delayed(const Duration(milliseconds: 100));

      if (!mounted) return;

      setState(() {
        _teachers = teacherProvider.teachers;
        _isLoading = false;

        // Initialize attendance status for teachers
        for (var teacher in _teachers) {
          _attendanceStatus[teacher.id] = 'present';
        }
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading teachers: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedDate = '${picked.day}/${picked.month}/${picked.year}';
      });
    }
  }

  void _recordAttendance() {
    if (_teachers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No teachers to record attendance for'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // In a real implementation, you would save this data to a database
    // For now, we'll just show a success message with the details

    int presentCount = 0;
    int absentCount = 0;
    int lateCount = 0;

    for (var teacher in _teachers) {
      final status = _attendanceStatus[teacher.id] ?? 'present';

      // Count attendance for summary
      switch (status) {
        case 'present':
          presentCount++;
          break;
        case 'absent':
          absentCount++;
          break;
        case 'late':
          lateCount++;
          break;
      }
    }

    // Show success message with details
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Teacher attendance recorded successfully! '
          'Present: $presentCount, Absent: $absentCount, Late: $lateCount\n'
          'Date: $_selectedDate',
          maxLines: 3,
        ),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 5),
      ),
    );

    // In a real app, you would save this data to a database here
    // For example:
    // await _saveTeacherAttendanceToDatabase();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.shade100),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Teacher Attendance',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Record attendance for all teachers',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Attendance controls
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Teacher Attendance Session',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      decoration: InputDecoration(
                        labelText: 'Date',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        prefixIcon: const Icon(Icons.calendar_today),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () => _selectDate(context),
                        ),
                      ),
                      readOnly: true,
                      controller: TextEditingController(text: _selectedDate),
                      onTap: () => _selectDate(context),
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _notesController,
                      decoration: InputDecoration(
                        labelText: 'Notes (Optional)',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        prefixIcon: const Icon(Icons.note),
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: _recordAttendance,
                        icon: const Icon(Icons.save, size: 20),
                        label: const Text(
                          'Record Attendance',
                          style: TextStyle(fontSize: 16),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Summary cards
            if (_teachers.isNotEmpty) ...[
              const Text(
                'Attendance Summary',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _buildSummaryCard(
                    'Total Teachers',
                    _teachers.length.toString(),
                    Colors.blue,
                  ),
                  const SizedBox(width: 16),
                  _buildSummaryCard(
                    'Present',
                    _getPresentCount().toString(),
                    Colors.green,
                  ),
                  const SizedBox(width: 16),
                  _buildSummaryCard(
                    'Absent',
                    _getAbsentCount().toString(),
                    Colors.red,
                  ),
                  const SizedBox(width: 16),
                  _buildSummaryCard(
                    'Late',
                    _getLateCount().toString(),
                    Colors.orange,
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],

            // Teachers list header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Teachers',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                Text(
                  '${_teachers.length} teachers',
                  style: const TextStyle(fontSize: 16, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Teachers list
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _teachers.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.school, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text(
                          'No teachers found',
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Try refreshing the page',
                          style: TextStyle(fontSize: 14, color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _teachers.length,
                    itemBuilder: (context, index) {
                      final teacher = _teachers[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 16),
                        elevation: 3,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 25,
                                backgroundColor: Colors.green.shade100,
                                child: Text(
                                  teacher.name.substring(0, 1),
                                  style: const TextStyle(
                                    color: Colors.green,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      teacher.name,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    // Simplified teacher info display
                                    Text(
                                      teacher.department,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // Attendance status selector
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: _getStatusColor(
                                    _attendanceStatus[teacher.id] ?? 'present',
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: DropdownButton<String>(
                                  value:
                                      _attendanceStatus[teacher.id] ??
                                      'present',
                                  items: const [
                                    DropdownMenuItem(
                                      value: 'present',
                                      child: Text(
                                        'Present',
                                        style: TextStyle(color: Colors.white),
                                      ),
                                    ),
                                    DropdownMenuItem(
                                      value: 'absent',
                                      child: Text(
                                        'Absent',
                                        style: TextStyle(color: Colors.white),
                                      ),
                                    ),
                                    DropdownMenuItem(
                                      value: 'late',
                                      child: Text(
                                        'Late',
                                        style: TextStyle(color: Colors.white),
                                      ),
                                    ),
                                  ],
                                  onChanged: (value) {
                                    if (mounted && value != null) {
                                      setState(() {
                                        _attendanceStatus[teacher.id] = value;
                                      });
                                    }
                                  },
                                  underline: Container(),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
            const SizedBox(height: 24),

            // Add refresh button when no teachers are found
            if (_teachers.isEmpty && !_isLoading) ...[
              Center(
                child: ElevatedButton.icon(
                  onPressed: _loadTeachers,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Refresh Teachers'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(String title, String value, Color color) {
    return Expanded(
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 4),
              Text(title, style: TextStyle(fontSize: 14, color: color)),
            ],
          ),
        ),
      ),
    );
  }

  int _getPresentCount() {
    return _teachers
        .where((teacher) => _attendanceStatus[teacher.id] == 'present')
        .length;
  }

  int _getAbsentCount() {
    return _teachers
        .where((teacher) => _attendanceStatus[teacher.id] == 'absent')
        .length;
  }

  int _getLateCount() {
    return _teachers
        .where((teacher) => _attendanceStatus[teacher.id] == 'late')
        .length;
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'present':
        return Colors.green;
      case 'absent':
        return Colors.red;
      case 'late':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }
}
