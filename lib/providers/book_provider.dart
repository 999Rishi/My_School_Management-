import 'package:flutter/foundation.dart';
import '../models/book.dart';
import '../services/book_service.dart';

class BookProvider with ChangeNotifier {
  final BookService _bookService = BookService();
  List<Book> _books = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Book> get books => _books;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Load all books
  Future<void> loadBooks() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _bookService.getBooks().listen((bookList) {
        _books = bookList;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      });
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to load books.';
      notifyListeners();
    }
  }

  // Search books
  Future<void> searchBooks(String query) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _bookService.searchBooks(query).listen((bookList) {
        _books = bookList;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      });
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to search books.';
      notifyListeners();
    }
  }

  // Add a new book
  Future<bool> addBook(Book book) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      String? id = await _bookService.addBook(book);
      _isLoading = false;
      notifyListeners();

      // Refresh the book list after adding
      if (id != null) {
        await loadBooks();
      }

      return id != null;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to add book.';
      notifyListeners();
      return false;
    }
  }

  // Update a book
  Future<bool> updateBook(Book book) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      bool success = await _bookService.updateBook(book);
      _isLoading = false;
      notifyListeners();

      // Refresh the book list after updating
      if (success) {
        await loadBooks();
      }

      return success;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to update book.';
      notifyListeners();
      return false;
    }
  }

  // Delete a book
  Future<bool> deleteBook(String id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      bool success = await _bookService.deleteBook(id);
      if (success) {
        _books.removeWhere((book) => book.id == id);
      }
      _isLoading = false;
      notifyListeners();
      return success;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to delete book.';
      notifyListeners();
      return false;
    }
  }

  // Get a book by ID
  Future<Book?> getBookById(String id) async {
    return await _bookService.getBookById(id);
  }

  // Issue a book to a student
  Future<String?> issueBook(
    String bookId,
    String studentId,
    String studentName,
  ) async {
    try {
      String? issueId = await _bookService.issueBook(
        bookId,
        studentId,
        studentName,
      );
      if (issueId != null) {
        // Refresh the book list to show updated availability
        await loadBooks();
      }
      return issueId;
    } catch (e) {
      return null;
    }
  }

  // Return a book
  Future<bool> returnBook(String issueId) async {
    try {
      bool success = await _bookService.returnBook(issueId);
      if (success) {
        // Refresh the book list to show updated availability
        await loadBooks();
      }
      return success;
    } catch (e) {
      return false;
    }
  }
}
