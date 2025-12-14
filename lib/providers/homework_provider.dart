import 'package:flutter/foundation.dart';
import '../models/homework.dart';
import '../services/homework_service.dart';

class HomeworkProvider with ChangeNotifier {
  final HomeworkService _homeworkService = HomeworkService();
  List<Homework> _homeworkList = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Homework> get homeworkList => _homeworkList;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Load all homework
  Future<void> loadHomework() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _homeworkService.getHomework().listen((homeworkList) {
        _homeworkList = homeworkList;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      });
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to load homework.';
      notifyListeners();
    }
  }

  // Load homework by class
  Future<void> loadHomeworkByClass(String classId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _homeworkService.getHomeworkByClass(classId).listen((homeworkList) {
        _homeworkList = homeworkList;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      });
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to load homework for class.';
      notifyListeners();
    }
  }

  // Load homework by class and section
  Future<void> loadHomeworkByClassAndSection(
    String classId,
    String section,
  ) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _homeworkService.getHomeworkByClassAndSection(classId, section).listen((
        homeworkList,
      ) {
        _homeworkList = homeworkList;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      });
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to load homework for class and section.';
      notifyListeners();
    }
  }

  // Load homework by subject
  Future<void> loadHomeworkBySubject(String subject) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _homeworkService.getHomeworkBySubject(subject).listen((homeworkList) {
        _homeworkList = homeworkList;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      });
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to load homework for subject.';
      notifyListeners();
    }
  }

  // Add new homework
  Future<bool> addHomework(Homework homework) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      String? id = await _homeworkService.addHomework(homework);
      _isLoading = false;
      notifyListeners();

      // Refresh the homework list after adding
      if (id != null) {
        await loadHomework();
      }

      return id != null;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to add homework.';
      notifyListeners();
      return false;
    }
  }

  // Update homework
  Future<bool> updateHomework(Homework homework) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      bool success = await _homeworkService.updateHomework(homework);
      _isLoading = false;
      notifyListeners();

      // Refresh the homework list after updating
      if (success) {
        await loadHomework();
      }

      return success;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to update homework.';
      notifyListeners();
      return false;
    }
  }

  // Delete homework
  Future<bool> deleteHomework(String id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      bool success = await _homeworkService.deleteHomework(id);
      if (success) {
        _homeworkList.removeWhere((homework) => homework.id == id);
      }
      _isLoading = false;
      notifyListeners();
      return success;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to delete homework.';
      notifyListeners();
      return false;
    }
  }

  // Get homework by ID
  Future<Homework?> getHomeworkById(String id) async {
    return await _homeworkService.getHomeworkById(id);
  }

  // Add submission to homework
  Future<bool> addSubmission(
    String homeworkId,
    HomeworkSubmission submission,
  ) async {
    try {
      bool success = await _homeworkService.addSubmission(
        homeworkId,
        submission,
      );
      if (success) {
        // Refresh the homework list to show updated submission count
        await loadHomework();
      }
      return success;
    } catch (e) {
      return false;
    }
  }

  // Update submission
  Future<bool> updateSubmission(
    String homeworkId,
    HomeworkSubmission submission,
  ) async {
    try {
      bool success = await _homeworkService.updateSubmission(
        homeworkId,
        submission,
      );
      if (success) {
        // Refresh the homework list to show updated submission
        await loadHomework();
      }
      return success;
    } catch (e) {
      return false;
    }
  }
}
