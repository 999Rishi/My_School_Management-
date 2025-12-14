import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/teacher.dart';
import '../models/student.dart';
import '../providers/teacher_provider.dart';
import '../providers/student_provider.dart';

class TeacherAttendanceScreen extends StatefulWidget {
  final String teacherId;

  const TeacherAttendanceScreen({super.key, required this.teacherId});

  @override
  State<TeacherAttendanceScreen> createState() =>
      _TeacherAttendanceScreenState();
}

class _TeacherAttendanceScreenState extends State<TeacherAttendanceScreen> {
  Teacher? _teacher;
  List<Student> _students = [];
  bool _isLoading = true;
  String _selectedClass = 'all';
  String _selectedSection = 'all';
  DateTime _selectedDate = DateTime.now();
  String _selectedSubject = '';
  bool _isRecording = false;

  // Track attendance status for each student
  final Map<String, String> _attendanceStatus = {};

  @override
  void initState() {
    super.initState();
    _loadTeacherAndStudents();
  }

  Future<void> _loadTeacherAndStudents() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Load teacher details
      final teacherProvider = Provider.of<TeacherProvider>(
        context,
        listen: false,
      );
      final teacher = await teacherProvider.getTeacherById(widget.teacherId);

      // Load students
      final studentProvider = Provider.of<StudentProvider>(
        context,
        listen: false,
      );
      await studentProvider.loadStudents();
      final students = studentProvider.students;

      setState(() {
        _teacher = teacher;
        _students = students;
        // Set default subject to the first subject if available
        if (teacher != null && teacher.subjects.isNotEmpty) {
          _selectedSubject = teacher.subjects.first;
        }
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading data: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  List<Student> _filterStudents() {
    List<Student> filtered = _students;

    if (_selectedClass != 'all' && _selectedClass.isNotEmpty) {
      filtered = filtered
          .where((student) => student.className == _selectedClass)
          .toList();
    }

    if (_selectedSection != 'all' && _selectedSection.isNotEmpty) {
      filtered = filtered
          .where((student) => student.section == _selectedSection)
          .toList();
    }

    return filtered;
  }

  List<String> _getAllAvailableClasses() {
    // Get unique class names from students
    final classNames = <String>{};
    for (var student in _students) {
      classNames.add(student.className);
    }
    final sortedClasses = classNames.toList()..sort();
    // Add 'all' option at the beginning
    return ['all', ...sortedClasses];
  }

  List<String> _getAvailableSectionsForClass(String className) {
    // If 'all' is selected, return all possible sections
    if (className == 'all' || className.isEmpty) {
      return ['all', 'A', 'B', 'C'];
    }

    // Get unique sections for the selected class
    final sections = <String>{};
    for (var student in _students) {
      if (student.className == className) {
        sections.add(student.section);
      }
    }

    final sortedSections = sections.toList()..sort();
    // Add 'all' option at the beginning
    return ['all', ...sortedSections];
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _recordAttendance() async {
    if (_selectedSubject.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a subject'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final filteredStudents = _filterStudents();

    if (filteredStudents.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No students to record attendance for'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isRecording = true;
    });

    try {
      // Record attendance for each student
      final studentProvider = Provider.of<StudentProvider>(
        context,
        listen: false,
      );

      for (var student in filteredStudents) {
        final status = _attendanceStatus[student.id] ?? 'present';

        // Create attendance record
        final attendanceRecord = AttendanceRecord(
          date: DateFormat('dd/MM/yyyy').format(_selectedDate),
          subject: _selectedSubject,
          status: status,
        );

        // Add to student's records
        await studentProvider.addAttendanceRecord(student.id, attendanceRecord);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Attendance recorded successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error recording attendance: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() {
        _isRecording = false;
      });
    }
  }

  void _markAllPresent() {
    final filteredStudents = _filterStudents();
    for (var student in filteredStudents) {
      setState(() {
        _attendanceStatus[student.id] = 'present';
      });
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('All students marked as present'),
          backgroundColor: Colors.blue,
        ),
      );
    }
  }

  void _markAllAbsent() {
    final filteredStudents = _filterStudents();
    for (var student in filteredStudents) {
      setState(() {
        _attendanceStatus[student.id] = 'absent';
      });
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('All students marked as absent'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  Widget _buildTeacherInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.white70),
        const SizedBox(width: 8),
        Text(text, style: const TextStyle(fontSize: 16, color: Colors.white70)),
      ],
    );
  }

  Widget _buildDropdownField<T>(
    String labelText,
    IconData prefixIcon,
    List<T> items,
    T value,
    Function(T?) onChanged,
    String Function(T) itemLabel,
  ) {
    return DropdownButtonFormField<T>(
      decoration: InputDecoration(
        labelText: labelText,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        prefixIcon: Icon(prefixIcon),
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
      items: items.map((item) {
        return DropdownMenuItem<T>(value: item, child: Text(itemLabel(item)));
      }).toList(),
      onChanged: onChanged,
      initialValue: value,
    );
  }

  Widget _buildSectionDropdown() {
    final availableSections = _getAvailableSectionsForClass(_selectedClass);

    return DropdownButtonFormField<String>(
      decoration: InputDecoration(
        labelText: 'Section',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        prefixIcon: const Icon(Icons.group),
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
      items: availableSections.map((section) {
        return DropdownMenuItem(
          value: section,
          child: Text(section == 'all' ? 'All Sections' : section),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          _selectedSection = value ?? 'all';
        });
      },
      initialValue: _selectedSection,
    );
  }

  Widget _buildDateField() {
    return GestureDetector(
      onTap: () => _selectDate(context),
      child: AbsorbPointer(
        child: TextFormField(
          decoration: InputDecoration(
            labelText: 'Date',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            prefixIcon: const Icon(Icons.calendar_today),
            filled: true,
            fillColor: Colors.grey.shade50,
          ),
          readOnly: true,
          controller: TextEditingController(
            text: DateFormat('dd/MM/yyyy').format(_selectedDate),
          ),
        ),
      ),
    );
  }

  Widget _buildSubjectDropdown() {
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(
        labelText: 'Subject',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        prefixIcon: const Icon(Icons.subject),
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
      items: _teacher!.subjects.map((subject) {
        return DropdownMenuItem(value: subject, child: Text(subject));
      }).toList(),
      onChanged: (value) {
        setState(() {
          _selectedSubject = value ?? '';
        });
      },
      initialValue: _selectedSubject.isEmpty ? null : _selectedSubject,
    );
  }

  Widget _buildStudentAvatar(String name, String status) {
    Color avatarColor;
    IconData statusIcon;
    Color iconColor;

    switch (status) {
      case 'present':
        avatarColor = Colors.green.shade100;
        statusIcon = Icons.check_circle;
        iconColor = Colors.green;
        break;
      case 'absent':
        avatarColor = Colors.red.shade100;
        statusIcon = Icons.cancel;
        iconColor = Colors.red;
        break;
      case 'late':
        avatarColor = Colors.orange.shade100;
        statusIcon = Icons.access_time;
        iconColor = Colors.orange;
        break;
      default:
        avatarColor = Colors.blue.shade100;
        statusIcon = Icons.help;
        iconColor = Colors.blue;
    }

    return Stack(
      children: [
        CircleAvatar(
          radius: 25,
          backgroundColor: avatarColor,
          child: Text(
            name.substring(0, 1),
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: iconColor,
            ),
          ),
        ),
        Positioned(
          bottom: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: Icon(statusIcon, size: 16, color: iconColor),
          ),
        ),
      ],
    );
  }

  Widget _buildAttendanceStatusSelector(Student student) {
    final status = _attendanceStatus[student.id] ?? 'present';
    Color borderColor;
    Color textColor;
    String statusText;

    switch (status) {
      case 'present':
        borderColor = Colors.green;
        textColor = Colors.green;
        statusText = 'Present';
        break;
      case 'absent':
        borderColor = Colors.red;
        textColor = Colors.red;
        statusText = 'Absent';
        break;
      case 'late':
        borderColor = Colors.orange;
        textColor = Colors.orange;
        statusText = 'Late';
        break;
      default:
        borderColor = Colors.grey;
        textColor = Colors.grey;
        statusText = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor, width: 2),
        color: status == 'present' ? borderColor.withOpacity(0.1) : null,
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: status,
          items: const [
            DropdownMenuItem(
              value: 'present',
              child: Text('Present', style: TextStyle(color: Colors.green)),
            ),
            DropdownMenuItem(
              value: 'absent',
              child: Text('Absent', style: TextStyle(color: Colors.red)),
            ),
            DropdownMenuItem(
              value: 'late',
              child: Text('Late', style: TextStyle(color: Colors.orange)),
            ),
          ],
          onChanged: (value) {
            setState(() {
              _attendanceStatus[student.id] = value!;
            });
          },
          dropdownColor: Colors.white,
          icon: Icon(Icons.arrow_drop_down, color: textColor),
        ),
      ),
    );
  }

  Widget _buildAttendanceStatistics(List<Student> students) {
    // Count attendance statuses
    int presentCount = 0;
    int absentCount = 0;
    int lateCount = 0;

    for (var student in students) {
      final status = _attendanceStatus[student.id] ?? 'present';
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

    return Container(
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildStatisticItem('Present', presentCount, Colors.green),
          _buildStatisticItem('Absent', absentCount, Colors.red),
          _buildStatisticItem('Late', lateCount, Colors.orange),
        ],
      ),
    );
  }

  Widget _buildStatisticItem(String label, int count, Color color) {
    return Column(
      children: [
        Text(
          '$count',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  Widget _buildAttendanceBadge(String status) {
    String text;
    Color color;
    Color backgroundColor;
    IconData? icon;

    switch (status) {
      case 'present':
        text = 'Present';
        color = Colors.green;
        backgroundColor = Colors.green.shade50;
        icon = Icons.check;
        break;
      case 'absent':
        text = 'Absent';
        color = Colors.red;
        backgroundColor = Colors.red.shade50;
        icon = Icons.close;
        break;
      case 'late':
        text = 'Late';
        color = Colors.orange;
        backgroundColor = Colors.orange.shade50;
        icon = Icons.access_time;
        break;
      default:
        text = status;
        color = Colors.grey;
        backgroundColor = Colors.grey.shade50;
        icon = null;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) Icon(icon, size: 14, color: color),
          if (icon != null) const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBulkActionButtons() {
    return Container(
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Flexible(
            child: ElevatedButton.icon(
              onPressed: _markAllPresent,
              icon: const Icon(Icons.check, size: 18),
              label: const Text('All Present', style: TextStyle(fontSize: 12)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
          Flexible(
            child: ElevatedButton.icon(
              onPressed: _markAllAbsent,
              icon: const Icon(Icons.close, size: 18),
              label: const Text('All Absent', style: TextStyle(fontSize: 12)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
          Flexible(
            child: ElevatedButton.icon(
              onPressed: _markAllLate,
              icon: const Icon(Icons.access_time, size: 18),
              label: const Text('All Late', style: TextStyle(fontSize: 12)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _markAllLate() {
    final filteredStudents = _filterStudents();
    for (var student in filteredStudents) {
      setState(() {
        _attendanceStatus[student.id] = 'late';
      });
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('All students marked as late'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredStudents = _filterStudents();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _teacher != null
              ? '${_teacher!.name} - Attendance'
              : 'Teacher Attendance',
        ),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          if (!_isLoading && _teacher != null)
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _loadTeacherAndStudents,
              tooltip: 'Refresh Data',
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _teacher == null
          ? const Center(
              child: Text('Teacher not found', style: TextStyle(fontSize: 18)),
            )
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Teacher info card with enhanced UI and gradient background
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.blue.shade700, Colors.blue.shade400],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.blue.shade200.withOpacity(0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            if (constraints.maxWidth < 400) {
                              // Vertical layout for small screens
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  CircleAvatar(
                                    radius: 40,
                                    backgroundColor: Colors.white.withOpacity(
                                      0.2,
                                    ),
                                    child: Text(
                                      _teacher!.name.substring(0, 1),
                                      style: const TextStyle(
                                        fontSize: 28,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    _teacher!.name,
                                    style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 12),
                                  _buildTeacherInfoRow(
                                    Icons.school,
                                    _teacher!.subjects.isNotEmpty
                                        ? _teacher!.subjects.first
                                        : 'No subject assigned',
                                  ),
                                  const SizedBox(height: 8),
                                  _buildTeacherInfoRow(
                                    Icons.badge,
                                    'ID: ${_teacher!.employeeId}',
                                  ),
                                  const SizedBox(height: 8),
                                  _buildTeacherInfoRow(
                                    Icons.business,
                                    _teacher!.department,
                                  ),
                                ],
                              );
                            } else {
                              // Horizontal layout for larger screens
                              return Row(
                                children: [
                                  CircleAvatar(
                                    radius: 40,
                                    backgroundColor: Colors.white.withOpacity(
                                      0.2,
                                    ),
                                    child: Text(
                                      _teacher!.name.substring(0, 1),
                                      style: const TextStyle(
                                        fontSize: 28,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 20),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _teacher!.name,
                                          style: const TextStyle(
                                            fontSize: 24,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 12),
                                        _buildTeacherInfoRow(
                                          Icons.school,
                                          _teacher!.subjects.isNotEmpty
                                              ? _teacher!.subjects.first
                                              : 'No subject assigned',
                                        ),
                                        const SizedBox(height: 8),
                                        _buildTeacherInfoRow(
                                          Icons.badge,
                                          'ID: ${_teacher!.employeeId}',
                                        ),
                                        const SizedBox(height: 8),
                                        _buildTeacherInfoRow(
                                          Icons.business,
                                          _teacher!.department,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              );
                            }
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Enhanced attendance controls
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.blue.shade50,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                    Icons.assignment,
                                    color: Colors.blue,
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                const Text(
                                  'Attendance Session',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blue,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            LayoutBuilder(
                              builder: (context, constraints) {
                                if (constraints.maxWidth < 400) {
                                  // Vertical layout for small screens
                                  return Column(
                                    children: [
                                      _buildDropdownField(
                                        'Class',
                                        Icons.class_,
                                        _getAllAvailableClasses(),
                                        _selectedClass,
                                        (value) {
                                          setState(() {
                                            _selectedClass = value ?? 'all';
                                            // Reset section when class changes
                                            _selectedSection = 'all';
                                          });
                                        },
                                        (className) => className == 'all'
                                            ? 'All Classes'
                                            : className,
                                      ),
                                      const SizedBox(height: 16),
                                      _buildSectionDropdown(),
                                      const SizedBox(height: 16),
                                      _buildDateField(),
                                      const SizedBox(height: 16),
                                      _buildSubjectDropdown(),
                                    ],
                                  );
                                } else {
                                  // Horizontal layout for larger screens
                                  return Column(
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: _buildDropdownField(
                                              'Class',
                                              Icons.class_,
                                              _getAllAvailableClasses(),
                                              _selectedClass,
                                              (value) {
                                                setState(() {
                                                  _selectedClass =
                                                      value ?? 'all';
                                                  // Reset section when class changes
                                                  _selectedSection = 'all';
                                                });
                                              },
                                              (className) => className == 'all'
                                                  ? 'All Classes'
                                                  : className,
                                            ),
                                          ),
                                          const SizedBox(width: 16),
                                          Expanded(
                                            child: _buildSectionDropdown(),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 20),
                                      Row(
                                        children: [
                                          Expanded(child: _buildDateField()),
                                          const SizedBox(width: 16),
                                          Expanded(
                                            child: _buildSubjectDropdown(),
                                          ),
                                        ],
                                      ),
                                    ],
                                  );
                                }
                              },
                            ),
                            const SizedBox(height: 20),
                            // Quick action buttons
                            LayoutBuilder(
                              builder: (context, constraints) {
                                if (constraints.maxWidth < 350) {
                                  // Vertical layout for small screens
                                  return Column(
                                    children: [
                                      SizedBox(
                                        width: double.infinity,
                                        child: OutlinedButton.icon(
                                          onPressed: _markAllPresent,
                                          icon: const Icon(
                                            Icons.check_circle,
                                            color: Colors.green,
                                          ),
                                          label: const Text('Mark All Present'),
                                          style: OutlinedButton.styleFrom(
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 16,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            side: const BorderSide(
                                              color: Colors.green,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      SizedBox(
                                        width: double.infinity,
                                        child: OutlinedButton.icon(
                                          onPressed: _markAllAbsent,
                                          icon: const Icon(
                                            Icons.cancel,
                                            color: Colors.red,
                                          ),
                                          label: const Text('Mark All Absent'),
                                          style: OutlinedButton.styleFrom(
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 16,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            side: const BorderSide(
                                              color: Colors.red,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                } else {
                                  // Horizontal layout for larger screens
                                  return Row(
                                    children: [
                                      Expanded(
                                        child: OutlinedButton.icon(
                                          onPressed: _markAllPresent,
                                          icon: const Icon(
                                            Icons.check_circle,
                                            color: Colors.green,
                                          ),
                                          label: const Text('Mark All Present'),
                                          style: OutlinedButton.styleFrom(
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 16,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            side: const BorderSide(
                                              color: Colors.green,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: OutlinedButton.icon(
                                          onPressed: _markAllAbsent,
                                          icon: const Icon(
                                            Icons.cancel,
                                            color: Colors.red,
                                          ),
                                          label: const Text('Mark All Absent'),
                                          style: OutlinedButton.styleFrom(
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 16,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            side: const BorderSide(
                                              color: Colors.red,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                }
                              },
                            ),
                            const SizedBox(height: 20),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: _isRecording
                                    ? null
                                    : _recordAttendance,
                                icon: _isRecording
                                    ? const SizedBox(
                                        width: 24,
                                        height: 24,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 3,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Icon(Icons.save_alt),
                                label: Text(
                                  _isRecording
                                      ? 'Saving Attendance...'
                                      : 'Save Attendance',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  elevation: 2,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16.0),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Student List',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.blue,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '${filteredStudents.length} student(s)',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildAttendanceStatistics(filteredStudents),
                        const SizedBox(height: 12),
                        _buildBulkActionButtons(),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Enhanced students list
                    filteredStudents.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.people_outline,
                                  size: 80,
                                  color: Colors.grey.shade400,
                                ),
                                const SizedBox(height: 20),
                                const Text(
                                  'No students found',
                                  style: TextStyle(
                                    fontSize: 20,
                                    color: Colors.grey,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                const Text(
                                  'Try changing the filters',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: filteredStudents.length,
                            itemBuilder: (context, index) {
                              final student = filteredStudents[index];
                              return Container(
                                margin: const EdgeInsets.only(bottom: 16),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.grey.withOpacity(0.1),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: LayoutBuilder(
                                    builder: (context, constraints) {
                                      if (constraints.maxWidth < 350) {
                                        // Vertical layout for very small screens
                                        return Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                _buildStudentAvatar(
                                                  student.name,
                                                  _attendanceStatus[student
                                                          .id] ??
                                                      'present',
                                                ),
                                                const SizedBox(width: 12),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Row(
                                                        children: [
                                                          Expanded(
                                                            child: Text(
                                                              student.name,
                                                              style: const TextStyle(
                                                                fontSize: 18,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                              ),
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                            ),
                                                          ),
                                                          const SizedBox(
                                                            width: 8,
                                                          ),
                                                          Flexible(
                                                            child: _buildAttendanceBadge(
                                                              _attendanceStatus[student
                                                                      .id] ??
                                                                  'present',
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                      const SizedBox(height: 4),
                                                      Text(
                                                        '${student.className}-${student.section} (Roll: ${student.rollNumber})',
                                                        style: const TextStyle(
                                                          fontSize: 14,
                                                          color: Colors.grey,
                                                        ),
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 16),
                                            Container(
                                              decoration: BoxDecoration(
                                                color: Colors.grey.shade50,
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              child: Padding(
                                                padding: const EdgeInsets.all(
                                                  12.0,
                                                ),
                                                child: Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    const Text(
                                                      'Attendance Status',
                                                      style: TextStyle(
                                                        fontSize: 14,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      ),
                                                    ),
                                                    Flexible(
                                                      child:
                                                          _buildAttendanceStatusSelector(
                                                            student,
                                                          ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ],
                                        );
                                      } else {
                                        // Regular layout for larger screens
                                        return Row(
                                          children: [
                                            _buildStudentAvatar(
                                              student.name,
                                              _attendanceStatus[student.id] ??
                                                  'present',
                                            ),
                                            const SizedBox(width: 16),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Row(
                                                    children: [
                                                      Expanded(
                                                        child: Text(
                                                          student.name,
                                                          style:
                                                              const TextStyle(
                                                                fontSize: 18,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                              ),
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                        ),
                                                      ),
                                                      const SizedBox(width: 8),
                                                      Flexible(
                                                        child: _buildAttendanceBadge(
                                                          _attendanceStatus[student
                                                                  .id] ??
                                                              'present',
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    '${student.className} - ${student.section} (Roll: ${student.rollNumber})',
                                                    style: const TextStyle(
                                                      fontSize: 15,
                                                      color: Colors.grey,
                                                    ),
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(width: 16),
                                            Flexible(
                                              child:
                                                  _buildAttendanceStatusSelector(
                                                    student,
                                                  ),
                                            ),
                                          ],
                                        );
                                      }
                                    },
                                  ),
                                ),
                              );
                            },
                          ),
                  ],
                ),
              ),
            ),
    );
  }
}
