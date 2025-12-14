import '../models/settings.dart';

class SettingsService {
  // In a real implementation, these would fetch data from Firebase or other data sources
  // For now, we'll return mock data for demonstration purposes

  Future<SchoolSettings> getSchoolSettings() async {
    // Simulate API call delay
    await Future.delayed(const Duration(milliseconds: 500));

    // Return mock data
    return SchoolSettings(
      id: '1',
      schoolName: 'Greenwood High School',
      schoolAddress: '123 Education Street, Learning City',
      schoolPhone: '+1 (555) 123-4567',
      schoolEmail: 'info@greenwoodhigh.edu',
      schoolWebsite: 'https://www.greenwoodhigh.edu',
      schoolLogoUrl: 'https://example.com/logo.png',
      academicYear: '2023-2024',
      timezone: 'America/New_York',
      currency: 'USD',
      language: 'en',
      theme: 'light',
      enabledModules: [
        'student_management',
        'teacher_management',
        'class_management',
        'attendance',
        'timetable',
        'homework',
        'fees',
        'notifications',
        'messaging',
        'library',
        'transport',
        'calendar',
        'files',
      ],
      notificationSettings: {
        'email_notifications': true,
        'sms_notifications': true,
        'push_notifications': true,
        'notification_frequency': 'immediate',
      },
      attendanceSettings: {
        'auto_mark_absent': true,
        'late_arrival_time': '09:00',
        'half_day_time': '12:00',
      },
      feeSettings: {
        'due_date_reminder_days': 3,
        'late_fee_percentage': 2,
        'currency_symbol': '\$', // Escaped dollar sign
      },
      createdAt: DateTime.now().subtract(const Duration(days: 365)),
      updatedAt: DateTime.now(),
    );
  }

  Future<void> updateSchoolSettings(SchoolSettings settings) async {
    // Simulate API call delay
    await Future.delayed(const Duration(milliseconds: 500));

    // In a real implementation, this would update the settings in the database
    print('Updated school settings: \${settings.schoolName}');
  }

  Future<List<UserRole>> getUserRoles() async {
    // Simulate API call delay
    await Future.delayed(const Duration(milliseconds: 500));

    // Return mock data
    return [
      UserRole(
        id: 'admin',
        name: 'Administrator',
        description: 'Full access to all system features',
        permissions: [
          'manage_students',
          'manage_teachers',
          'manage_classes',
          'manage_attendance',
          'manage_timetable',
          'manage_homework',
          'manage_fees',
          'manage_notifications',
          'manage_messaging',
          'manage_library',
          'manage_transport',
          'manage_calendar',
          'manage_files',
          'manage_settings',
        ],
        createdAt: DateTime.now().subtract(const Duration(days: 365)),
        updatedAt: DateTime.now(),
      ),
      UserRole(
        id: 'teacher',
        name: 'Teacher',
        description: 'Access to teaching-related features',
        permissions: [
          'view_students',
          'manage_attendance',
          'manage_timetable',
          'manage_homework',
          'manage_messaging',
        ],
        createdAt: DateTime.now().subtract(const Duration(days: 365)),
        updatedAt: DateTime.now(),
      ),
      UserRole(
        id: 'student',
        name: 'Student',
        description: 'Access to student portal features',
        permissions: [
          'view_timetable',
          'view_homework',
          'view_fees',
          'use_messaging',
        ],
        createdAt: DateTime.now().subtract(const Duration(days: 365)),
        updatedAt: DateTime.now(),
      ),
      UserRole(
        id: 'parent',
        name: 'Parent',
        description: 'Access to parent portal features',
        permissions: [
          'view_child_attendance',
          'view_child_timetable',
          'view_child_homework',
          'view_child_fees',
          'receive_notifications',
          'use_messaging',
        ],
        createdAt: DateTime.now().subtract(const Duration(days: 365)),
        updatedAt: DateTime.now(),
      ),
    ];
  }

  Future<void> updateUserRole(UserRole role) async {
    // Simulate API call delay
    await Future.delayed(const Duration(milliseconds: 500));

    // In a real implementation, this would update the role in the database
    print('Updated user role: \${role.name}');
  }

  Future<List<AcademicYear>> getAcademicYears() async {
    // Simulate API call delay
    await Future.delayed(const Duration(milliseconds: 500));

    // Return mock data
    return [
      AcademicYear(
        id: '2023-2024',
        name: '2023-2024',
        startDate: DateTime(2023, 9, 1),
        endDate: DateTime(2024, 6, 30),
        isActive: true,
        createdAt: DateTime.now().subtract(const Duration(days: 30)),
        updatedAt: DateTime.now(),
      ),
      AcademicYear(
        id: '2022-2023',
        name: '2022-2023',
        startDate: DateTime(2022, 9, 1),
        endDate: DateTime(2023, 6, 30),
        isActive: false,
        createdAt: DateTime.now().subtract(const Duration(days: 365)),
        updatedAt: DateTime.now().subtract(const Duration(days: 30)),
      ),
    ];
  }

  Future<void> updateAcademicYear(AcademicYear academicYear) async {
    // Simulate API call delay
    await Future.delayed(const Duration(milliseconds: 500));

    // In a real implementation, this would update the academic year in the database
    print('Updated academic year: \${academicYear.name}');
  }

  Future<AcademicYear> createAcademicYear(AcademicYear academicYear) async {
    // Simulate API call delay
    await Future.delayed(const Duration(milliseconds: 500));

    // In a real implementation, this would create the academic year in the database
    print('Created academic year: \${academicYear.name}');
    return academicYear;
  }
}
