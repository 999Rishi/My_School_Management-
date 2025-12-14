import '../models/homework.dart';

class HomeworkService {
  // In-memory list to maintain homework data
  List<Homework> _homeworkList = [];
  bool _initialized = false;

  // Initialize with dummy data if not already initialized
  void _initializeData() {
    if (!_initialized) {
      _homeworkList = _getDummyHomework();
      _initialized = true;
    }
  }

  // Get all homework
  Stream<List<Homework>> getHomework() {
    _initializeData();
    return Stream.value(List.from(_homeworkList));
  }

  // Get homework by class ID
  Stream<List<Homework>> getHomeworkByClass(String classId) {
    _initializeData();
    List<Homework> filteredHomework = _homeworkList
        .where((homework) => homework.classId == classId)
        .toList();
    return Stream.value(filteredHomework);
  }

  // Get homework by class ID and section
  Stream<List<Homework>> getHomeworkByClassAndSection(
    String classId,
    String section,
  ) {
    _initializeData();
    List<Homework> filteredHomework = _homeworkList
        .where(
          (homework) =>
              homework.classId == classId && homework.section == section,
        )
        .toList();
    return Stream.value(filteredHomework);
  }

  // Get homework by subject
  Stream<List<Homework>> getHomeworkBySubject(String subject) {
    _initializeData();
    List<Homework> filteredHomework = _homeworkList
        .where((homework) => homework.subject == subject)
        .toList();
    return Stream.value(filteredHomework);
  }

  // Get homework by teacher ID
  Stream<List<Homework>> getHomeworkByTeacher(String teacherId) {
    _initializeData();
    List<Homework> filteredHomework = _homeworkList
        .where((homework) => homework.teacherId == teacherId)
        .toList();
    return Stream.value(filteredHomework);
  }

  // Get homework by ID
  Future<Homework?> getHomeworkById(String id) async {
    _initializeData();
    try {
      return _homeworkList.firstWhere((homework) => homework.id == id);
    } catch (e) {
      return null;
    }
  }

  // Add new homework
  Future<String?> addHomework(Homework homework) async {
    _initializeData();
    try {
      // Generate a new ID if it's empty
      String id = homework.id;
      if (id.isEmpty) {
        id = 'homework_${DateTime.now().millisecondsSinceEpoch}';
      }

      // Create a new homework with the proper ID
      final newHomework = homework.copyWith(id: id);

      // Add to the list
      _homeworkList.add(newHomework);

      return id;
    } catch (e) {
      print('Error adding homework: $e');
      return null;
    }
  }

  // Update homework
  Future<bool> updateHomework(Homework homework) async {
    _initializeData();
    try {
      final index = _homeworkList.indexWhere((h) => h.id == homework.id);
      if (index != -1) {
        _homeworkList[index] = homework;
        return true;
      }
      return false;
    } catch (e) {
      print('Error updating homework: $e');
      return false;
    }
  }

  // Delete homework
  Future<bool> deleteHomework(String id) async {
    _initializeData();
    try {
      _homeworkList.removeWhere((homework) => homework.id == id);
      return true;
    } catch (e) {
      print('Error deleting homework: $e');
      return false;
    }
  }

  // Add submission to homework
  Future<bool> addSubmission(
    String homeworkId,
    HomeworkSubmission submission,
  ) async {
    _initializeData();
    try {
      final homeworkIndex = _homeworkList.indexWhere((h) => h.id == homeworkId);
      if (homeworkIndex != -1) {
        final homework = _homeworkList[homeworkIndex];

        // Add the new submission
        List<HomeworkSubmission> updatedSubmissions =
            List<HomeworkSubmission>.from(homework.submissions);
        updatedSubmissions.add(submission);

        // Update submission count
        int newSubmissionCount = homework.submissionCount + 1;

        // Update the homework document
        Homework updatedHomework = homework.copyWith(
          submissions: updatedSubmissions,
          submissionCount: newSubmissionCount,
          updatedAt: DateTime.now(),
        );

        _homeworkList[homeworkIndex] = updatedHomework;
        return true;
      }
      return false;
    } catch (e) {
      print('Error adding submission: $e');
      return false;
    }
  }

  // Update submission
  Future<bool> updateSubmission(
    String homeworkId,
    HomeworkSubmission submission,
  ) async {
    _initializeData();
    try {
      final homeworkIndex = _homeworkList.indexWhere((h) => h.id == homeworkId);
      if (homeworkIndex != -1) {
        final homework = _homeworkList[homeworkIndex];

        // Find and update the submission
        final submissionIndex = homework.submissions.indexWhere(
          (s) => s.id == submission.id,
        );
        if (submissionIndex != -1) {
          List<HomeworkSubmission> updatedSubmissions =
              List<HomeworkSubmission>.from(homework.submissions);
          updatedSubmissions[submissionIndex] = submission;

          // Update the homework document
          Homework updatedHomework = homework.copyWith(
            submissions: updatedSubmissions,
            updatedAt: DateTime.now(),
          );

          _homeworkList[homeworkIndex] = updatedHomework;
          return true;
        }
      }
      return false;
    } catch (e) {
      print('Error updating submission: $e');
      return false;
    }
  }

  // Helper method to generate dummy homework for demo mode
  List<Homework> _getDummyHomework() {
    return [
      Homework(
        id: '1',
        title: 'Mathematics Chapter 5 Exercises',
        description:
            'Complete exercises 1-20 from Chapter 5 on Algebraic Expressions',
        classId: '1',
        section: 'A',
        subject: 'Mathematics',
        teacherId: '1',
        teacherName: 'Mr. Johnson',
        assignedDate: DateTime.now().subtract(Duration(days: 3)),
        dueDate: DateTime.now().add(Duration(days: 4)),
        attachments: [],
        submissionCount: 15,
        totalStudents: 25,
        submissions: [
          HomeworkSubmission(
            id: 'sub_1',
            homeworkId: '1',
            studentId: '1',
            studentName: 'John Doe',
            submissionDate: DateTime.now().subtract(Duration(days: 1)),
            submissionText: 'Completed all exercises. Please check my work.',
            attachments: [],
            status: 'submitted',
          ),
        ],
        createdAt: DateTime.now().subtract(Duration(days: 3)),
        updatedAt: DateTime.now().subtract(Duration(days: 1)),
      ),
      Homework(
        id: '2',
        title: 'Science Project on Ecosystems',
        description: 'Research and write a 500-word report on local ecosystems',
        classId: '2',
        section: 'B',
        subject: 'Science',
        teacherId: '2',
        teacherName: 'Ms. Smith',
        assignedDate: DateTime.now().subtract(Duration(days: 7)),
        dueDate: DateTime.now().subtract(Duration(days: 1)),
        attachments: [],
        submissionCount: 18,
        totalStudents: 22,
        submissions: [
          HomeworkSubmission(
            id: 'sub_2',
            homeworkId: '2',
            studentId: '2',
            studentName: 'Jane Smith',
            submissionDate: DateTime.now().subtract(Duration(days: 2)),
            submissionText:
                'Here is my report on local ecosystems in our area.',
            attachments: [],
            status: 'submitted',
          ),
        ],
        createdAt: DateTime.now().subtract(Duration(days: 7)),
        updatedAt: DateTime.now().subtract(Duration(days: 2)),
      ),
      Homework(
        id: '3',
        title: 'English Literature Essay',
        description:
            'Write a 1000-word essay on the themes in "To Kill a Mockingbird"',
        classId: '1',
        section: 'A',
        subject: 'English',
        teacherId: '3',
        teacherName: 'Mrs. Williams',
        assignedDate: DateTime.now().subtract(Duration(days: 10)),
        dueDate: DateTime.now().subtract(Duration(days: 3)),
        attachments: [],
        submissionCount: 12,
        totalStudents: 25,
        submissions: [],
        createdAt: DateTime.now().subtract(Duration(days: 10)),
        updatedAt: DateTime.now().subtract(Duration(days: 3)),
      ),
    ];
  }
}
