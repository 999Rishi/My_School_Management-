import '../models/student.dart';
// Removed class_model.dart import
// Removed class_service.dart import

class StudentService {
  // In-memory list to maintain student data
  List<Student> _students = [];
  bool _initialized = false;
  // Removed ClassService _classService = ClassService();

  // Initialize with dummy data if not already initialized
  void _initializeData() {
    if (!_initialized) {
      _students = _getDummyStudents();
      _initialized = true;
    }
  }

  // Get all students
  Stream<List<Student>> getStudents() {
    _initializeData();
    return Stream.value(List.from(_students));
  }

  // Get students by class
  Stream<List<Student>> getStudentsByClass(String className) {
    _initializeData();
    List<Student> filteredStudents = _students
        .where((student) => student.className == className)
        .toList();
    return Stream.value(filteredStudents);
  }

  // Get student by ID
  Future<Student?> getStudentById(String id) async {
    _initializeData();
    try {
      return _students.firstWhere((student) => student.id == id);
    } catch (e) {
      return null;
    }
  }

  // Add new student
  Future<String?> addStudent(Student student) async {
    _initializeData();
    try {
      // Generate a new ID if it's a mock ID or empty
      String id = student.id;
      if (id.startsWith('mock_') || id.isEmpty) {
        id = 'student_${DateTime.now().millisecondsSinceEpoch}';
      }

      // Create a new student with the proper ID
      final newStudent = student.copyWith(id: id);

      // Add to the list
      _students.add(newStudent);

      // Removed class synchronization

      return id;
    } catch (e) {
      print('Error adding student: $e');
      return null;
    }
  }

  // Update student
  Future<bool> updateStudent(Student student) async {
    _initializeData();
    try {
      final index = _students.indexWhere((s) => s.id == student.id);
      if (index != -1) {
        _students[index] = student;
        // Removed class synchronization
        return true;
      }
      return false;
    } catch (e) {
      print('Error updating student: $e');
      return false;
    }
  }

  // Delete student
  Future<bool> deleteStudent(String id) async {
    _initializeData();
    try {
      // Get student before deleting to know which class to update
      Student? studentToDelete;
      try {
        studentToDelete = _students.firstWhere((student) => student.id == id);
      } catch (e) {
        // Student not found
      }

      _students.removeWhere((student) => student.id == id);

      // Removed class removal

      return true;
    } catch (e) {
      print('Error deleting student: $e');
      return false;
    }
  }

  // Removed _syncStudentWithClass method
  // Removed _removeStudentFromClass method

  // Helper method to generate dummy students for demo mode
  List<Student> _getDummyStudents() {
    return [
      Student(
        id: '1',
        name: 'John Doe',
        email: 'john.doe@example.com',
        phone: '123-456-7890',
        className: 'Class 10',
        section: 'A',
        rollNumber: 1,
        photoUrl: '',
        dateOfBirth: DateTime(2005, 5, 15),
        address: '123 Main St, City',
        guardianName: 'Robert Doe',
        guardianPhone: '123-456-7891',
        guardianEmail: 'robert.doe@example.com',
        documents: [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      Student(
        id: '2',
        name: 'Jane Smith',
        email: 'jane.smith@example.com',
        phone: '098-765-4321',
        className: 'Class 9',
        section: 'B',
        rollNumber: 5,
        photoUrl: '',
        dateOfBirth: DateTime(2006, 8, 22),
        address: '456 Oak Ave, Town',
        guardianName: 'Michael Smith',
        guardianPhone: '098-765-4322',
        guardianEmail: 'michael.smith@example.com',
        documents: [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      Student(
        id: '3',
        name: 'Robert Johnson',
        email: 'robert.johnson@example.com',
        phone: '555-123-4567',
        className: 'Class 10',
        section: 'A',
        rollNumber: 10,
        photoUrl: '',
        dateOfBirth: DateTime(2005, 3, 10),
        address: '789 Pine Rd, Village',
        guardianName: 'Sarah Johnson',
        guardianPhone: '555-123-4568',
        guardianEmail: 'sarah.johnson@example.com',
        documents: [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      Student(
        id: '4',
        name: 'Emily Williams',
        email: 'emily.williams@example.com',
        phone: '444-987-6543',
        className: 'Class 9',
        section: 'B',
        rollNumber: 15,
        photoUrl: '',
        dateOfBirth: DateTime(2006, 12, 5),
        address: '321 Elm St, Borough',
        guardianName: 'David Williams',
        guardianPhone: '444-987-6544',
        guardianEmail: 'david.williams@example.com',
        documents: [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    ];
  }
}
