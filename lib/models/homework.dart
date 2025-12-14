class Homework {
  final String id;
  final String title;
  final String description;
  final String classId; // Reference to ClassModel id
  final String section; // Section of the class
  final String subject;
  final String teacherId; // ID of the teacher who assigned the homework
  final String teacherName; // Name of the teacher who assigned the homework
  final DateTime assignedDate;
  final DateTime dueDate;
  final List<String> attachments; // URLs or file paths of attached files
  final int submissionCount; // Number of students who have submitted
  final int totalStudents; // Total number of students in the class
  final List<HomeworkSubmission> submissions; // List of submissions
  final DateTime createdAt;
  final DateTime updatedAt;

  Homework({
    required this.id,
    required this.title,
    required this.description,
    required this.classId,
    required this.section,
    required this.subject,
    required this.teacherId,
    required this.teacherName,
    required this.assignedDate,
    required this.dueDate,
    required this.attachments,
    required this.submissionCount,
    required this.totalStudents,
    required this.submissions,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'classId': classId,
      'section': section,
      'subject': subject,
      'teacherId': teacherId,
      'teacherName': teacherName,
      'assignedDate': assignedDate.toIso8601String(),
      'dueDate': dueDate.toIso8601String(),
      'attachments': attachments,
      'submissionCount': submissionCount,
      'totalStudents': totalStudents,
      'submissions': submissions
          .map((submission) => submission.toJson())
          .toList(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Homework.fromJson(Map<String, dynamic> json) {
    return Homework(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      classId: json['classId'] as String,
      section: json['section'] as String,
      subject: json['subject'] as String,
      teacherId: json['teacherId'] as String,
      teacherName: json['teacherName'] as String,
      assignedDate: DateTime.parse(json['assignedDate']),
      dueDate: DateTime.parse(json['dueDate']),
      attachments: List<String>.from(json['attachments']),
      submissionCount: json['submissionCount'] as int,
      totalStudents: json['totalStudents'] as int,
      submissions: (json['submissions'] as List)
          .map(
            (submission) => HomeworkSubmission.fromJson(
              Map<String, dynamic>.from(submission),
            ),
          )
          .toList(),
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Homework copyWith({
    String? id,
    String? title,
    String? description,
    String? classId,
    String? section,
    String? subject,
    String? teacherId,
    String? teacherName,
    DateTime? assignedDate,
    DateTime? dueDate,
    List<String>? attachments,
    int? submissionCount,
    int? totalStudents,
    List<HomeworkSubmission>? submissions,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Homework(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      classId: classId ?? this.classId,
      section: section ?? this.section,
      subject: subject ?? this.subject,
      teacherId: teacherId ?? this.teacherId,
      teacherName: teacherName ?? this.teacherName,
      assignedDate: assignedDate ?? this.assignedDate,
      dueDate: dueDate ?? this.dueDate,
      attachments: attachments ?? this.attachments,
      submissionCount: submissionCount ?? this.submissionCount,
      totalStudents: totalStudents ?? this.totalStudents,
      submissions: submissions ?? this.submissions,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Check if homework is overdue
  bool get isOverdue {
    return DateTime.now().isAfter(dueDate) && submissionCount < totalStudents;
  }

  // Check if homework is due today
  bool get isDueToday {
    final now = DateTime.now();
    return now.year == dueDate.year &&
        now.month == dueDate.month &&
        now.day == dueDate.day;
  }

  // Get formatted assigned date
  String get formattedAssignedDate {
    return '${assignedDate.day}/${assignedDate.month}/${assignedDate.year}';
  }

  // Get formatted due date
  String get formattedDueDate {
    return '${dueDate.day}/${dueDate.month}/${dueDate.year}';
  }

  // Get submission percentage
  double get submissionPercentage {
    if (totalStudents == 0) return 0.0;
    return (submissionCount / totalStudents) * 100;
  }
}

// Homework submission record
class HomeworkSubmission {
  final String id;
  final String homeworkId;
  final String studentId;
  final String studentName;
  final DateTime submissionDate;
  final String submissionText;
  final List<String> attachments; // URLs or file paths of submitted files
  final String status; // "submitted", "graded", "late"
  final String? grade; // Grade given by teacher
  final String? feedback; // Feedback from teacher

  HomeworkSubmission({
    required this.id,
    required this.homeworkId,
    required this.studentId,
    required this.studentName,
    required this.submissionDate,
    required this.submissionText,
    required this.attachments,
    required this.status,
    this.grade,
    this.feedback,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'homeworkId': homeworkId,
      'studentId': studentId,
      'studentName': studentName,
      'submissionDate': submissionDate.toIso8601String(),
      'submissionText': submissionText,
      'attachments': attachments,
      'status': status,
      'grade': grade,
      'feedback': feedback,
    };
  }

  factory HomeworkSubmission.fromJson(Map<String, dynamic> json) {
    return HomeworkSubmission(
      id: json['id'] as String,
      homeworkId: json['homeworkId'] as String,
      studentId: json['studentId'] as String,
      studentName: json['studentName'] as String,
      submissionDate: DateTime.parse(json['submissionDate']),
      submissionText: json['submissionText'] as String,
      attachments: List<String>.from(json['attachments']),
      status: json['status'] as String,
      grade: json['grade'] as String?,
      feedback: json['feedback'] as String?,
    );
  }

  HomeworkSubmission copyWith({
    String? id,
    String? homeworkId,
    String? studentId,
    String? studentName,
    DateTime? submissionDate,
    String? submissionText,
    List<String>? attachments,
    String? status,
    String? grade,
    String? feedback,
  }) {
    return HomeworkSubmission(
      id: id ?? this.id,
      homeworkId: homeworkId ?? this.homeworkId,
      studentId: studentId ?? this.studentId,
      studentName: studentName ?? this.studentName,
      submissionDate: submissionDate ?? this.submissionDate,
      submissionText: submissionText ?? this.submissionText,
      attachments: attachments ?? this.attachments,
      status: status ?? this.status,
      grade: grade ?? this.grade,
      feedback: feedback ?? this.feedback,
    );
  }

  // Check if submission is late
  bool get isLate {
    // This would need access to the homework's due date to determine if late
    // For now, we'll just check the status
    return status == 'late';
  }

  // Get formatted submission date
  String get formattedSubmissionDate {
    return '${submissionDate.day}/${submissionDate.month}/${submissionDate.year}';
  }
}
