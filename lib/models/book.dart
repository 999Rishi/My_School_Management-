class Book {
  final String id;
  final String title;
  final String author;
  final String isbn;
  final String genre;
  final String publisher;
  final DateTime publicationDate;
  final int totalCopies;
  final int availableCopies;
  final String coverImageUrl;
  final String location; // Shelf/location in library
  final String description;
  final List<String> tags;
  final DateTime createdAt;
  final DateTime updatedAt;

  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.isbn,
    required this.genre,
    required this.publisher,
    required this.publicationDate,
    required this.totalCopies,
    required this.availableCopies,
    required this.coverImageUrl,
    required this.location,
    required this.description,
    required this.tags,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'isbn': isbn,
      'genre': genre,
      'publisher': publisher,
      'publicationDate': publicationDate.toIso8601String(),
      'totalCopies': totalCopies,
      'availableCopies': availableCopies,
      'coverImageUrl': coverImageUrl,
      'location': location,
      'description': description,
      'tags': tags,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: json['id'] as String,
      title: json['title'] as String,
      author: json['author'] as String,
      isbn: json['isbn'] as String,
      genre: json['genre'] as String,
      publisher: json['publisher'] as String,
      publicationDate: DateTime.parse(json['publicationDate']),
      totalCopies: json['totalCopies'] as int,
      availableCopies: json['availableCopies'] as int,
      coverImageUrl: json['coverImageUrl'] as String,
      location: json['location'] as String,
      description: json['description'] as String,
      tags: List<String>.from(json['tags']),
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Book copyWith({
    String? id,
    String? title,
    String? author,
    String? isbn,
    String? genre,
    String? publisher,
    DateTime? publicationDate,
    int? totalCopies,
    int? availableCopies,
    String? coverImageUrl,
    String? location,
    String? description,
    List<String>? tags,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Book(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      isbn: isbn ?? this.isbn,
      genre: genre ?? this.genre,
      publisher: publisher ?? this.publisher,
      publicationDate: publicationDate ?? this.publicationDate,
      totalCopies: totalCopies ?? this.totalCopies,
      availableCopies: availableCopies ?? this.availableCopies,
      coverImageUrl: coverImageUrl ?? this.coverImageUrl,
      location: location ?? this.location,
      description: description ?? this.description,
      tags: tags ?? this.tags,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Get formatted publication date
  String get formattedPublicationDate {
    return '${publicationDate.day}/${publicationDate.month}/${publicationDate.year}';
  }

  // Check if book is available
  bool get isAvailable {
    return availableCopies > 0;
  }

  // Get availability color
  // Note: This is a helper method for UI, but we can't use Colors here since
  // this is a model file. The actual color should be determined in the widget.
  // This is just for demonstration purposes.
  String get availabilityStatus {
    if (availableCopies == 0) {
      return 'Not Available';
    } else if (availableCopies < totalCopies ~/ 2) {
      return 'Limited';
    } else {
      return 'Available';
    }
  }
}

// Book issue record
class BookIssue {
  final String id;
  final String bookId;
  final String studentId;
  final String studentName;
  final DateTime issueDate;
  final DateTime dueDate;
  final DateTime? returnDate;
  final String status; // "issued", "returned", "overdue"

  BookIssue({
    required this.id,
    required this.bookId,
    required this.studentId,
    required this.studentName,
    required this.issueDate,
    required this.dueDate,
    this.returnDate,
    required this.status,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'bookId': bookId,
      'studentId': studentId,
      'studentName': studentName,
      'issueDate': issueDate.toIso8601String(),
      'dueDate': dueDate.toIso8601String(),
      'returnDate': returnDate?.toIso8601String(),
      'status': status,
    };
  }

  factory BookIssue.fromJson(Map<String, dynamic> json) {
    return BookIssue(
      id: json['id'] as String,
      bookId: json['bookId'] as String,
      studentId: json['studentId'] as String,
      studentName: json['studentName'] as String,
      issueDate: DateTime.parse(json['issueDate']),
      dueDate: DateTime.parse(json['dueDate']),
      returnDate: json['returnDate'] != null
          ? DateTime.parse(json['returnDate'])
          : null,
      status: json['status'] as String,
    );
  }

  BookIssue copyWith({
    String? id,
    String? bookId,
    String? studentId,
    String? studentName,
    DateTime? issueDate,
    DateTime? dueDate,
    DateTime? returnDate,
    String? status,
  }) {
    return BookIssue(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      studentId: studentId ?? this.studentId,
      studentName: studentName ?? this.studentName,
      issueDate: issueDate ?? this.issueDate,
      dueDate: dueDate ?? this.dueDate,
      returnDate: returnDate ?? this.returnDate,
      status: status ?? this.status,
    );
  }

  // Check if book is overdue
  bool get isOverdue {
    return DateTime.now().isAfter(dueDate) && status != 'returned';
  }

  // Get formatted issue date
  String get formattedIssueDate {
    return '${issueDate.day}/${issueDate.month}/${issueDate.year}';
  }

  // Get formatted due date
  String get formattedDueDate {
    return '${dueDate.day}/${dueDate.month}/${dueDate.year}';
  }

  // Get formatted return date
  String? get formattedReturnDate {
    if (returnDate == null) return null;
    return '${returnDate!.day}/${returnDate!.month}/${returnDate!.year}';
  }
}
