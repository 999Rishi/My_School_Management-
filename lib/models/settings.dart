class SchoolSettings {
  final String id;
  final String schoolName;
  final String schoolAddress;
  final String schoolPhone;
  final String schoolEmail;
  final String schoolWebsite;
  final String schoolLogoUrl;
  final String academicYear;
  final String timezone;
  final String currency;
  final String language;
  final String theme; // light, dark, system
  final List<String> enabledModules;
  final Map<String, dynamic> notificationSettings;
  final Map<String, dynamic> attendanceSettings;
  final Map<String, dynamic> feeSettings;
  final DateTime createdAt;
  final DateTime updatedAt;

  SchoolSettings({
    required this.id,
    required this.schoolName,
    required this.schoolAddress,
    required this.schoolPhone,
    required this.schoolEmail,
    required this.schoolWebsite,
    required this.schoolLogoUrl,
    required this.academicYear,
    required this.timezone,
    required this.currency,
    required this.language,
    required this.theme,
    required this.enabledModules,
    required this.notificationSettings,
    required this.attendanceSettings,
    required this.feeSettings,
    required this.createdAt,
    required this.updatedAt,
  });

  factory SchoolSettings.fromMap(Map<String, dynamic> map, String id) {
    List<String> enabledModulesList = [];
    if (map['enabledModules'] != null) {
      enabledModulesList = List<String>.from(map['enabledModules']);
    }

    Map<String, dynamic> notificationSettingsMap = {};
    if (map['notificationSettings'] != null) {
      notificationSettingsMap = Map<String, dynamic>.from(
        map['notificationSettings'],
      );
    }

    Map<String, dynamic> attendanceSettingsMap = {};
    if (map['attendanceSettings'] != null) {
      attendanceSettingsMap = Map<String, dynamic>.from(
        map['attendanceSettings'],
      );
    }

    Map<String, dynamic> feeSettingsMap = {};
    if (map['feeSettings'] != null) {
      feeSettingsMap = Map<String, dynamic>.from(map['feeSettings']);
    }

    return SchoolSettings(
      id: id,
      schoolName: map['schoolName'] ?? '',
      schoolAddress: map['schoolAddress'] ?? '',
      schoolPhone: map['schoolPhone'] ?? '',
      schoolEmail: map['schoolEmail'] ?? '',
      schoolWebsite: map['schoolWebsite'] ?? '',
      schoolLogoUrl: map['schoolLogoUrl'] ?? '',
      academicYear: map['academicYear'] ?? '',
      timezone: map['timezone'] ?? 'UTC',
      currency: map['currency'] ?? 'USD',
      language: map['language'] ?? 'en',
      theme: map['theme'] ?? 'system',
      enabledModules: enabledModulesList,
      notificationSettings: notificationSettingsMap,
      attendanceSettings: attendanceSettingsMap,
      feeSettings: feeSettingsMap,
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: DateTime.parse(map['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'schoolName': schoolName,
      'schoolAddress': schoolAddress,
      'schoolPhone': schoolPhone,
      'schoolEmail': schoolEmail,
      'schoolWebsite': schoolWebsite,
      'schoolLogoUrl': schoolLogoUrl,
      'academicYear': academicYear,
      'timezone': timezone,
      'currency': currency,
      'language': language,
      'theme': theme,
      'enabledModules': enabledModules,
      'notificationSettings': notificationSettings,
      'attendanceSettings': attendanceSettings,
      'feeSettings': feeSettings,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  SchoolSettings copyWith({
    String? id,
    String? schoolName,
    String? schoolAddress,
    String? schoolPhone,
    String? schoolEmail,
    String? schoolWebsite,
    String? schoolLogoUrl,
    String? academicYear,
    String? timezone,
    String? currency,
    String? language,
    String? theme,
    List<String>? enabledModules,
    Map<String, dynamic>? notificationSettings,
    Map<String, dynamic>? attendanceSettings,
    Map<String, dynamic>? feeSettings,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return SchoolSettings(
      id: id ?? this.id,
      schoolName: schoolName ?? this.schoolName,
      schoolAddress: schoolAddress ?? this.schoolAddress,
      schoolPhone: schoolPhone ?? this.schoolPhone,
      schoolEmail: schoolEmail ?? this.schoolEmail,
      schoolWebsite: schoolWebsite ?? this.schoolWebsite,
      schoolLogoUrl: schoolLogoUrl ?? this.schoolLogoUrl,
      academicYear: academicYear ?? this.academicYear,
      timezone: timezone ?? this.timezone,
      currency: currency ?? this.currency,
      language: language ?? this.language,
      theme: theme ?? this.theme,
      enabledModules: enabledModules ?? this.enabledModules,
      notificationSettings: notificationSettings ?? this.notificationSettings,
      attendanceSettings: attendanceSettings ?? this.attendanceSettings,
      feeSettings: feeSettings ?? this.feeSettings,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class UserRole {
  final String id;
  final String name;
  final String description;
  final List<String> permissions;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserRole({
    required this.id,
    required this.name,
    required this.description,
    required this.permissions,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserRole.fromMap(Map<String, dynamic> map, String id) {
    List<String> permissionsList = [];
    if (map['permissions'] != null) {
      permissionsList = List<String>.from(map['permissions']);
    }

    return UserRole(
      id: id,
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      permissions: permissionsList,
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: DateTime.parse(map['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'permissions': permissions,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  UserRole copyWith({
    String? id,
    String? name,
    String? description,
    List<String>? permissions,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserRole(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      permissions: permissions ?? this.permissions,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class AcademicYear {
  final String id;
  final String name;
  final DateTime startDate;
  final DateTime endDate;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  AcademicYear({
    required this.id,
    required this.name,
    required this.startDate,
    required this.endDate,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  factory AcademicYear.fromMap(Map<String, dynamic> map, String id) {
    return AcademicYear(
      id: id,
      name: map['name'] ?? '',
      startDate: DateTime.parse(map['startDate']),
      endDate: DateTime.parse(map['endDate']),
      isActive: map['isActive'] ?? false,
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: DateTime.parse(map['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  AcademicYear copyWith({
    String? id,
    String? name,
    DateTime? startDate,
    DateTime? endDate,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AcademicYear(
      id: id ?? this.id,
      name: name ?? this.name,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
