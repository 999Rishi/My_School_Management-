import 'package:flutter/foundation.dart';
import '../models/teacher.dart';
import '../services/teacher_service.dart';

class TeacherProvider with ChangeNotifier {
  final TeacherService _teacherService = TeacherService();
  List<Teacher> _teachers = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Teacher> get teachers => _teachers;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Load all teachers
  Future<void> loadTeachers() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _teacherService.getTeachers().listen((teacherList) {
        _teachers = teacherList;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      });
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to load teachers. Using demo data.';
      notifyListeners();
    }
  }

  // Add a new teacher
  Future<bool> addTeacher(Teacher teacher) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      String? id = await _teacherService.addTeacher(teacher);
      _isLoading = false;
      notifyListeners();

      // Refresh the teacher list after adding
      if (id != null) {
        await loadTeachers();
      }

      return id != null;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to add teacher.';
      notifyListeners();
      return false;
    }
  }

  // Update a teacher
  Future<bool> updateTeacher(Teacher teacher) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      bool success = await _teacherService.updateTeacher(teacher);
      _isLoading = false;
      notifyListeners();

      // Refresh the teacher list after updating
      if (success) {
        await loadTeachers();
      }

      return success;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to update teacher.';
      notifyListeners();
      return false;
    }
  }

  // Delete a teacher
  Future<bool> deleteTeacher(String id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      bool success = await _teacherService.deleteTeacher(id);
      _isLoading = false;
      notifyListeners();

      // Refresh the teacher list after deleting
      if (success) {
        await loadTeachers();
      }

      return success;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to delete teacher.';
      notifyListeners();
      return false;
    }
  }

  // Get a teacher by ID
  Future<Teacher?> getTeacherById(String id) async {
    try {
      return await _teacherService.getTeacherById(id);
    } catch (e) {
      return null;
    }
  }
}
