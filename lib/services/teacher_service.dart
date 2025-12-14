import '../models/teacher.dart';

class TeacherService {
  // In-memory list to maintain teacher data
  List<Teacher> _teachers = [];
  bool _initialized = false;

  // Initialize with dummy data if not already initialized
  void _initializeData() {
    if (!_initialized) {
      _teachers = _getDummyTeachers();
      _initialized = true;
    }
  }

  // Get all teachers
  Stream<List<Teacher>> getTeachers() {
    _initializeData();
    return Stream.value(List.from(_teachers));
  }

  // Get teachers by department
  Stream<List<Teacher>> getTeachersByDepartment(String department) {
    _initializeData();
    List<Teacher> filteredTeachers = _teachers
        .where((teacher) => teacher.department == department)
        .toList();
    return Stream.value(filteredTeachers);
  }

  // Get teacher by ID
  Future<Teacher?> getTeacherById(String id) async {
    _initializeData();
    try {
      return _teachers.firstWhere((teacher) => teacher.id == id);
    } catch (e) {
      return null;
    }
  }

  // Add new teacher
  Future<String?> addTeacher(Teacher teacher) async {
    _initializeData();
    try {
      // Generate a new ID if it's a mock ID or empty
      String id = teacher.id;
      if (id.startsWith('mock_') ||
          id.isEmpty ||
          id == DateTime.now().millisecondsSinceEpoch.toString()) {
        id = 'teacher_${DateTime.now().millisecondsSinceEpoch}';
      }

      // Create a new teacher with the proper ID
      final newTeacher = teacher.copyWith(
        id: id,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Add to the list
      _teachers.add(newTeacher);

      return id;
    } catch (e) {
      print('Error adding teacher: $e');
      return null;
    }
  }

  // Update teacher
  Future<bool> updateTeacher(Teacher teacher) async {
    _initializeData();
    try {
      final index = _teachers.indexWhere((t) => t.id == teacher.id);
      if (index != -1) {
        // Update the teacher with current timestamp
        final updatedTeacher = teacher.copyWith(updatedAt: DateTime.now());
        _teachers[index] = updatedTeacher;
        return true;
      }
      return false;
    } catch (e) {
      print('Error updating teacher: $e');
      return false;
    }
  }

  // Delete teacher
  Future<bool> deleteTeacher(String id) async {
    _initializeData();
    try {
      _teachers.removeWhere((teacher) => teacher.id == id);
      return true;
    } catch (e) {
      print('Error deleting teacher: $e');
      return false;
    }
  }

  // Helper method to generate dummy teachers for demo mode
  List<Teacher> _getDummyTeachers() {
    return [
      Teacher(
        id: '1',
        name: 'Dr. Sarah Johnson',
        email: 'sarah.johnson@school.edu',
        phone: '123-456-7890',
        photoUrl: '',
        dateOfBirth: DateTime(1980, 5, 15),
        address: '123 Main St, City',
        qualification: 'PhD Mathematics',
        department: 'Mathematics',
        subjects: ['Algebra', 'Calculus', 'Geometry'],
        assignedClasses: [
          {'class': 'Class 9', 'section': 'A'},
          {'class': 'Class 10', 'section': 'B'},
        ],
        joiningDate: DateTime(2015, 8, 15),
        employeeId: 'EMP001',
        designation: 'Head of Department',
        salary: 75000.0,
        documents: [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      Teacher(
        id: '2',
        name: 'Mr. Michael Smith',
        email: 'michael.smith@school.edu',
        phone: '098-765-4321',
        photoUrl: '',
        dateOfBirth: DateTime(1985, 3, 22),
        address: '456 Oak Ave, Town',
        qualification: 'MSc Physics',
        department: 'Science',
        subjects: ['Physics', 'Chemistry'],
        assignedClasses: [
          {'class': 'Class 9', 'section': 'A'},
          {'class': 'Class 10', 'section': 'A'},
        ],
        joiningDate: DateTime(2017, 6, 10),
        employeeId: 'EMP002',
        designation: 'Senior Teacher',
        salary: 65000.0,
        documents: [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      Teacher(
        id: '3',
        name: 'Mrs. Emily Davis',
        email: 'emily.davis@school.edu',
        phone: '555-123-4567',
        photoUrl: '',
        dateOfBirth: DateTime(1978, 11, 8),
        address: '789 Pine Rd, Village',
        qualification: 'MA English Literature',
        department: 'English',
        subjects: ['English', 'Literature'],
        assignedClasses: [
          {'class': 'Class 9', 'section': 'B'},
          {'class': 'Class 10', 'section': 'B'},
        ],
        joiningDate: DateTime(2012, 9, 1),
        employeeId: 'EMP003',
        designation: 'Senior Teacher',
        salary: 70000.0,
        documents: [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    ];
  }
}
