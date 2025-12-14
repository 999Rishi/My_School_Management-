import 'package:flutter/foundation.dart';
import '../models/timetable.dart';
import '../services/timetable_service.dart';

class TimetableProvider with ChangeNotifier {
  final TimetableService _timetableService = TimetableService();
  List<Timetable> _timetables = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Timetable> get timetables => _timetables;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Load all timetables
  Future<void> loadTimetables() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _timetableService.getTimetables().listen((timetableList) {
        _timetables = timetableList;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      });
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to load timetables. Using demo data.';
      notifyListeners();
    }
  }

  // Add a new timetable
  Future<bool> addTimetable(Timetable timetable) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      String? id = await _timetableService.addTimetable(timetable);
      _isLoading = false;
      notifyListeners();

      // Refresh the timetable list after adding
      if (id != null) {
        await loadTimetables();
      }

      return id != null;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to add timetable.';
      notifyListeners();
      return false;
    }
  }

  // Update a timetable
  Future<bool> updateTimetable(Timetable timetable) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      bool success = await _timetableService.updateTimetable(timetable);
      _isLoading = false;
      notifyListeners();

      // Refresh the timetable list after updating
      if (success) {
        await loadTimetables();
      }

      return success;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to update timetable.';
      notifyListeners();
      return false;
    }
  }

  // Delete a timetable
  Future<bool> deleteTimetable(String id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      bool success = await _timetableService.deleteTimetable(id);
      _isLoading = false;
      notifyListeners();

      // Refresh the timetable list after deleting
      if (success) {
        await loadTimetables();
      }

      return success;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to delete timetable.';
      notifyListeners();
      return false;
    }
  }

  // Get a timetable by ID
  Future<Timetable?> getTimetableById(String id) async {
    try {
      return await _timetableService.getTimetableById(id);
    } catch (e) {
      return null;
    }
  }
}
