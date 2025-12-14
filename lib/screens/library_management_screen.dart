import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/book.dart';
import '../providers/book_provider.dart';

// Import BookIssue to fix the undefined class error

class LibraryManagementScreen extends StatefulWidget {
  const LibraryManagementScreen({super.key});

  @override
  State<LibraryManagementScreen> createState() =>
      _LibraryManagementScreenState();
}

class _LibraryManagementScreenState extends State<LibraryManagementScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedGenre = 'all';
  bool _showOnlyAvailable = false;

  @override
  void initState() {
    super.initState();
    // Load books when screen is opened
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final bookProvider = Provider.of<BookProvider>(context, listen: false);
      bookProvider.loadBooks();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _addBook() {
    // TODO: Implement add book functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Add book functionality to be implemented')),
    );
  }

  void _issueBook(Book book) {
    // TODO: Implement issue book functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Issue book functionality to be implemented'),
      ),
    );
  }

  void _returnBook(BookIssue issue) {
    // TODO: Implement return book functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Return book functionality to be implemented'),
      ),
    );
  }

  void _viewBookDetails(Book book) {
    // TODO: Implement view book details functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('View book details functionality to be implemented'),
      ),
    );
  }

  void _deleteBook(Book book) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Book'),
          content: Text('Are you sure you want to delete "${book.title}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                final bookProvider = Provider.of<BookProvider>(
                  context,
                  listen: false,
                );
                bool success = await bookProvider.deleteBook(book.id);
                if (success) {
                  if (mounted) {
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Book deleted successfully'),
                      ),
                    );
                  }
                } else {
                  if (mounted) {
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Failed to delete book')),
                    );
                  }
                }
              },
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  void _refreshBooks() {
    final bookProvider = Provider.of<BookProvider>(context, listen: false);
    bookProvider.loadBooks();
  }

  void _searchBooks(String query) {
    final bookProvider = Provider.of<BookProvider>(context, listen: false);
    if (query.isEmpty) {
      bookProvider.loadBooks();
    } else {
      bookProvider.searchBooks(query);
    }
  }

  List<Book> _filterBooks(List<Book> bookList) {
    List<Book> filtered = bookList;

    // Filter by genre if not 'all'
    if (_selectedGenre != 'all') {
      filtered = filtered
          .where((book) => book.genre == _selectedGenre)
          .toList();
    }

    // Filter by availability if showOnlyAvailable is true
    if (_showOnlyAvailable) {
      filtered = filtered.where((book) => book.isAvailable).toList();
    }

    return filtered;
  }

  // Helper method to get availability color based on book availability
  Color _getAvailabilityColor(Book book) {
    if (book.availableCopies == 0) {
      return Colors.red;
    } else if (book.availableCopies < book.totalCopies ~/ 2) {
      return Colors.orange;
    } else {
      return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Library Management'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _refreshBooks),
        ],
      ),
      body: Consumer<BookProvider>(
        builder: (context, bookProvider, child) {
          List<Book> filteredBooks = _filterBooks(bookProvider.books);

          return Column(
            children: [
              // Search and filters
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    TextField(
                      controller: _searchController,
                      decoration: const InputDecoration(
                        labelText: 'Search books',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.search),
                      ),
                      onChanged: _searchBooks,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            decoration: const InputDecoration(
                              labelText: 'Genre',
                              border: OutlineInputBorder(),
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'all',
                                child: Text('All Genres'),
                              ),
                              DropdownMenuItem(
                                value: 'Fiction',
                                child: Text('Fiction'),
                              ),
                              DropdownMenuItem(
                                value: 'Non-Fiction',
                                child: Text('Non-Fiction'),
                              ),
                              DropdownMenuItem(
                                value: 'Science',
                                child: Text('Science'),
                              ),
                              DropdownMenuItem(
                                value: 'History',
                                child: Text('History'),
                              ),
                              DropdownMenuItem(
                                value: 'Biography',
                                child: Text('Biography'),
                              ),
                              DropdownMenuItem(
                                value: 'Poetry',
                                child: Text('Poetry'),
                              ),
                            ],
                            onChanged: (value) {
                              setState(() {
                                _selectedGenre = value ?? 'all';
                              });
                            },
                            initialValue: _selectedGenre,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ListTile(
                            title: const Text('Available only'),
                            trailing: Switch(
                              value: _showOnlyAvailable,
                              onChanged: (value) {
                                setState(() {
                                  _showOnlyAvailable = value;
                                });
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Books list
              if (bookProvider.isLoading)
                const Expanded(
                  child: Center(child: CircularProgressIndicator()),
                )
              else
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      _refreshBooks();
                    },
                    child: ListView.builder(
                      itemCount: filteredBooks.length,
                      itemBuilder: (context, index) {
                        final book = filteredBooks[index];

                        return Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 16.0,
                            vertical: 8.0,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 80,
                                      height: 120,
                                      decoration: BoxDecoration(
                                        border: Border.all(color: Colors.grey),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: book.coverImageUrl.isNotEmpty
                                          ? Image.network(
                                              book.coverImageUrl,
                                              fit: BoxFit.cover,
                                              errorBuilder:
                                                  (context, error, stackTrace) {
                                                    return const Icon(
                                                      Icons.book,
                                                    );
                                                  },
                                            )
                                          : const Icon(Icons.book, size: 40),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            book.title,
                                            style: const TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            book.author,
                                            style: const TextStyle(
                                              fontSize: 16,
                                              color: Colors.grey,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            book.genre,
                                            style: const TextStyle(
                                              fontSize: 14,
                                              color: Colors.blue,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Row(
                                            children: [
                                              Icon(
                                                Icons.calendar_today,
                                                size: 16,
                                                color: Colors.grey,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                book.formattedPublicationDate,
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  color: Colors.grey,
                                                ),
                                              ),
                                              const SizedBox(width: 16),
                                              Icon(
                                                Icons.location_on,
                                                size: 16,
                                                color: Colors.grey,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                book.location,
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  color: Colors.grey,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8.0,
                                        vertical: 4.0,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _getAvailabilityColor(
                                          book,
                                        ).withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(
                                          4.0,
                                        ),
                                      ),
                                      child: Text(
                                        '${book.availableCopies}/${book.totalCopies} available',
                                        style: TextStyle(
                                          color: _getAvailabilityColor(book),
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    Row(
                                      children: [
                                        TextButton(
                                          onPressed: () =>
                                              _viewBookDetails(book),
                                          child: const Text('View Details'),
                                        ),
                                        TextButton(
                                          onPressed: book.isAvailable
                                              ? () => _issueBook(book)
                                              : null,
                                          child: Text(
                                            'Issue',
                                            style: TextStyle(
                                              color: book.isAvailable
                                                  ? Colors.blue
                                                  : Colors.grey,
                                            ),
                                          ),
                                        ),
                                        TextButton(
                                          onPressed: () => _deleteBook(book),
                                          child: const Text('Delete'),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addBook,
        child: const Icon(Icons.add),
      ),
    );
  }
}
