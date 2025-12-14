class Student {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String className;
  final String section;
  final int rollNumber;
  final String photoUrl;
  final DateTime dateOfBirth;
  final String address;
  final String guardianName;
  final String guardianPhone;
  final String guardianEmail;
  final List<String> documents;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<AttendanceRecord> attendanceRecords; // New field for attendance

  Student({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.className,
    required this.section,
    required this.rollNumber,
    required this.photoUrl,
    required this.dateOfBirth,
    required this.address,
    required this.guardianName,
    required this.guardianPhone,
    required this.guardianEmail,
    required this.documents,
    required this.createdAt,
    required this.updatedAt,
    this.attendanceRecords = const [], // Default to empty list
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'className': className,
      'section': section,
      'rollNumber': rollNumber,
      'photoUrl': photoUrl,
      'dateOfBirth': dateOfBirth.toIso8601String(),
      'address': address,
      'guardianName': guardianName,
      'guardianPhone': guardianPhone,
      'guardianEmail': guardianEmail,
      'documents': documents,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'attendanceRecords': attendanceRecords
          .map((record) => record.toJson())
          .toList(),
    };
  }

  factory Student.fromJson(Map<String, dynamic> json) {
    List<AttendanceRecord> attendanceList = [];
    if (json['attendanceRecords'] != null) {
      attendanceList = (json['attendanceRecords'] as List)
          .map((item) => AttendanceRecord.fromJson(item))
          .toList();
    }

    return Student(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
      className: json['className'] as String,
      section: json['section'] as String,
      rollNumber: json['rollNumber'] as int,
      photoUrl: json['photoUrl'] as String,
      dateOfBirth: DateTime.parse(json['dateOfBirth']),
      address: json['address'] as String,
      guardianName: json['guardianName'] as String,
      guardianPhone: json['guardianPhone'] as String,
      guardianEmail: json['guardianEmail'] as String,
      documents: List<String>.from(json['documents']),
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      attendanceRecords: attendanceList,
    );
  }

  // Copy with method for updating
  Student copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? className,
    String? section,
    int? rollNumber,
    String? photoUrl,
    DateTime? dateOfBirth,
    String? address,
    String? guardianName,
    String? guardianPhone,
    String? guardianEmail,
    List<String>? documents,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<AttendanceRecord>? attendanceRecords,
  }) {
    return Student(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      className: className ?? this.className,
      section: section ?? this.section,
      rollNumber: rollNumber ?? this.rollNumber,
      photoUrl: photoUrl ?? this.photoUrl,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      address: address ?? this.address,
      guardianName: guardianName ?? this.guardianName,
      guardianPhone: guardianPhone ?? this.guardianPhone,
      guardianEmail: guardianEmail ?? this.guardianEmail,
      documents: documents ?? this.documents,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      attendanceRecords: attendanceRecords ?? this.attendanceRecords,
    );
  }
}

// Attendance record model
class AttendanceRecord {
  final String date;
  final String subject;
  final String status; // 'present', 'absent', 'late'

  AttendanceRecord({
    required this.date,
    required this.subject,
    required this.status,
  });

  Map<String, dynamic> toJson() {
    return {'date': date, 'subject': subject, 'status': status};
  }

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) {
    return AttendanceRecord(
      date: json['date'] as String,
      subject: json['subject'] as String,
      status: json['status'] as String,
    );
  }
}
