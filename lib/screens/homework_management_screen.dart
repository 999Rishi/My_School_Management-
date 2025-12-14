import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/homework.dart';
import '../providers/homework_provider.dart';

class HomeworkManagementScreen extends StatefulWidget {
  const HomeworkManagementScreen({super.key});

  @override
  State<HomeworkManagementScreen> createState() =>
      _HomeworkManagementScreenState();
}

class _HomeworkManagementScreenState extends State<HomeworkManagementScreen> {
  String _selectedClass = 'all';
  String _selectedSection = 'all';
  String _selectedSubject = 'all';

  @override
  void initState() {
    super.initState();
    // Load homework when screen is opened
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final homeworkProvider = Provider.of<HomeworkProvider>(
        context,
        listen: false,
      );
      homeworkProvider.loadHomework();
    });
  }

  void _assignHomework() {
    // TODO: Implement assign homework functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Assign homework functionality to be implemented'),
      ),
    );
  }

  void _viewHomeworkDetails(Homework homework) {
    // TODO: Implement view homework details functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('View homework details functionality to be implemented'),
      ),
    );
  }

  void _deleteHomework(Homework homework) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Homework'),
          content: Text('Are you sure you want to delete "${homework.title}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                final homeworkProvider = Provider.of<HomeworkProvider>(
                  context,
                  listen: false,
                );
                bool success = await homeworkProvider.deleteHomework(
                  homework.id,
                );
                if (success) {
                  if (mounted) {
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Homework deleted successfully'),
                      ),
                    );
                  }
                } else {
                  if (mounted) {
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Failed to delete homework'),
                      ),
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

  void _refreshHomework() {
    final homeworkProvider = Provider.of<HomeworkProvider>(
      context,
      listen: false,
    );
    homeworkProvider.loadHomework();
  }

  List<Homework> _filterHomework(List<Homework> homeworkList) {
    List<Homework> filtered = homeworkList;

    // Filter by class if not 'all'
    if (_selectedClass != 'all') {
      filtered = filtered
          .where((homework) => homework.classId == _selectedClass)
          .toList();
    }

    // Filter by section if not 'all'
    if (_selectedSection != 'all') {
      filtered = filtered
          .where((homework) => homework.section == _selectedSection)
          .toList();
    }

    // Filter by subject if not 'all'
    if (_selectedSubject != 'all') {
      filtered = filtered
          .where((homework) => homework.subject == _selectedSubject)
          .toList();
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Homework Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshHomework,
          ),
        ],
      ),
      body: Consumer<HomeworkProvider>(
        builder: (context, homeworkProvider, child) {
          List<Homework> filteredHomework = _filterHomework(
            homeworkProvider.homeworkList,
          );

          return Column(
            children: [
              // Filters
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            decoration: const InputDecoration(
                              labelText: 'Class',
                              border: OutlineInputBorder(),
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'all',
                                child: Text('All Classes'),
                              ),
                              DropdownMenuItem(
                                value: 'class_1',
                                child: Text('Class 1'),
                              ),
                              DropdownMenuItem(
                                value: 'class_2',
                                child: Text('Class 2'),
                              ),
                              DropdownMenuItem(
                                value: 'class_10',
                                child: Text('Class 10'),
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
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        labelText: 'Subject',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'all',
                          child: Text('All Subjects'),
                        ),
                        DropdownMenuItem(
                          value: 'Mathematics',
                          child: Text('Mathematics'),
                        ),
                        DropdownMenuItem(
                          value: 'Science',
                          child: Text('Science'),
                        ),
                        DropdownMenuItem(
                          value: 'English',
                          child: Text('English'),
                        ),
                        DropdownMenuItem(
                          value: 'Social Studies',
                          child: Text('Social Studies'),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _selectedSubject = value ?? 'all';
                        });
                      },
                      initialValue: _selectedSubject,
                    ),
                  ],
                ),
              ),
              // Homework list
              if (homeworkProvider.isLoading)
                const Expanded(
                  child: Center(child: CircularProgressIndicator()),
                )
              else
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      _refreshHomework();
                    },
                    child: ListView.builder(
                      itemCount: filteredHomework.length,
                      itemBuilder: (context, index) {
                        final homework = filteredHomework[index];

                        return Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 16.0,
                            vertical: 8.0,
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
                                    Expanded(
                                      child: Text(
                                        homework.title,
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8.0,
                                        vertical: 4.0,
                                      ),
                                      decoration: BoxDecoration(
                                        color: homework.isOverdue
                                            ? Colors.red.withOpacity(0.2)
                                            : homework.isDueToday
                                            ? Colors.orange.withOpacity(0.2)
                                            : Colors.green.withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(
                                          4.0,
                                        ),
                                      ),
                                      child: Text(
                                        homework.isOverdue
                                            ? 'Overdue'
                                            : homework.isDueToday
                                            ? 'Due Today'
                                            : 'Active',
                                        style: TextStyle(
                                          color: homework.isOverdue
                                              ? Colors.red
                                              : homework.isDueToday
                                              ? Colors.orange
                                              : Colors.green,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '${homework.classId} - ${homework.section} | ${homework.subject}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  homework.description,
                                  style: const TextStyle(fontSize: 14),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.calendar_today,
                                      size: 16,
                                      color: Colors.grey,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Assigned: ${_formatDate(homework.assignedDate)}',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Icon(
                                      Icons.event,
                                      size: 16,
                                      color: Colors.grey,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Due: ${_formatDate(homework.dueDate)}',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '${homework.submissionCount} submissions',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: Colors.blue,
                                      ),
                                    ),
                                    Row(
                                      children: [
                                        TextButton(
                                          onPressed: () =>
                                              _viewHomeworkDetails(homework),
                                          child: const Text('View'),
                                        ),
                                        TextButton(
                                          onPressed: () =>
                                              _deleteHomework(homework),
                                          child: const Text('Delete'),
                                        ),
                                      ],
                                    ),
                                  ],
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
        onPressed: _assignHomework,
        child: const Icon(Icons.add),
      ),
    );
  }

  // Helper method to format date
  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
