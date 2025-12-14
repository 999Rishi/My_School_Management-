import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/student.dart';
import '../providers/student_provider.dart';
import '../utils/class_utils.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class AddEditStudentScreen extends StatefulWidget {
  final Student? student; // Null for add, non-null for edit

  const AddEditStudentScreen({super.key, this.student});

  @override
  State<AddEditStudentScreen> createState() => _AddEditStudentScreenState();
}

class _AddEditStudentScreenState extends State<AddEditStudentScreen> {
  final _formKey = GlobalKey<FormState>();
  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // Controllers
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _rollNumberController;
  late TextEditingController _dateOfBirthController;
  late TextEditingController _addressController;
  late TextEditingController _guardianNameController;
  late TextEditingController _guardianPhoneController;
  late TextEditingController _guardianEmailController;

  // Class and section selection
  String _selectedClass = '';
  String _selectedSection = '';

  // Date picker
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
    // Initialize class and section from existing student or defaults
    _selectedClass = widget.student?.className ?? 'Class 10';
    _selectedSection = widget.student?.section ?? 'A';
  }

  void _initializeControllers() {
    _nameController = TextEditingController(text: widget.student?.name ?? '');
    _emailController = TextEditingController(text: widget.student?.email ?? '');
    _phoneController = TextEditingController(text: widget.student?.phone ?? '');
    _rollNumberController = TextEditingController(
      text: widget.student?.rollNumber.toString() ?? '',
    );
    _dateOfBirthController = TextEditingController(
      text: widget.student?.dateOfBirth != null
          ? '${widget.student!.dateOfBirth.day}/${widget.student!.dateOfBirth.month}/${widget.student!.dateOfBirth.year}'
          : '',
    );
    _selectedDate = widget.student?.dateOfBirth;
    _addressController = TextEditingController(
      text: widget.student?.address ?? '',
    );
    _guardianNameController = TextEditingController(
      text: widget.student?.guardianName ?? '',
    );
    _guardianPhoneController = TextEditingController(
      text: widget.student?.guardianPhone ?? '',
    );
    _guardianEmailController = TextEditingController(
      text: widget.student?.guardianEmail ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _rollNumberController.dispose();
    _dateOfBirthController.dispose();
    _addressController.dispose();
    _guardianNameController.dispose();
    _guardianPhoneController.dispose();
    _guardianEmailController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
      });
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _dateOfBirthController.text =
            '${picked.day}/${picked.month}/${picked.year}';
      });
    }
  }

  void _saveStudent() async {
    if (_formKey.currentState!.validate()) {
      final studentProvider = Provider.of<StudentProvider>(
        context,
        listen: false,
      );

      // Create student object
      final student = Student(
        id:
            widget.student?.id ??
            DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        className: _selectedClass,
        section: _selectedSection,
        rollNumber: int.tryParse(_rollNumberController.text) ?? 0,
        photoUrl: '', // In a real app, this would be the uploaded image URL
        dateOfBirth: _selectedDate ?? DateTime.now(),
        address: _addressController.text.trim(),
        guardianName: _guardianNameController.text.trim(),
        guardianPhone: _guardianPhoneController.text.trim(),
        guardianEmail: _guardianEmailController.text.trim(),
        documents: [], // Empty for now
        createdAt: widget.student?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );

      bool success;
      if (widget.student == null) {
        // Add new student
        success = await studentProvider.addStudent(student);
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Student added successfully')),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to add student')),
          );
        }
      } else {
        // Update existing student
        success = await studentProvider.updateStudent(student);
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Student updated successfully')),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to update student')),
          );
        }
      }

      if (success && mounted) {
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.student == null ? 'Add Student' : 'Edit Student'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Photo section
                Center(
                  child: GestureDetector(
                    onTap: _pickImage,
                    child: CircleAvatar(
                      radius: 50,
                      backgroundImage: _selectedImage != null
                          ? FileImage(_selectedImage!)
                          : widget.student?.photoUrl.isNotEmpty == true
                          ? NetworkImage(widget.student!.photoUrl)
                                as ImageProvider
                          : null,
                      child:
                          _selectedImage == null &&
                              (widget.student?.photoUrl.isEmpty ?? true)
                          ? const Icon(Icons.person, size: 50)
                          : null,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Basic Information',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                _buildTextFormField(
                  controller: _nameController,
                  label: 'Full Name',
                  icon: Icons.person,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter student name';
                    }
                    return null;
                  },
                ),
                _buildTextFormField(
                  controller: _emailController,
                  label: 'Email',
                  icon: Icons.email,
                  keyboardType: TextInputType.emailAddress,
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
                _buildTextFormField(
                  controller: _phoneController,
                  label: 'Phone',
                  icon: Icons.phone,
                  keyboardType: TextInputType.phone,
                ),
                Row(
                  children: [
                    Expanded(child: _buildClassDropdown()),
                    const SizedBox(width: 16),
                    Expanded(child: _buildSectionDropdown()),
                  ],
                ),
                _buildTextFormField(
                  controller: _rollNumberController,
                  label: 'Roll Number',
                  icon: Icons.confirmation_number,
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter roll number';
                    }
                    if (int.tryParse(value) == null) {
                      return 'Please enter a valid number';
                    }
                    return null;
                  },
                ),
                _buildTextFormField(
                  controller: _dateOfBirthController,
                  label: 'Date of Birth',
                  icon: Icons.calendar_today,
                  readOnly: true,
                  onTap: () => _selectDate(context),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please select date of birth';
                    }
                    return null;
                  },
                ),
                _buildTextFormField(
                  controller: _addressController,
                  label: 'Address',
                  icon: Icons.location_on,
                  maxLines: 3,
                ),
                const SizedBox(height: 20),
                const Text(
                  'Guardian Information',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                _buildTextFormField(
                  controller: _guardianNameController,
                  label: 'Guardian Name',
                  icon: Icons.person,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter guardian name';
                    }
                    return null;
                  },
                ),
                _buildTextFormField(
                  controller: _guardianPhoneController,
                  label: 'Guardian Phone',
                  icon: Icons.phone,
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter guardian phone';
                    }
                    return null;
                  },
                ),
                _buildTextFormField(
                  controller: _guardianEmailController,
                  label: 'Guardian Email',
                  icon: Icons.email,
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter guardian email';
                    }
                    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                      return 'Please enter a valid email';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _saveStudent,
                    child: Text(
                      widget.student == null ? 'Add Student' : 'Update Student',
                      style: const TextStyle(fontSize: 18),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextFormField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    bool readOnly = false,
    VoidCallback? onTap,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          prefixIcon: Icon(icon),
        ),
        validator: validator,
        keyboardType: keyboardType,
        readOnly: readOnly,
        onTap: onTap,
        maxLines: maxLines,
      ),
    );
  }

  Widget _buildClassDropdown() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: DropdownButtonFormField<String>(
        decoration: const InputDecoration(
          labelText: 'Class',
          border: OutlineInputBorder(),
          prefixIcon: Icon(Icons.class_),
        ),
        initialValue: _selectedClass,
        items: ClassUtils.availableClasses
            .map(
              (classData) => DropdownMenuItem<String>(
                value: classData['name'] as String,
                child: Text(classData['name'] as String),
              ),
            )
            .toList(),
        onChanged: (value) {
          setState(() {
            _selectedClass = value ?? 'Class 10';
            // Reset section when class changes
            _selectedSection = 'A';
          });
        },
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please select a class';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildSectionDropdown() {
    // Get sections for the selected class
    List<String> sections = ClassUtils.getSectionNames(_selectedClass);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: DropdownButtonFormField<String>(
        decoration: const InputDecoration(
          labelText: 'Section',
          border: OutlineInputBorder(),
          prefixIcon: Icon(Icons.group),
        ),
        initialValue: _selectedSection,
        items: sections
            .map(
              (section) => DropdownMenuItem<String>(
                value: section,
                child: Text(section),
              ),
            )
            .toList(),
        onChanged: (value) {
          setState(() {
            _selectedSection = value ?? 'A';
          });
        },
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please select a section';
          }
          return null;
        },
      ),
    );
  }
}
