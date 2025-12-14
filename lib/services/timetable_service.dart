import '../models/timetable.dart';

class TimetableService {
  // In-memory list to maintain timetable data
  List<Timetable> _timetables = [];
  bool _initialized = false;

  // Initialize with dummy data if not already initialized
  void _initializeData() {
    if (!_initialized) {
      _timetables = _getDummyTimetables();
      _initialized = true;
    }
  }

  // Get all timetables
  Stream<List<Timetable>> getTimetables() {
    _initializeData();
    return Stream.value(List.from(_timetables));
  }

  // Get timetable by ID
  Future<Timetable?> getTimetableById(String id) async {
    _initializeData();
    try {
      return _timetables.firstWhere((timetable) => timetable.id == id);
    } catch (e) {
      return null;
    }
  }

  // Add new timetable
  Future<String?> addTimetable(Timetable timetable) async {
    _initializeData();
    try {
      // Generate a new ID if it's a mock ID or empty
      String id = timetable.id;
      if (id.startsWith('mock_') || id.isEmpty) {
        id = 'timetable_${DateTime.now().millisecondsSinceEpoch}';
      }

      // Create a new timetable with the proper ID
      final newTimetable = timetable.copyWith(
        id: id,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Add to the list
      _timetables.add(newTimetable);

      return id;
    } catch (e) {
      print('Error adding timetable: $e');
      return null;
    }
  }

  // Update timetable
  Future<bool> updateTimetable(Timetable timetable) async {
    _initializeData();
    try {
      final index = _timetables.indexWhere((t) => t.id == timetable.id);
      if (index != -1) {
        // Update the timetable with current timestamp
        final updatedTimetable = timetable.copyWith(updatedAt: DateTime.now());
        _timetables[index] = updatedTimetable;
        return true;
      }
      return false;
    } catch (e) {
      print('Error updating timetable: $e');
      return false;
    }
  }

  // Delete timetable
  Future<bool> deleteTimetable(String id) async {
    _initializeData();
    try {
      _timetables.removeWhere((timetable) => timetable.id == id);
      return true;
    } catch (e) {
      print('Error deleting timetable: $e');
      return false;
    }
  }

  // Helper method to generate dummy timetables for demo mode
  List<Timetable> _getDummyTimetables() {
    return [
      Timetable(
        id: '1',
        classId: '1',
        section: 'A',
        schedule: {
          'monday': [
            TimetableEntry(
              timeRange: '09:00 AM - 10:00 AM',
              subject: 'Mathematics',
              roomNumber: '101',
              teacherId: '1',
            ),
            TimetableEntry(
              timeRange: '10:00 AM - 11:00 AM',
              subject: 'English',
              roomNumber: '102',
              teacherId: '2',
            ),
          ],
          'tuesday': [
            TimetableEntry(
              timeRange: '09:00 AM - 10:00 AM',
              subject: 'Science',
              roomNumber: '103',
              teacherId: '3',
            ),
          ],
        },
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      Timetable(
        id: '2',
        classId: '2',
        section: 'B',
        schedule: {
          'monday': [
            TimetableEntry(
              timeRange: '09:00 AM - 10:00 AM',
              subject: 'Social Studies',
              roomNumber: '104',
              teacherId: '4',
            ),
          ],
        },
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    ];
  }
}
