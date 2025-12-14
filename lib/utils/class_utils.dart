class ClassUtils {
  static List<Map<String, dynamic>> availableClasses = [
    {
      'name': 'Class 9',
      'sections': ['A', 'B'],
    },
    {
      'name': 'Class 10',
      'sections': ['A', 'B', 'C'],
    },
    {
      'name': 'Class 11',
      'sections': ['A', 'B'],
    },
    {
      'name': 'Class 12',
      'sections': ['A', 'B', 'C'],
    },
  ];

  static void addClass(String className) {
    // Check if class already exists
    bool classExists = availableClasses.any(
      (classData) => classData['name'] == className,
    );
    if (!classExists) {
      availableClasses.add({
        'name': className,
        'sections': ['A'], // Default section
      });
    }
  }

  static void addSection(String className, String sectionName) {
    for (var classData in availableClasses) {
      if (classData['name'] == className) {
        // Check if section already exists
        if (!classData['sections'].contains(sectionName)) {
          classData['sections'].add(sectionName);
        }
        break;
      }
    }
  }

  static void deleteClass(String className) {
    availableClasses.removeWhere((classData) => classData['name'] == className);
  }

  static void deleteSection(String className, String sectionName) {
    for (var classData in availableClasses) {
      if (classData['name'] == className) {
        classData['sections'].remove(sectionName);
        break;
      }
    }
  }

  static List<String> getSectionNames(String className) {
    try {
      final classData = availableClasses.firstWhere(
        (classItem) => classItem['name'] == className,
      );
      return List<String>.from(classData['sections']);
    } catch (e) {
      return ['A']; // Default to ['A'] if class not found
    }
  }
}
