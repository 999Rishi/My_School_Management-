import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/teacher.dart';
import '../providers/teacher_provider.dart';
import 'teacher_attendance_screen.dart';

class TeacherManagementScreen extends StatefulWidget {
  const TeacherManagementScreen({super.key});

  @override
  State<TeacherManagementScreen> createState() =>
      _TeacherManagementScreenState();
}

class _TeacherManagementScreenState extends State<TeacherManagementScreen> {
  String _searchQuery = '';
  String _selectedDepartment = 'all';
  bool _showOnlyActive = true;

  @override
  void initState() {
    super.initState();
    // Load teachers when screen is opened
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final teacherProvider = Provider.of<TeacherProvider>(
        context,
        listen: false,
      );
      teacherProvider.loadTeachers();
    });
  }

  void _addTeacher() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return const _AddTeacherDialog();
      },
    );
  }

  void _editTeacher(Teacher teacher) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return _EditTeacherDialog(teacher: teacher);
      },
    );
  }

  void _deleteTeacher(Teacher teacher) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Teacher'),
          content: Text('Are you sure you want to delete ${teacher.name}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                final teacherProvider = Provider.of<TeacherProvider>(
                  context,
                  listen: false,
                );
                bool success = await teacherProvider.deleteTeacher(teacher.id);
                if (success) {
                  if (mounted) {
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Teacher deleted successfully'),
                      ),
                    );
                  }
                } else {
                  if (mounted) {
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Failed to delete teacher')),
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

  void _viewTeacherAttendance(Teacher teacher) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TeacherAttendanceScreen(teacherId: teacher.id),
      ),
    );
  }

  void _refreshTeachers() {
    final teacherProvider = Provider.of<TeacherProvider>(
      context,
      listen: false,
    );
    teacherProvider.loadTeachers();
  }

  List<Teacher> _filterTeachers(List<Teacher> teachers) {
    List<Teacher> filtered = teachers;

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((teacher) {
        return teacher.name.toLowerCase().contains(
              _searchQuery.toLowerCase(),
            ) ||
            teacher.employeeId.toLowerCase().contains(
              _searchQuery.toLowerCase(),
            ) ||
            teacher.department.toLowerCase().contains(
              _searchQuery.toLowerCase(),
            ) ||
            teacher.subjects.any(
              (subject) =>
                  subject.toLowerCase().contains(_searchQuery.toLowerCase()),
            );
      }).toList();
    }

    // Apply department filter
    if (_selectedDepartment != 'all') {
      filtered = filtered
          .where((teacher) => teacher.department == _selectedDepartment)
          .toList();
    }

    return filtered;
  }

  List<String> _getDepartments(List<Teacher> teachers) {
    final departments = <String>{'all'};
    for (var teacher in teachers) {
      departments.add(teacher.department);
    }
    return departments.toList()..sort();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Teacher Management'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshTeachers,
            tooltip: 'Refresh Teachers',
          ),
        ],
      ),
      body: Consumer<TeacherProvider>(
        builder: (context, teacherProvider, child) {
          final filteredTeachers = _filterTeachers(teacherProvider.teachers);
          final departments = _getDepartments(teacherProvider.teachers);

          return Column(
            children: [
              // Enhanced search and filter section
              Card(
                margin: const EdgeInsets.all(16.0),
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      TextField(
                        decoration: InputDecoration(
                          hintText:
                              'Search teachers by name, ID, department or subject...',
                          prefixIcon: const Icon(Icons.search),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                        ),
                        onChanged: (value) {
                          setState(() {
                            _searchQuery = value;
                          });
                        },
                      ),
                      const SizedBox(height: 16),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          if (constraints.maxWidth < 400) {
                            // Vertical layout for small screens
                            return Column(
                              children: [
                                DropdownButtonFormField<String>(
                                  decoration: InputDecoration(
                                    labelText: 'Department',
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    prefixIcon: const Icon(Icons.business),
                                  ),
                                  items: departments.map((dept) {
                                    return DropdownMenuItem(
                                      value: dept,
                                      child: Text(
                                        dept == 'all'
                                            ? 'All Departments'
                                            : dept,
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: (value) {
                                    setState(() {
                                      _selectedDepartment = value ?? 'all';
                                    });
                                  },
                                  initialValue: _selectedDepartment,
                                ),
                                const SizedBox(height: 16),
                                ListTile(
                                  title: const Text('Active Only'),
                                  trailing: Switch(
                                    value: _showOnlyActive,
                                    onChanged: (value) {
                                      setState(() {
                                        _showOnlyActive = value;
                                      });
                                    },
                                    activeThumbColor: Colors.blue,
                                  ),
                                ),
                              ],
                            );
                          } else {
                            // Horizontal layout for larger screens
                            return Row(
                              children: [
                                Expanded(
                                  child: DropdownButtonFormField<String>(
                                    decoration: InputDecoration(
                                      labelText: 'Department',
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      prefixIcon: const Icon(Icons.business),
                                    ),
                                    items: departments.map((dept) {
                                      return DropdownMenuItem(
                                        value: dept,
                                        child: Text(
                                          dept == 'all'
                                              ? 'All Departments'
                                              : dept,
                                        ),
                                      );
                                    }).toList(),
                                    onChanged: (value) {
                                      setState(() {
                                        _selectedDepartment = value ?? 'all';
                                      });
                                    },
                                    initialValue: _selectedDepartment,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: ListTile(
                                    title: const Text('Active Only'),
                                    trailing: Switch(
                                      value: _showOnlyActive,
                                      onChanged: (value) {
                                        setState(() {
                                          _showOnlyActive = value;
                                        });
                                      },
                                      activeThumbColor: Colors.blue,
                                    ),
                                  ),
                                ),
                              ],
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
              // Show error message if there is one
              if (teacherProvider.errorMessage != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16.0),
                  color: Colors.red.shade100,
                  child: Text(
                    teacherProvider.errorMessage!,
                    style: const TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              // Teacher list header
              if (!teacherProvider.isLoading)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${filteredTeachers.length} Teachers Found',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: _addTeacher,
                        icon: const Icon(Icons.add),
                        label: const Text('Add Teacher'),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
              // Teacher list
              if (teacherProvider.isLoading)
                const Expanded(
                  child: Center(child: CircularProgressIndicator()),
                )
              else
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      _refreshTeachers();
                    },
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      itemCount: filteredTeachers.length,
                      itemBuilder: (context, index) {
                        final teacher = filteredTeachers[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 8.0),
                          elevation: 3,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: LayoutBuilder(
                              builder: (context, constraints) {
                                if (constraints.maxWidth < 350) {
                                  // Vertical layout for small screens
                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          CircleAvatar(
                                            radius: 20,
                                            backgroundColor:
                                                Colors.blue.shade100,
                                            child: Text(
                                              teacher.name.substring(0, 1),
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.blue.shade700,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  teacher.name,
                                                  style: const TextStyle(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  '${teacher.subjects.isNotEmpty ? teacher.subjects.first : 'No subject'} - ${teacher.department}',
                                                  style: const TextStyle(
                                                    fontSize: 13,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'ID: ${teacher.employeeId} | Joined: ${DateFormat('MMM yyyy').format(teacher.joiningDate)}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: PopupMenuButton<String>(
                                          onSelected: (String result) {
                                            if (result == 'attendance') {
                                              _viewTeacherAttendance(teacher);
                                            } else if (result == 'edit') {
                                              _editTeacher(teacher);
                                            } else if (result == 'delete') {
                                              _deleteTeacher(teacher);
                                            }
                                          },
                                          itemBuilder: (BuildContext context) =>
                                              <PopupMenuEntry<String>>[
                                                const PopupMenuItem<String>(
                                                  value: 'attendance',
                                                  child: ListTile(
                                                    leading: Icon(
                                                      Icons.check_circle,
                                                      color: Colors.blue,
                                                      size: 16,
                                                    ),
                                                    title: Text(
                                                      'Take Attendance',
                                                      style: TextStyle(
                                                        fontSize: 12,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                const PopupMenuItem<String>(
                                                  value: 'edit',
                                                  child: ListTile(
                                                    leading: Icon(
                                                      Icons.edit,
                                                      color: Colors.green,
                                                      size: 16,
                                                    ),
                                                    title: Text(
                                                      'Edit',
                                                      style: TextStyle(
                                                        fontSize: 12,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                const PopupMenuItem<String>(
                                                  value: 'delete',
                                                  child: ListTile(
                                                    leading: Icon(
                                                      Icons.delete,
                                                      color: Colors.red,
                                                      size: 16,
                                                    ),
                                                    title: Text(
                                                      'Delete',
                                                      style: TextStyle(
                                                        fontSize: 12,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                        ),
                                      ),
                                    ],
                                  );
                                } else {
                                  // Regular layout for larger screens
                                  return Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 25,
                                        backgroundColor: Colors.blue.shade100,
                                        child: Text(
                                          teacher.name.substring(0, 1),
                                          style: TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.blue.shade700,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              teacher.name,
                                              style: const TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              '${teacher.subjects.isNotEmpty ? teacher.subjects.first : 'No subject'} - ${teacher.department}',
                                              style: const TextStyle(
                                                fontSize: 15,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              'ID: ${teacher.employeeId} | Joined: ${DateFormat('MMM yyyy').format(teacher.joiningDate)}',
                                              style: const TextStyle(
                                                fontSize: 13,
                                                color: Colors.grey,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      PopupMenuButton<String>(
                                        onSelected: (String result) {
                                          if (result == 'attendance') {
                                            _viewTeacherAttendance(teacher);
                                          } else if (result == 'edit') {
                                            _editTeacher(teacher);
                                          } else if (result == 'delete') {
                                            _deleteTeacher(teacher);
                                          }
                                        },
                                        itemBuilder: (BuildContext context) =>
                                            <PopupMenuEntry<String>>[
                                              const PopupMenuItem<String>(
                                                value: 'attendance',
                                                child: ListTile(
                                                  leading: Icon(
                                                    Icons.check_circle,
                                                    color: Colors.blue,
                                                  ),
                                                  title: Text(
                                                    'Take Attendance',
                                                  ),
                                                ),
                                              ),
                                              const PopupMenuItem<String>(
                                                value: 'edit',
                                                child: ListTile(
                                                  leading: Icon(
                                                    Icons.edit,
                                                    color: Colors.green,
                                                  ),
                                                  title: Text('Edit'),
                                                ),
                                              ),
                                              const PopupMenuItem<String>(
                                                value: 'delete',
                                                child: ListTile(
                                                  leading: Icon(
                                                    Icons.delete,
                                                    color: Colors.red,
                                                  ),
                                                  title: Text('Delete'),
                                                ),
                                              ),
                                            ],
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
                  ),
                ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addTeacher,
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _AddTeacherDialog extends StatefulWidget {
  const _AddTeacherDialog();

  @override
  State<_AddTeacherDialog> createState() => _AddTeacherDialogState();
}

class _AddTeacherDialogState extends State<_AddTeacherDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _addressController;
  late TextEditingController _qualificationController;
  late TextEditingController _departmentController;
  late TextEditingController _designationController;
  late TextEditingController _employeeIdController;
  late TextEditingController _salaryController;
  DateTime _dateOfBirth = DateTime.now();
  DateTime _joiningDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _emailController = TextEditingController();
    _phoneController = TextEditingController();
    _addressController = TextEditingController();
    _qualificationController = TextEditingController();
    _departmentController = TextEditingController();
    _designationController = TextEditingController();
    _employeeIdController = TextEditingController();
    _salaryController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _qualificationController.dispose();
    _departmentController.dispose();
    _designationController.dispose();
    _employeeIdController.dispose();
    _salaryController.dispose();
    super.dispose();
  }

  Future<void> _selectDateOfBirth(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _dateOfBirth,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _dateOfBirth) {
      setState(() {
        _dateOfBirth = picked;
      });
    }
  }

  Future<void> _selectJoiningDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _joiningDate,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      helpText: 'Select Joining Date',
    );
    if (picked != null && picked != _joiningDate) {
      setState(() {
        _joiningDate = picked;
      });
    }
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      // Create a new teacher object
      final newTeacher = Teacher(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text,
        email: _emailController.text,
        phone: _phoneController.text,
        photoUrl: '',
        dateOfBirth: _dateOfBirth,
        address: _addressController.text,
        qualification: _qualificationController.text,
        department: _departmentController.text,
        subjects: [], // Empty for now
        assignedClasses: [], // Empty for now
        joiningDate: _joiningDate,
        employeeId: _employeeIdController.text,
        designation: _designationController.text,
        salary: double.tryParse(_salaryController.text) ?? 0.0,
        documents: [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Add the teacher using the provider
      final teacherProvider = Provider.of<TeacherProvider>(
        context,
        listen: false,
      );

      bool success = await teacherProvider.addTeacher(newTeacher);

      if (success) {
        if (mounted) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Teacher added successfully')),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to add teacher')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add New Teacher'),
      content: SizedBox(
        width: MediaQuery.of(context).size.width * 0.8,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Full Name *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter teacher name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(
                    labelText: 'Email *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter email';
                    }
                    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                      return 'Please enter a valid email';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _phoneController,
                  decoration: const InputDecoration(
                    labelText: 'Phone *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter phone number';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _addressController,
                  decoration: const InputDecoration(
                    labelText: 'Address',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _qualificationController,
                  decoration: const InputDecoration(
                    labelText: 'Qualification *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter qualification';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _departmentController,
                  decoration: const InputDecoration(
                    labelText: 'Department *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter department';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _designationController,
                  decoration: const InputDecoration(
                    labelText: 'Designation *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter designation';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _employeeIdController,
                  decoration: const InputDecoration(
                    labelText: 'Employee ID *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter employee ID';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _salaryController,
                  decoration: const InputDecoration(
                    labelText: 'Salary *',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter salary';
                    }
                    if (double.tryParse(value) == null) {
                      return 'Please enter a valid number';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                ListTile(
                  title: const Text('Date of Birth'),
                  subtitle: Text(DateFormat('yyyy-MM-dd').format(_dateOfBirth)),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () => _selectDateOfBirth(context),
                ),
                ListTile(
                  title: const Text('Joining Date'),
                  subtitle: Text(DateFormat('yyyy-MM-dd').format(_joiningDate)),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () => _selectJoiningDate(context),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _submitForm,
          child: const Text('Add Teacher'),
        ),
      ],
    );
  }
}

class _EditTeacherDialog extends StatefulWidget {
  final Teacher teacher;

  const _EditTeacherDialog({required this.teacher});

  @override
  State<_EditTeacherDialog> createState() => _EditTeacherDialogState();
}

class _EditTeacherDialogState extends State<_EditTeacherDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _addressController;
  late TextEditingController _qualificationController;
  late TextEditingController _departmentController;
  late TextEditingController _designationController;
  late TextEditingController _employeeIdController;
  late TextEditingController _salaryController;
  late DateTime _dateOfBirth;
  late DateTime _joiningDate;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.teacher.name);
    _emailController = TextEditingController(text: widget.teacher.email);
    _phoneController = TextEditingController(text: widget.teacher.phone);
    _addressController = TextEditingController(text: widget.teacher.address);
    _qualificationController = TextEditingController(
      text: widget.teacher.qualification,
    );
    _departmentController = TextEditingController(
      text: widget.teacher.department,
    );
    _designationController = TextEditingController(
      text: widget.teacher.designation,
    );
    _employeeIdController = TextEditingController(
      text: widget.teacher.employeeId,
    );
    _salaryController = TextEditingController(
      text: widget.teacher.salary.toString(),
    );
    _dateOfBirth = widget.teacher.dateOfBirth;
    _joiningDate = widget.teacher.joiningDate;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _qualificationController.dispose();
    _departmentController.dispose();
    _designationController.dispose();
    _employeeIdController.dispose();
    _salaryController.dispose();
    super.dispose();
  }

  Future<void> _selectDateOfBirth(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _dateOfBirth,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _dateOfBirth) {
      setState(() {
        _dateOfBirth = picked;
      });
    }
  }

  Future<void> _selectJoiningDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _joiningDate,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      helpText: 'Select Joining Date',
    );
    if (picked != null && picked != _joiningDate) {
      setState(() {
        _joiningDate = picked;
      });
    }
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      // Create an updated teacher object
      final updatedTeacher = widget.teacher.copyWith(
        name: _nameController.text,
        email: _emailController.text,
        phone: _phoneController.text,
        address: _addressController.text,
        qualification: _qualificationController.text,
        department: _departmentController.text,
        designation: _designationController.text,
        employeeId: _employeeIdController.text,
        salary:
            double.tryParse(_salaryController.text) ?? widget.teacher.salary,
        dateOfBirth: _dateOfBirth,
        joiningDate: _joiningDate,
        updatedAt: DateTime.now(),
      );

      // Update the teacher using the provider
      final teacherProvider = Provider.of<TeacherProvider>(
        context,
        listen: false,
      );

      bool success = await teacherProvider.updateTeacher(updatedTeacher);

      if (success) {
        if (mounted) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Teacher updated successfully')),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to update teacher')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Teacher'),
      content: SizedBox(
        width: MediaQuery.of(context).size.width * 0.8,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Full Name *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter teacher name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(
                    labelText: 'Email *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter email';
                    }
                    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                      return 'Please enter a valid email';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _phoneController,
                  decoration: const InputDecoration(
                    labelText: 'Phone *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter phone number';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _addressController,
                  decoration: const InputDecoration(
                    labelText: 'Address',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _qualificationController,
                  decoration: const InputDecoration(
                    labelText: 'Qualification *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter qualification';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _departmentController,
                  decoration: const InputDecoration(
                    labelText: 'Department *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter department';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _designationController,
                  decoration: const InputDecoration(
                    labelText: 'Designation *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter designation';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _employeeIdController,
                  decoration: const InputDecoration(
                    labelText: 'Employee ID *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter employee ID';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _salaryController,
                  decoration: const InputDecoration(
                    labelText: 'Salary *',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter salary';
                    }
                    if (double.tryParse(value) == null) {
                      return 'Please enter a valid number';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                ListTile(
                  title: const Text('Date of Birth'),
                  subtitle: Text(DateFormat('yyyy-MM-dd').format(_dateOfBirth)),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () => _selectDateOfBirth(context),
                ),
                ListTile(
                  title: const Text('Joining Date'),
                  subtitle: Text(DateFormat('yyyy-MM-dd').format(_joiningDate)),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () => _selectJoiningDate(context),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _submitForm,
          child: const Text('Update Teacher'),
        ),
      ],
    );
  }
}
