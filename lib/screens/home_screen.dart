import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/student_provider.dart';
import '../providers/teacher_provider.dart';
import 'student_management_screen.dart';
import 'teacher_management_screen.dart';
import 'class_management_screen.dart';
import 'attendance_management_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  static const List<Widget> _widgetOptions = <Widget>[
    _DashboardScreen(),
    StudentManagementScreen(),
    TeacherManagementScreen(),
    ClassManagementScreen(), // Add class management screen
    AttendanceManagementScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('School Management System'),
        centerTitle: true,
        actions: [],
      ),
      body: _widgetOptions.elementAt(_selectedIndex),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Students'),
          BottomNavigationBarItem(icon: Icon(Icons.school), label: 'Teachers'),
          BottomNavigationBarItem(
            icon: Icon(Icons.class_),
            label: 'Classes',
          ), // Add Classes item
          BottomNavigationBarItem(
            icon: Icon(Icons.check_circle),
            label: 'Attendance',
          ),
        ],
      ),
    );
  }
}

// Dashboard screen widget
class _DashboardScreen extends StatefulWidget {
  const _DashboardScreen();

  @override
  State<_DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<_DashboardScreen> {
  late StudentProvider _studentProvider;
  late TeacherProvider _teacherProvider;

  @override
  void initState() {
    super.initState();
    // Load data when dashboard is initialized
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    // Access providers and load data
    _studentProvider = Provider.of<StudentProvider>(context, listen: false);
    _teacherProvider = Provider.of<TeacherProvider>(context, listen: false);

    // Load data from all providers
    await _studentProvider.loadStudents();
    await _teacherProvider.loadTeachers();
  }

  @override
  Widget build(BuildContext context) {
    // Access providers to get real data
    final studentProvider = Provider.of<StudentProvider>(context);
    final teacherProvider = Provider.of<TeacherProvider>(context);

    // Calculate real data counts
    final studentCount = studentProvider.students.length;
    final teacherCount = teacherProvider.teachers.length;

    // Real data for dashboard
    final List<Map<String, dynamic>> dashboardItems = [
      {
        'title': 'Students',
        'count': studentCount,
        'icon': Icons.people,
        'color': Colors.blue,
        'subtitle': 'Total enrolled',
      },
      {
        'title': 'Teachers',
        'count': teacherCount,
        'icon': Icons.school,
        'color': Colors.green,
        'subtitle': 'Active staff',
      },
    ];

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Text(
              'Dashboard',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 20),
            // Dashboard stats grid with smaller cards
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount:
                        2, // Changed from 4 to 2 for better centering
                    crossAxisSpacing: 20,
                    mainAxisSpacing: 20,
                    childAspectRatio:
                        1.2, // Adjusted ratio for better appearance
                  ),
                  itemCount: dashboardItems.length,
                  itemBuilder: (context, index) {
                    return Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.1),
                            spreadRadius: 1,
                            blurRadius: 4, // Reduced shadow for a cleaner look
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0), // Reduced padding
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(
                                6,
                              ), // Reduced padding
                              decoration: BoxDecoration(
                                color: dashboardItems[index]['color']
                                    .withOpacity(0.1),
                                borderRadius: BorderRadius.circular(
                                  6,
                                ), // Smaller radius
                              ),
                              child: Icon(
                                dashboardItems[index]['icon'],
                                size: 20, // Smaller icon size
                                color: dashboardItems[index]['color'],
                              ),
                            ),
                            const SizedBox(height: 6), // Reduced spacing
                            Text(
                              dashboardItems[index]['count'].toString(),
                              style: TextStyle(
                                fontSize: 18, // Smaller font size
                                fontWeight: FontWeight.bold,
                                color: dashboardItems[index]['color'],
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              dashboardItems[index]['title'],
                              style: const TextStyle(
                                fontSize: 10, // Smaller font size
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),
                            Text(
                              dashboardItems[index]['subtitle'],
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 8, // Smaller font size
                                color: Colors.grey,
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
            const SizedBox(height: 25), // Reduced spacing
            const Center(
              child: Text(
                'Quick Actions',
                style: TextStyle(
                  fontSize: 20, // Smaller font size
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ),
            const SizedBox(height: 15), // Reduced spacing
            // Quick action buttons
            Wrap(
              spacing: 12, // Reduced spacing
              runSpacing: 12, // Reduced spacing
              children: [
                _buildQuickActionButton(
                  context,
                  'Student Management',
                  Icons.people,
                  Colors.blue,
                  () {
                    // Navigate to student management through bottom nav
                    final state = context
                        .findAncestorStateOfType<_HomeScreenState>();
                    state?._onItemTapped(1);
                  },
                ),
                _buildQuickActionButton(
                  context,
                  'Teacher Management',
                  Icons.school,
                  Colors.green,
                  () {
                    // Navigate to teacher management through bottom nav
                    final state = context
                        .findAncestorStateOfType<_HomeScreenState>();
                    state?._onItemTapped(2);
                  },
                ),
                _buildQuickActionButton(
                  context,
                  'Class Management',
                  Icons.class_,
                  Colors.orange,
                  () {
                    // Navigate to class management through bottom nav
                    final state = context
                        .findAncestorStateOfType<_HomeScreenState>();
                    state?._onItemTapped(3);
                  },
                ),
                _buildQuickActionButton(
                  context,
                  'Attendance',
                  Icons.check_circle,
                  Colors.purple,
                  () {
                    // Navigate to attendance management through bottom nav
                    final state = context
                        .findAncestorStateOfType<_HomeScreenState>();
                    state?._onItemTapped(4);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionButton(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return SizedBox(
      width: 120, // Reduced from 140 to make buttons smaller
      height: 80, // Reduced from 100 to make buttons smaller
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ), // Smaller radius
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(6), // Reduced padding
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6), // Smaller radius
                ),
                child: Icon(icon, size: 20, color: color), // Smaller icon
              ),
              const SizedBox(height: 4), // Reduced spacing
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 10, // Smaller font size
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Settings screen placeholder
class _SettingsScreen extends StatelessWidget {
  const _SettingsScreen();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'Settings Screen\n(To be implemented)',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 18),
      ),
    );
  }
}
