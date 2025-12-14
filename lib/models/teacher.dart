class Teacher {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String photoUrl;
  final DateTime dateOfBirth;
  final String address;
  final String qualification;
  final String department;
  final List<String> subjects; // Subjects taught by the teacher
  final List<Map<String, String>> assignedClasses; // Classes assigned to the teacher
  final DateTime joiningDate;
  final String employeeId;
  final String designation;
  final double salary;
  final List<String> documents;
  final DateTime createdAt;
  final DateTime updatedAt;

  Teacher({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.photoUrl,
    required this.dateOfBirth,
    required this.address,
    required this.qualification,
    required this.department,
    required this.subjects,
    required this.assignedClasses,
    required this.joiningDate,
    required this.employeeId,
    required this.designation,
    required this.salary,
    required this.documents,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'photoUrl': photoUrl,
      'dateOfBirth': dateOfBirth.toIso8601String(),
      'address': address,
      'qualification': qualification,
      'department': department,
      'subjects': subjects,
      'assignedClasses': assignedClasses,
      'joiningDate': joiningDate.toIso8601String(),
      'employeeId': employeeId,
      'designation': designation,
      'salary': salary,
      'documents': documents,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Teacher.fromJson(Map<String, dynamic> json) {
    return Teacher(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
      photoUrl: json['photoUrl'] as String,
      dateOfBirth: DateTime.parse(json['dateOfBirth']),
      address: json['address'] as String,
      qualification: json['qualification'] as String,
      department: json['department'] as String,
      subjects: List<String>.from(json['subjects']),
      assignedClasses: List<Map<String, String>>.from(
          json['assignedClasses'].map((item) => Map<String, String>.from(item))),
      joiningDate: DateTime.parse(json['joiningDate']),
      employeeId: json['employeeId'] as String,
      designation: json['designation'] as String,
      salary: (json['salary'] as num).toDouble(),
      documents: List<String>.from(json['documents']),
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }
  
  // Copy with method for updating
  Teacher copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? photoUrl,
    DateTime? dateOfBirth,
    String? address,
    String? qualification,
    String? department,
    List<String>? subjects,
    List<Map<String, String>>? assignedClasses,
    DateTime? joiningDate,
    String? employeeId,
    String? designation,
    double? salary,
    List<String>? documents,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Teacher(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      photoUrl: photoUrl ?? this.photoUrl,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      address: address ?? this.address,
      qualification: qualification ?? this.qualification,
      department: department ?? this.department,
      subjects: subjects ?? this.subjects,
      assignedClasses: assignedClasses ?? this.assignedClasses,
      joiningDate: joiningDate ?? this.joiningDate,
      employeeId: employeeId ?? this.employeeId,
      designation: designation ?? this.designation,
      salary: salary ?? this.salary,
      documents: documents ?? this.documents,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}