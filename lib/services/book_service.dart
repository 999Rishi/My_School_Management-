import '../models/book.dart';

class BookService {
  // In-memory lists to maintain book and issue data
  List<Book> _books = [];
  List<BookIssue> _bookIssues = [];
  bool _initialized = false;

  // Initialize with dummy data if not already initialized
  void _initializeData() {
    if (!_initialized) {
      _books = _getDummyBooks();
      _bookIssues = _getDummyBookIssues();
      _initialized = true;
    }
  }

  // Get all books
  Stream<List<Book>> getBooks() {
    _initializeData();
    return Stream.value(List.from(_books));
  }

  // Search books by title or author
  Stream<List<Book>> searchBooks(String query) {
    _initializeData();
    if (query.isEmpty) {
      return getBooks();
    }

    final lowerQuery = query.toLowerCase();
    List<Book> filteredBooks = _books
        .where(
          (book) =>
              book.title.toLowerCase().contains(lowerQuery) ||
              book.author.toLowerCase().contains(lowerQuery),
        )
        .toList();
    return Stream.value(filteredBooks);
  }

  // Get book by ID
  Future<Book?> getBookById(String id) async {
    _initializeData();
    try {
      return _books.firstWhere((book) => book.id == id);
    } catch (e) {
      return null;
    }
  }

  // Add new book
  Future<String?> addBook(Book book) async {
    _initializeData();
    try {
      // Generate a new ID if it's empty
      String id = book.id;
      if (id.isEmpty) {
        id = 'book_${DateTime.now().millisecondsSinceEpoch}';
      }

      // Create a new book with the proper ID
      final newBook = book.copyWith(id: id);

      // Add to the list
      _books.add(newBook);

      return id;
    } catch (e) {
      print('Error adding book: $e');
      return null;
    }
  }

  // Update book
  Future<bool> updateBook(Book book) async {
    _initializeData();
    try {
      final index = _books.indexWhere((b) => b.id == book.id);
      if (index != -1) {
        _books[index] = book;
        return true;
      }
      return false;
    } catch (e) {
      print('Error updating book: $e');
      return false;
    }
  }

  // Delete book
  Future<bool> deleteBook(String id) async {
    _initializeData();
    try {
      _books.removeWhere((book) => book.id == id);
      return true;
    } catch (e) {
      print('Error deleting book: $e');
      return false;
    }
  }

  // Issue a book to a student
  Future<String?> issueBook(
    String bookId,
    String studentId,
    String studentName,
  ) async {
    _initializeData();
    try {
      final bookIndex = _books.indexWhere((b) => b.id == bookId);
      if (bookIndex != -1 && _books[bookIndex].availableCopies > 0) {
        // Update book availability
        final book = _books[bookIndex];
        final updatedBook = book.copyWith(
          availableCopies: book.availableCopies - 1,
          updatedAt: DateTime.now(),
        );
        _books[bookIndex] = updatedBook;

        // Create book issue record
        final issueId = 'issue_${DateTime.now().millisecondsSinceEpoch}';
        final issue = BookIssue(
          id: issueId,
          bookId: bookId,
          studentId: studentId,
          studentName: studentName,
          issueDate: DateTime.now(),
          dueDate: DateTime.now().add(
            Duration(days: 14),
          ), // 2 weeks loan period
          status: 'issued',
        );

        // Add to issues list
        _bookIssues.add(issue);

        return issueId;
      }
      return null;
    } catch (e) {
      print('Error issuing book: $e');
      return null;
    }
  }

  // Return a book
  Future<bool> returnBook(String issueId) async {
    _initializeData();
    try {
      final issueIndex = _bookIssues.indexWhere((issue) => issue.id == issueId);
      if (issueIndex != -1) {
        // Update issue record
        final issue = _bookIssues[issueIndex];
        final updatedIssue = issue.copyWith(
          returnDate: DateTime.now(),
          status: 'returned',
        );
        _bookIssues[issueIndex] = updatedIssue;

        // Update book availability
        final bookIndex = _books.indexWhere((b) => b.id == issue.bookId);
        if (bookIndex != -1) {
          final book = _books[bookIndex];
          final updatedBook = book.copyWith(
            availableCopies: book.availableCopies + 1,
            updatedAt: DateTime.now(),
          );
          _books[bookIndex] = updatedBook;
        }

        return true;
      }
      return false;
    } catch (e) {
      print('Error returning book: $e');
      return false;
    }
  }

  // Get all book issues
  Stream<List<BookIssue>> getBookIssues() {
    _initializeData();
    return Stream.value(List.from(_bookIssues));
  }

  // Get book issues by student ID
  Stream<List<BookIssue>> getBookIssuesByStudent(String studentId) {
    _initializeData();
    List<BookIssue> filteredIssues = _bookIssues
        .where((issue) => issue.studentId == studentId)
        .toList();
    return Stream.value(filteredIssues);
  }

  // Get book issues by book ID
  Stream<List<BookIssue>> getBookIssuesByBook(String bookId) {
    _initializeData();
    List<BookIssue> filteredIssues = _bookIssues
        .where((issue) => issue.bookId == bookId)
        .toList();
    return Stream.value(filteredIssues);
  }

  // Helper method to generate dummy books for demo mode
  List<Book> _getDummyBooks() {
    return [
      Book(
        id: '1',
        title: 'The Great Gatsby',
        author: 'F. Scott Fitzgerald',
        isbn: '978-0-7432-7356-5',
        genre: 'Fiction',
        publisher: 'Scribner',
        publicationDate: DateTime(1925, 4, 10),
        totalCopies: 5,
        availableCopies: 3,
        coverImageUrl: '',
        location: 'Shelf A-1',
        description: 'A classic American novel set in the summer of 1922...',
        tags: ['classic', 'american literature'],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      Book(
        id: '2',
        title: 'To Kill a Mockingbird',
        author: 'Harper Lee',
        isbn: '978-0-06-112008-4',
        genre: 'Fiction',
        publisher: 'J.B. Lippincott & Co.',
        publicationDate: DateTime(1960, 7, 11),
        totalCopies: 3,
        availableCopies: 1,
        coverImageUrl: '',
        location: 'Shelf B-2',
        description:
            'A gripping tale of racial injustice and childhood innocence...',
        tags: ['classic', 'drama'],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      Book(
        id: '3',
        title: '1984',
        author: 'George Orwell',
        isbn: '978-0-452-28423-4',
        genre: 'Science Fiction',
        publisher: 'Secker & Warburg',
        publicationDate: DateTime(1949, 6, 8),
        totalCopies: 4,
        availableCopies: 0,
        coverImageUrl: '',
        location: 'Shelf C-3',
        description: 'A dystopian social science fiction novel...',
        tags: ['dystopian', 'politics'],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    ];
  }

  // Helper method to generate dummy book issues for demo mode
  List<BookIssue> _getDummyBookIssues() {
    return [
      BookIssue(
        id: 'issue_1',
        bookId: '1',
        studentId: 'student_1',
        studentName: 'John Doe',
        issueDate: DateTime.now().subtract(Duration(days: 5)),
        dueDate: DateTime.now().add(Duration(days: 9)),
        status: 'issued',
      ),
      BookIssue(
        id: 'issue_2',
        bookId: '3',
        studentId: 'student_2',
        studentName: 'Jane Smith',
        issueDate: DateTime.now().subtract(Duration(days: 20)),
        dueDate: DateTime.now().subtract(Duration(days: 6)),
        status: 'overdue',
      ),
    ];
  }
}
