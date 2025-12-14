import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/timetable.dart';
import '../providers/timetable_provider.dart';

class TimetableManagementScreen extends StatefulWidget {
  const TimetableManagementScreen({super.key});

  @override
  State<TimetableManagementScreen> createState() =>
      _TimetableManagementScreenState();
}

class _TimetableManagementScreenState extends State<TimetableManagementScreen> {
  String _selectedClass = 'all';
  String _selectedSection = 'all';
  WeekDay _selectedDay = WeekDay.monday;

  @override
  void initState() {
    super.initState();
    // Load timetables when screen is opened
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final timetableProvider = Provider.of<TimetableProvider>(
        context,
        listen: false,
      );
      timetableProvider.loadTimetables();
    });
  }

  void _createTimetable() {
    // TODO: Implement create timetable functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Create timetable functionality to be implemented'),
      ),
    );
  }

  void _editTimetable(Timetable timetable) {
    // TODO: Implement edit timetable functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Edit timetable functionality to be implemented'),
      ),
    );
  }

  void _deleteTimetable(Timetable timetable) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Timetable'),
          content: Text(
            'Are you sure you want to delete the timetable for ${timetable.classId}-${timetable.section}?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                final timetableProvider = Provider.of<TimetableProvider>(
                  context,
                  listen: false,
                );
                bool success = await timetableProvider.deleteTimetable(
                  timetable.id,
                );
                if (success) {
                  if (mounted) {
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Timetable deleted successfully'),
                      ),
                    );
                  }
                } else {
                  if (mounted) {
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Failed to delete timetable'),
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

  void _refreshTimetables() {
    final timetableProvider = Provider.of<TimetableProvider>(
      context,
      listen: false,
    );
    timetableProvider.loadTimetables();
  }

  List<Timetable> _filterTimetables(List<Timetable> timetableList) {
    List<Timetable> filtered = timetableList;

    // Filter by class if not 'all'
    if (_selectedClass != 'all') {
      filtered = filtered
          .where((timetable) => timetable.classId == _selectedClass)
          .toList();
    }

    // Filter by section if not 'all'
    if (_selectedSection != 'all') {
      filtered = filtered
          .where((timetable) => timetable.section == _selectedSection)
          .toList();
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Timetable Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshTimetables,
          ),
        ],
      ),
      body: Consumer<TimetableProvider>(
        builder: (context, timetableProvider, child) {
          List<Timetable> filteredTimetables = _filterTimetables(
            timetableProvider.timetables,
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
                    // Day selector
                    SizedBox(
                      height: 50,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: WeekDay.values.map((day) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: ChoiceChip(
                              label: Text(day.displayName),
                              selected: _selectedDay == day,
                              onSelected: (selected) {
                                if (selected) {
                                  setState(() {
                                    _selectedDay = day;
                                  });
                                }
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
              // Timetable list
              if (timetableProvider.isLoading)
                const Expanded(
                  child: Center(child: CircularProgressIndicator()),
                )
              else
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      _refreshTimetables();
                    },
                    child: ListView.builder(
                      itemCount: filteredTimetables.length,
                      itemBuilder: (context, index) {
                        final timetable = filteredTimetables[index];
                        final dayEntries = timetable.getEntriesForDay(
                          _selectedDay,
                        );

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
                                    Text(
                                      '${timetable.classId} - ${timetable.section}',
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      _selectedDay.displayName,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                if (dayEntries.isEmpty)
                                  const Center(
                                    child: Text(
                                      'No classes scheduled for this day',
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontStyle: FontStyle.italic,
                                      ),
                                    ),
                                  )
                                else
                                  ListView.builder(
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    itemCount: dayEntries.length,
                                    itemBuilder: (context, entryIndex) {
                                      final entry = dayEntries[entryIndex];
                                      return Card(
                                        margin: const EdgeInsets.symmetric(
                                          vertical: 4.0,
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.all(12.0),
                                          child: Row(
                                            children: [
                                              Expanded(
                                                flex: 2,
                                                child: Text(
                                                  entry.timeRange,
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                              Expanded(
                                                flex: 3,
                                                child: Text(
                                                  entry.subject,
                                                  style: const TextStyle(
                                                    fontSize: 16,
                                                  ),
                                                ),
                                              ),
                                              Expanded(
                                                flex: 2,
                                                child: Text(
                                                  'Room ${entry.roomNumber}',
                                                  style: const TextStyle(
                                                    color: Colors.grey,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    TextButton(
                                      onPressed: () =>
                                          _editTimetable(timetable),
                                      child: const Text('Edit'),
                                    ),
                                    const SizedBox(width: 8),
                                    TextButton(
                                      onPressed: () =>
                                          _deleteTimetable(timetable),
                                      child: const Text('Delete'),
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
        onPressed: _createTimetable,
        child: const Icon(Icons.add),
      ),
    );
  }
}
