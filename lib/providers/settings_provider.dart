import 'package:flutter/foundation.dart';
import '../models/settings.dart';
import '../services/settings_service.dart';

class SettingsProvider with ChangeNotifier {
  final SettingsService _settingsService = SettingsService();
  SchoolSettings? _schoolSettings;
  List<UserRole> _userRoles = [];
  List<AcademicYear> _academicYears = [];
  bool _isLoading = false;

  SchoolSettings? get schoolSettings => _schoolSettings;
  List<UserRole> get userRoles => _userRoles;
  List<AcademicYear> get academicYears => _academicYears;
  bool get isLoading => _isLoading;

  Future<void> loadSchoolSettings() async {
    _isLoading = true;
    notifyListeners();

    try {
      _schoolSettings = await _settingsService.getSchoolSettings();
    } catch (e) {
      // Handle error appropriately in a real app
      print('Error loading school settings: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateSchoolSettings(SchoolSettings settings) async {
    try {
      await _settingsService.updateSchoolSettings(settings);
      _schoolSettings = settings;
      notifyListeners();
    } catch (e) {
      throw Exception('Failed to update school settings: $e');
    }
  }

  Future<void> loadUserRoles() async {
    _isLoading = true;
    notifyListeners();

    try {
      _userRoles = await _settingsService.getUserRoles();
    } catch (e) {
      // Handle error appropriately in a real app
      print('Error loading user roles: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateUserRole(UserRole role) async {
    try {
      await _settingsService.updateUserRole(role);
      int index = _userRoles.indexWhere((r) => r.id == role.id);
      if (index != -1) {
        _userRoles[index] = role;
        notifyListeners();
      }
    } catch (e) {
      throw Exception('Failed to update user role: $e');
    }
  }

  Future<void> loadAcademicYears() async {
    _isLoading = true;
    notifyListeners();

    try {
      _academicYears = await _settingsService.getAcademicYears();
    } catch (e) {
      // Handle error appropriately in a real app
      print('Error loading academic years: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateAcademicYear(AcademicYear academicYear) async {
    try {
      await _settingsService.updateAcademicYear(academicYear);
      int index = _academicYears.indexWhere((ay) => ay.id == academicYear.id);
      if (index != -1) {
        _academicYears[index] = academicYear;
        notifyListeners();
      }
    } catch (e) {
      throw Exception('Failed to update academic year: $e');
    }
  }

  Future<AcademicYear> createAcademicYear(AcademicYear academicYear) async {
    try {
      final newAcademicYear = await _settingsService.createAcademicYear(
        academicYear,
      );
      _academicYears.add(newAcademicYear);
      notifyListeners();
      return newAcademicYear;
    } catch (e) {
      throw Exception('Failed to create academic year: $e');
    }
  }

  // Get active academic year
  AcademicYear? getActiveAcademicYear() {
    try {
      return _academicYears.firstWhere((ay) => ay.isActive);
    } catch (e) {
      return null;
    }
  }

  // Get academic year by ID
  AcademicYear? getAcademicYearById(String id) {
    try {
      return _academicYears.firstWhere((ay) => ay.id == id);
    } catch (e) {
      return null;
    }
  }

  // Get user role by ID
  UserRole? getUserRoleById(String id) {
    try {
      return _userRoles.firstWhere((role) => role.id == id);
    } catch (e) {
      return null;
    }
  }
}
