import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../models/settings.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);

    // Load initial data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final settingsProvider = Provider.of<SettingsProvider>(
        context,
        listen: false,
      );
      settingsProvider.loadSchoolSettings();
      settingsProvider.loadUserRoles();
      settingsProvider.loadAcademicYears();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'School Profile'),
            Tab(text: 'Academic Years'),
            Tab(text: 'User Roles'),
            Tab(text: 'Preferences'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildSchoolProfileTab(),
          _buildAcademicYearsTab(),
          _buildUserRolesTab(),
          _buildPreferencesTab(),
        ],
      ),
    );
  }

  Widget _buildSchoolProfileTab() {
    return Consumer<SettingsProvider>(
      builder: (context, settingsProvider, child) {
        if (settingsProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final schoolSettings = settingsProvider.schoolSettings;
        if (schoolSettings == null) {
          return const Center(child: Text('No school settings found'));
        }

        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'School Information',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: TextEditingController(
                    text: schoolSettings.schoolName,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'School Name',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) {
                    // Update school name
                  },
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: TextEditingController(
                    text: schoolSettings.schoolAddress,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'School Address',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                  onChanged: (value) {
                    // Update school address
                  },
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: TextEditingController(
                    text: schoolSettings.schoolPhone,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Phone Number',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) {
                    // Update phone number
                  },
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: TextEditingController(
                    text: schoolSettings.schoolEmail,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Email Address',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) {
                    // Update email address
                  },
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: TextEditingController(
                    text: schoolSettings.schoolWebsite,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Website',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) {
                    // Update website
                  },
                ),
                const SizedBox(height: 24),
                const Text(
                  'Academic Settings',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: TextEditingController(
                    text: schoolSettings.academicYear,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Current Academic Year',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) {
                    // Update academic year
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: schoolSettings.timezone,
                  decoration: const InputDecoration(
                    labelText: 'Timezone',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'America/New_York',
                      child: Text('Eastern Time'),
                    ),
                    DropdownMenuItem(
                      value: 'America/Chicago',
                      child: Text('Central Time'),
                    ),
                    DropdownMenuItem(
                      value: 'America/Denver',
                      child: Text('Mountain Time'),
                    ),
                    DropdownMenuItem(
                      value: 'America/Los_Angeles',
                      child: Text('Pacific Time'),
                    ),
                  ],
                  onChanged: (value) {
                    // Update timezone
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: schoolSettings.currency,
                  decoration: const InputDecoration(
                    labelText: 'Currency',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'USD',
                      child: Text('US Dollar (USD)'),
                    ),
                    DropdownMenuItem(value: 'EUR', child: Text('Euro (EUR)')),
                    DropdownMenuItem(
                      value: 'GBP',
                      child: Text('British Pound (GBP)'),
                    ),
                    DropdownMenuItem(
                      value: 'INR',
                      child: Text('Indian Rupee (INR)'),
                    ),
                  ],
                  onChanged: (value) {
                    // Update currency
                  },
                ),
                const SizedBox(height: 24),
                Center(
                  child: ElevatedButton(
                    onPressed: () {
                      // Save changes
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Settings saved successfully'),
                        ),
                      );
                    },
                    child: const Text('Save Changes'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAcademicYearsTab() {
    return Consumer<SettingsProvider>(
      builder: (context, settingsProvider, child) {
        if (settingsProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final academicYears = settingsProvider.academicYears;

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  const Text(
                    'Academic Years',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  ElevatedButton.icon(
                    onPressed: () => _showCreateAcademicYearDialog(),
                    icon: const Icon(Icons.add),
                    label: const Text('Add Year'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: academicYears.length,
                itemBuilder: (context, index) {
                  final academicYear = academicYears[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 16.0,
                      vertical: 8.0,
                    ),
                    child: ListTile(
                      title: Text(academicYear.name),
                      subtitle: Text(
                        '${academicYear.startDate.toString().substring(0, 10)} - ${academicYear.endDate.toString().substring(0, 10)}',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (academicYear.isActive)
                            const Chip(
                              label: Text('Active'),
                              backgroundColor: Colors.green,
                            ),
                          IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () =>
                                _showEditAcademicYearDialog(academicYear),
                          ),
                        ],
                      ),
                      onTap: () => _showAcademicYearDetails(academicYear),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildUserRolesTab() {
    return Consumer<SettingsProvider>(
      builder: (context, settingsProvider, child) {
        if (settingsProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final userRoles = settingsProvider.userRoles;

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  const Text(
                    'User Roles',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  ElevatedButton.icon(
                    onPressed: () => _showCreateUserRoleDialog(),
                    icon: const Icon(Icons.add),
                    label: const Text('Add Role'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: userRoles.length,
                itemBuilder: (context, index) {
                  final role = userRoles[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 16.0,
                      vertical: 8.0,
                    ),
                    child: ListTile(
                      title: Text(role.name),
                      subtitle: Text(role.description),
                      trailing: IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () => _showEditUserRoleDialog(role),
                      ),
                      onTap: () => _showUserRoleDetails(role),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildPreferencesTab() {
    return Consumer<SettingsProvider>(
      builder: (context, settingsProvider, child) {
        if (settingsProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final schoolSettings = settingsProvider.schoolSettings;
        if (schoolSettings == null) {
          return const Center(child: Text('No school settings found'));
        }

        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Application Preferences',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: schoolSettings.theme,
                  decoration: const InputDecoration(
                    labelText: 'Theme',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'light', child: Text('Light')),
                    DropdownMenuItem(value: 'dark', child: Text('Dark')),
                    DropdownMenuItem(
                      value: 'system',
                      child: Text('System Default'),
                    ),
                  ],
                  onChanged: (value) {
                    // Update theme
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: schoolSettings.language,
                  decoration: const InputDecoration(
                    labelText: 'Language',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'en', child: Text('English')),
                    DropdownMenuItem(value: 'es', child: Text('Spanish')),
                    DropdownMenuItem(value: 'fr', child: Text('French')),
                    DropdownMenuItem(value: 'de', child: Text('German')),
                  ],
                  onChanged: (value) {
                    // Update language
                  },
                ),
                const SizedBox(height: 24),
                const Text(
                  'Notification Settings',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  title: const Text('Email Notifications'),
                  value:
                      schoolSettings
                          .notificationSettings['email_notifications'] ??
                      true,
                  onChanged: (value) {
                    // Update email notifications
                  },
                ),
                SwitchListTile(
                  title: const Text('SMS Notifications'),
                  value:
                      schoolSettings
                          .notificationSettings['sms_notifications'] ??
                      true,
                  onChanged: (value) {
                    // Update SMS notifications
                  },
                ),
                SwitchListTile(
                  title: const Text('Push Notifications'),
                  value:
                      schoolSettings
                          .notificationSettings['push_notifications'] ??
                      true,
                  onChanged: (value) {
                    // Update push notifications
                  },
                ),
                const SizedBox(height: 24),
                const Text(
                  'Module Management',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                const Text('Enabled Modules:'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8.0,
                  children: [
                    FilterChip(
                      label: const Text('Student Management'),
                      selected: schoolSettings.enabledModules.contains(
                        'student_management',
                      ),
                      onSelected: (selected) {
                        // Update module selection
                      },
                    ),
                    FilterChip(
                      label: const Text('Teacher Management'),
                      selected: schoolSettings.enabledModules.contains(
                        'teacher_management',
                      ),
                      onSelected: (selected) {
                        // Update module selection
                      },
                    ),
                    FilterChip(
                      label: const Text('Class Management'),
                      selected: schoolSettings.enabledModules.contains(
                        'class_management',
                      ),
                      onSelected: (selected) {
                        // Update module selection
                      },
                    ),
                    FilterChip(
                      label: const Text('Attendance'),
                      selected: schoolSettings.enabledModules.contains(
                        'attendance',
                      ),
                      onSelected: (selected) {
                        // Update module selection
                      },
                    ),
                    FilterChip(
                      label: const Text('Timetable'),
                      selected: schoolSettings.enabledModules.contains(
                        'timetable',
                      ),
                      onSelected: (selected) {
                        // Update module selection
                      },
                    ),
                    FilterChip(
                      label: const Text('Homework'),
                      selected: schoolSettings.enabledModules.contains(
                        'homework',
                      ),
                      onSelected: (selected) {
                        // Update module selection
                      },
                    ),
                    FilterChip(
                      label: const Text('Exams'),
                      selected: schoolSettings.enabledModules.contains('exams'),
                      onSelected: (selected) {
                        // Update module selection
                      },
                    ),
                    FilterChip(
                      label: const Text('Fees'),
                      selected: schoolSettings.enabledModules.contains('fees'),
                      onSelected: (selected) {
                        // Update module selection
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Center(
                  child: ElevatedButton(
                    onPressed: () {
                      // Save changes
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Preferences saved successfully'),
                        ),
                      );
                    },
                    child: const Text('Save Preferences'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showCreateAcademicYearDialog([AcademicYear? academicYear]) {
    final isEditing = academicYear != null;
    final nameController = TextEditingController(
      text: academicYear?.name ?? '',
    );
    DateTime startDate = academicYear?.startDate ?? DateTime.now();
    DateTime endDate =
        academicYear?.endDate ?? DateTime.now().add(const Duration(days: 365));
    bool isActive = academicYear?.isActive ?? false;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text(
                isEditing ? 'Edit Academic Year' : 'Create Academic Year',
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Academic Year Name',
                      ),
                    ),
                    const SizedBox(height: 16),
                    ListTile(
                      title: const Text('Start Date'),
                      subtitle: Text(startDate.toString().substring(0, 10)),
                      trailing: const Icon(Icons.calendar_today),
                      onTap: () async {
                        DateTime? pickedDate = await showDatePicker(
                          context: context,
                          initialDate: startDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2030),
                        );
                        if (pickedDate != null) {
                          setState(() {
                            startDate = pickedDate;
                          });
                        }
                      },
                    ),
                    ListTile(
                      title: const Text('End Date'),
                      subtitle: Text(endDate.toString().substring(0, 10)),
                      trailing: const Icon(Icons.calendar_today),
                      onTap: () async {
                        DateTime? pickedDate = await showDatePicker(
                          context: context,
                          initialDate: endDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2030),
                        );
                        if (pickedDate != null) {
                          setState(() {
                            endDate = pickedDate;
                          });
                        }
                      },
                    ),
                    SwitchListTile(
                      title: const Text('Active'),
                      value: isActive,
                      onChanged: (value) {
                        setState(() {
                          isActive = value;
                        });
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (isEditing) {
                      _updateAcademicYear(
                        academicYear,
                        nameController.text,
                        startDate,
                        endDate,
                        isActive,
                      );
                    } else {
                      _createAcademicYear(
                        nameController.text,
                        startDate,
                        endDate,
                        isActive,
                      );
                    }
                    Navigator.of(context).pop();
                  },
                  child: Text(isEditing ? 'Update' : 'Create'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showEditAcademicYearDialog(AcademicYear academicYear) {
    _showCreateAcademicYearDialog(academicYear);
  }

  void _createAcademicYear(
    String name,
    DateTime startDate,
    DateTime endDate,
    bool isActive,
  ) {
    final settingsProvider = Provider.of<SettingsProvider>(
      context,
      listen: false,
    );
    final newAcademicYear = AcademicYear(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      startDate: startDate,
      endDate: endDate,
      isActive: isActive,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    settingsProvider.createAcademicYear(newAcademicYear);
  }

  void _updateAcademicYear(
    AcademicYear academicYear,
    String name,
    DateTime startDate,
    DateTime endDate,
    bool isActive,
  ) {
    final settingsProvider = Provider.of<SettingsProvider>(
      context,
      listen: false,
    );
    final updatedAcademicYear = academicYear.copyWith(
      name: name,
      startDate: startDate,
      endDate: endDate,
      isActive: isActive,
      updatedAt: DateTime.now(),
    );
    settingsProvider.updateAcademicYear(updatedAcademicYear);
  }

  void _showAcademicYearDetails(AcademicYear academicYear) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(academicYear.name),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Start Date: ${academicYear.startDate.toString().substring(0, 10)}',
              ),
              Text(
                'End Date: ${academicYear.endDate.toString().substring(0, 10)}',
              ),
              Text('Status: ${academicYear.isActive ? 'Active' : 'Inactive'}'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  void _showCreateUserRoleDialog([UserRole? role]) {
    final isEditing = role != null;
    final nameController = TextEditingController(text: role?.name ?? '');
    final descriptionController = TextEditingController(
      text: role?.description ?? '',
    );

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(isEditing ? 'Edit User Role' : 'Create User Role'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Role Name'),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(labelText: 'Description'),
                  maxLines: 3,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (isEditing) {
                  _updateUserRole(
                    role,
                    nameController.text,
                    descriptionController.text,
                  );
                } else {
                  _createUserRole(
                    nameController.text,
                    descriptionController.text,
                  );
                }
                Navigator.of(context).pop();
              },
              child: Text(isEditing ? 'Update' : 'Create'),
            ),
          ],
        );
      },
    );
  }

  void _showEditUserRoleDialog(UserRole role) {
    _showCreateUserRoleDialog(role);
  }

  void _createUserRole(String name, String description) {
    final settingsProvider = Provider.of<SettingsProvider>(
      context,
      listen: false,
    );
    final newUserRole = UserRole(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      description: description,
      permissions: [],
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    settingsProvider.updateUserRole(newUserRole);
  }

  void _updateUserRole(UserRole role, String name, String description) {
    final settingsProvider = Provider.of<SettingsProvider>(
      context,
      listen: false,
    );
    final updatedRole = role.copyWith(
      name: name,
      description: description,
      updatedAt: DateTime.now(),
    );
    settingsProvider.updateUserRole(updatedRole);
  }

  void _showUserRoleDetails(UserRole role) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(role.name),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(role.description),
              const SizedBox(height: 16),
              const Text(
                'Permissions:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 200,
                child: ListView.builder(
                  itemCount: role.permissions.length,
                  itemBuilder: (context, index) {
                    return ListTile(title: Text(role.permissions[index]));
                  },
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }
}
