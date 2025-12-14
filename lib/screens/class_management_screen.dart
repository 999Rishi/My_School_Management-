import 'package:flutter/material.dart';
import '../utils/class_utils.dart';

class ClassManagementScreen extends StatefulWidget {
  const ClassManagementScreen({super.key});

  @override
  State<ClassManagementScreen> createState() => _ClassManagementScreenState();
}

class _ClassManagementScreenState extends State<ClassManagementScreen> {
  String _selectedClass = '';

  @override
  void initState() {
    super.initState();
    // Initialize with the first available class if any exist
    if (ClassUtils.availableClasses.isNotEmpty) {
      _selectedClass = ClassUtils.availableClasses[0]['name'];
    }
  }

  void _deleteClass(String className) {
    setState(() {
      ClassUtils.deleteClass(className);
      // If we deleted the selected class, update the selection
      if (_selectedClass == className) {
        if (ClassUtils.availableClasses.isNotEmpty) {
          _selectedClass = ClassUtils.availableClasses[0]['name'];
        } else {
          _selectedClass = '';
        }
      }
    });

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Class $className deleted')));
  }

  void _deleteSection(String className, String sectionName) {
    setState(() {
      ClassUtils.deleteSection(className, sectionName);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Section $sectionName removed from $className')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Class Management'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 4,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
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
                      'Class Management',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Manage your school classes and sections',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Classes List Section
              Row(
                children: [
                  const Text(
                    'Available Classes',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.blue,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${ClassUtils.availableClasses.length}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Classes List
              Container(
                height: 300,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      spreadRadius: 2,
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: ClassUtils.availableClasses.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.class_, size: 64, color: Colors.grey),
                            SizedBox(height: 16),
                            Text(
                              'No classes added yet',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Add your first class below',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: ClassUtils.availableClasses.length,
                        itemBuilder: (context, index) {
                          final classData = ClassUtils.availableClasses[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 16),
                            elevation: 2,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        classData['name'],
                                        style: const TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black87,
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(
                                          Icons.delete,
                                          color: Colors.red,
                                        ),
                                        onPressed: () =>
                                            _deleteClass(classData['name']),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  const Text(
                                    'Sections:',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black54,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      ...classData['sections'].map<Widget>((
                                        section,
                                      ) {
                                        return Chip(
                                          label: Text(
                                            section,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          backgroundColor: Colors.blue.shade100,
                                          deleteIcon: const Icon(
                                            Icons.close,
                                            size: 18,
                                          ),
                                          onDeleted: () => _deleteSection(
                                            classData['name'],
                                            section,
                                          ),
                                        );
                                      }).toList(),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Show a dialog or bottom sheet with options to add class or section
          _showAddOptionsDialog(context);
        },
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddOptionsDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Add New',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.class_, color: Colors.blue),
                title: const Text('Add New Class'),
                onTap: () {
                  Navigator.pop(context);
                  _showAddClassDialog(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.group, color: Colors.green),
                title: const Text('Add New Section'),
                onTap: () {
                  Navigator.pop(context);
                  _showAddSectionDialog(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showAddClassDialog(BuildContext context) {
    final classNameController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Add New Class'),
          content: TextField(
            controller: classNameController,
            decoration: const InputDecoration(
              hintText: 'Enter class name',
              labelText: 'Class Name',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                String className = classNameController.text.trim();
                if (className.isNotEmpty) {
                  // Check if class already exists
                  bool classExists = ClassUtils.availableClasses.any(
                    (classData) => classData['name'] == className,
                  );
                  if (!classExists) {
                    setState(() {
                      ClassUtils.addClass(className);
                      // If this is the first class, select it
                      if (_selectedClass.isEmpty &&
                          ClassUtils.availableClasses.isNotEmpty) {
                        _selectedClass = className;
                      }
                    });
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Class $className added successfully'),
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Class already exists')),
                    );
                  }
                }
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  void _showAddSectionDialog(BuildContext context) {
    final sectionController = TextEditingController();
    String selectedClass = _selectedClass;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Add New Section'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(
                      labelText: 'Select Class',
                    ),
                    items: ClassUtils.availableClasses.isEmpty
                        ? []
                        : ClassUtils.availableClasses
                              .map(
                                (classData) => DropdownMenuItem<String>(
                                  value: classData['name'] as String,
                                  child: Text(classData['name'] as String),
                                ),
                              )
                              .toList(),
                    onChanged: ClassUtils.availableClasses.isEmpty
                        ? null
                        : (value) {
                            setState(() {
                              selectedClass = value ?? '';
                            });
                          },
                    initialValue: ClassUtils.availableClasses.isEmpty
                        ? null
                        : selectedClass.isEmpty
                        ? ClassUtils.availableClasses[0]['name']
                        : selectedClass,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: sectionController,
                    decoration: const InputDecoration(
                      hintText: 'Enter section name',
                      labelText: 'Section Name',
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (selectedClass.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please select a class first'),
                        ),
                      );
                      return;
                    }

                    String sectionName = sectionController.text.trim();
                    if (sectionName.isNotEmpty) {
                      setState(() {
                        ClassUtils.addSection(selectedClass, sectionName);
                      });
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Section $sectionName added to $selectedClass',
                          ),
                        ),
                      );
                    }
                  },
                  child: const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
