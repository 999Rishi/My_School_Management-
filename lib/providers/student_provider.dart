import 'package:flutter/foundation.dart';
import '../models/student.dart';
import '../services/student_service.dart';

class StudentProvider with ChangeNotifier {
  final StudentService _studentService = StudentService();
  List<Student> _students = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Student> get students => _students;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Load all students
  Future<void> loadStudents() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Get students from service (will use mock data)
      _studentService.getStudents().listen((studentList) {
        _students = studentList;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      });
    } catch (e) {
      // If there's any error, use dummy data
      print('Error loading students: $e');
      _students = _getDummyStudents();
      _isLoading = false;
      _errorMessage = 'Failed to load students. Using demo data.';
      notifyListeners();
    }
  }

  // Add a new student
  Future<bool> addStudent(Student student) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      String? id = await _studentService.addStudent(student);
      _isLoading = false;
      notifyListeners();

      // Refresh the student list after adding
      if (id != null) {
        await loadStudents();
        // Also update the class to include this student
        await _syncStudentWithClass(student);
      }

      return id != null;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to add student.';
      notifyListeners();
      return false;
    }
  }

  // Update a student
  Future<bool> updateStudent(Student student) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      bool success = await _studentService.updateStudent(student);
      _isLoading = false;
      notifyListeners();

      // Refresh the student list after updating
      if (success) {
        await loadStudents();
        // Also update the class to sync this student
        await _syncStudentWithClass(student);
      }

      return success;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to update student.';
      notifyListeners();
      return false;
    }
  }

  // Delete a student
  Future<bool> deleteStudent(String id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Get the student before deleting to know which class to update
      Student? studentToDelete;
      try {
        studentToDelete = _students.firstWhere((student) => student.id == id);
      } catch (e) {
        // Student not found, continue with deletion
      }

      bool success = await _studentService.deleteStudent(id);
      _isLoading = false;
      notifyListeners();

      // Refresh the student list after deleting
      if (success) {
        await loadStudents();
        // Also remove the student from the class
        if (studentToDelete != null) {
          await _removeStudentFromClass(studentToDelete);
        }
      }

      return success;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to delete student.';
      notifyListeners();
      return false;
    }
  }

  // Get a student by ID
  Future<Student?> getStudentById(String id) async {
    try {
      return await _studentService.getStudentById(id);
    } catch (e) {
      // Return dummy student if there's an error
      try {
        return _students.firstWhere((student) => student.id == id);
      } catch (e) {
        return null;
      }
    }
  }

  // Add attendance record for a student
  Future<bool> addAttendanceRecord(
    String studentId,
    AttendanceRecord record,
  ) async {
    try {
      // Find the student
      final studentIndex = _students.indexWhere(
        (student) => student.id == studentId,
      );
      if (studentIndex == -1) return false;

      // Get the student
      final student = _students[studentIndex];

      // Create updated student with new attendance record
      final updatedStudent = student.copyWith(
        attendanceRecords: List.from(student.attendanceRecords)..add(record),
        updatedAt: DateTime.now(),
      );

      // Update in service
      final success = await _studentService.updateStudent(updatedStudent);

      if (success) {
        // Update in local list
        _students[studentIndex] = updatedStudent;
        notifyListeners();
      }

      return success;
    } catch (e) {
      print('Error adding attendance record: $e');
      return false;
    }
  }

  // Sync student with class - add student to class if not already there
  Future<void> _syncStudentWithClass(Student student) async {
    try {
      // This would typically be done through the context, but for now we'll handle it in the service layer
      // In a real implementation, we would use the ClassProvider to update the class
    } catch (e) {
      print('Error syncing student with class: $e');
    }
  }

  // Remove student from class when student is deleted
  Future<void> _removeStudentFromClass(Student student) async {
    try {
      // This would typically be done through the context, but for now we'll handle it in the service layer
      // In a real implementation, we would use the ClassProvider to update the class
    } catch (e) {
      print('Error removing student from class: $e');
    }
  }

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
        attendanceRecords: [
          AttendanceRecord(
            date: '15/11/2023',
            subject: 'Mathematics',
            status: 'present',
          ),
          AttendanceRecord(
            date: '14/11/2023',
            subject: 'Science',
            status: 'late',
          ),
          AttendanceRecord(
            date: '13/11/2023',
            subject: 'English',
            status: 'present',
          ),
          AttendanceRecord(
            date: '12/11/2023',
            subject: 'History',
            status: 'absent',
          ),
        ],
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
        attendanceRecords: [
          AttendanceRecord(
            date: '15/11/2023',
            subject: 'Mathematics',
            status: 'present',
          ),
          AttendanceRecord(
            date: '14/11/2023',
            subject: 'Science',
            status: 'present',
          ),
          AttendanceRecord(
            date: '13/11/2023',
            subject: 'English',
            status: 'late',
          ),
        ],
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
        attendanceRecords: [
          AttendanceRecord(
            date: '15/11/2023',
            subject: 'Mathematics',
            status: 'absent',
          ),
          AttendanceRecord(
            date: '14/11/2023',
            subject: 'Science',
            status: 'present',
          ),
          AttendanceRecord(
            date: '13/11/2023',
            subject: 'English',
            status: 'present',
          ),
        ],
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
        attendanceRecords: [
          AttendanceRecord(
            date: '15/11/2023',
            subject: 'Mathematics',
            status: 'late',
          ),
          AttendanceRecord(
            date: '14/11/2023',
            subject: 'Science',
            status: 'present',
          ),
          AttendanceRecord(
            date: '13/11/2023',
            subject: 'English',
            status: 'absent',
          ),
        ],
      ),
    ];
  }
}
