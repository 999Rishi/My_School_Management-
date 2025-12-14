import '../models/fee.dart';

class FeeService {
  // In-memory list to maintain fee data
  List<Fee> _fees = [];
  bool _initialized = false;

  // Initialize with dummy data if not already initialized
  void _initializeData() {
    if (!_initialized) {
      _fees = _getDummyFees();
      _initialized = true;
    }
  }

  // Get all fees
  Stream<List<Fee>> getFees() {
    _initializeData();
    return Stream.value(List.from(_fees));
  }

  // Get fees by student ID
  Stream<List<Fee>> getFeesByStudent(String studentId) {
    _initializeData();
    List<Fee> filteredFees = _fees
        .where((fee) => fee.studentId == studentId)
        .toList();
    return Stream.value(filteredFees);
  }

  // Get fees by class ID
  Stream<List<Fee>> getFeesByClass(String classId) {
    _initializeData();
    List<Fee> filteredFees = _fees
        .where((fee) => fee.classId == classId)
        .toList();
    return Stream.value(filteredFees);
  }

  // Get fees by class ID and section
  Stream<List<Fee>> getFeesByClassAndSection(String classId, String section) {
    _initializeData();
    List<Fee> filteredFees = _fees
        .where((fee) => fee.classId == classId && fee.section == section)
        .toList();
    return Stream.value(filteredFees);
  }

  // Get pending fees
  Stream<List<Fee>> getPendingFees() {
    _initializeData();
    List<Fee> filteredFees = _fees
        .where((fee) => fee.status == 'Pending')
        .toList();
    return Stream.value(filteredFees);
  }

  // Get overdue fees
  Stream<List<Fee>> getOverdueFees() {
    _initializeData();
    final now = DateTime.now();
    List<Fee> filteredFees = _fees
        .where((fee) => fee.dueDate.isBefore(now) && fee.status != 'Paid')
        .toList();
    return Stream.value(filteredFees);
  }

  // Get fees by date range
  Stream<List<Fee>> getFeesByDateRange(DateTime startDate, DateTime endDate) {
    _initializeData();
    List<Fee> filteredFees = _fees
        .where(
          (fee) =>
              fee.invoiceDate.isAfter(startDate.subtract(Duration(days: 1))) &&
              fee.invoiceDate.isBefore(endDate.add(Duration(days: 1))),
        )
        .toList();
    return Stream.value(filteredFees);
  }

  // Get fee by ID
  Future<Fee?> getFeeById(String id) async {
    _initializeData();
    try {
      return _fees.firstWhere((fee) => fee.id == id);
    } catch (e) {
      return null;
    }
  }

  // Add new fee
  Future<String?> addFee(Fee fee) async {
    _initializeData();
    try {
      // Generate a new ID if it's empty
      String id = fee.id;
      if (id.isEmpty) {
        id = 'fee_${DateTime.now().millisecondsSinceEpoch}';
      }

      // Create a new fee with the proper ID
      final newFee = fee.copyWith(id: id);

      // Add to the list
      _fees.add(newFee);

      return id;
    } catch (e) {
      return null;
    }
  }

  // Update fee
  Future<bool> updateFee(Fee fee) async {
    _initializeData();
    try {
      final index = _fees.indexWhere((f) => f.id == fee.id);
      if (index != -1) {
        _fees[index] = fee;
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // Delete fee
  Future<bool> deleteFee(String id) async {
    _initializeData();
    try {
      _fees.removeWhere((fee) => fee.id == id);
      return true;
    } catch (e) {
      return false;
    }
  }

  // Add payment to fee
  Future<bool> addPayment(String feeId, FeePayment payment) async {
    _initializeData();
    try {
      final feeIndex = _fees.indexWhere((f) => f.id == feeId);
      if (feeIndex != -1) {
        final fee = _fees[feeIndex];

        // Add the new payment
        List<FeePayment> updatedPayments = List<FeePayment>.from(fee.payments);
        updatedPayments.add(payment);

        // Calculate new paid amount
        double newPaidAmount = fee.paidAmount + payment.amount;

        // Determine new status
        String newStatus = fee.status;
        DateTime? newPaidDate = fee.paidDate;

        if (newPaidAmount >= fee.amount) {
          newStatus = 'Paid';
          newPaidDate = DateTime.now();
        } else if (newPaidAmount > 0) {
          newStatus = 'Partial';
        }

        // Update the fee document
        Fee updatedFee = fee.copyWith(
          payments: updatedPayments,
          paidAmount: newPaidAmount,
          status: newStatus,
          paidDate: newPaidDate,
          updatedAt: DateTime.now(),
        );

        _fees[feeIndex] = updatedFee;
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // Helper method to generate dummy fees for demo mode
  List<Fee> _getDummyFees() {
    return [
      Fee(
        id: '1',
        studentId: '1',
        studentName: 'John Doe',
        classId: '1',
        section: 'A',
        feeType: 'Tuition',
        amount: 5000.0,
        paidAmount: 2500.0,
        dueDate: DateTime.now().add(Duration(days: 30)),
        status: 'Partial',
        payments: [
          FeePayment(
            id: 'payment_1',
            amount: 2500.0,
            paymentDate: DateTime.now().subtract(Duration(days: 10)),
            paymentMethod: 'Online',
            transactionId: 'txn_12345',
            remarks: 'First installment',
          ),
        ],
        description: 'Annual tuition fee',
        invoiceDate: DateTime.now().subtract(Duration(days: 10)),
        invoiceNumber: 'INV-001',
        createdAt: DateTime.now().subtract(Duration(days: 10)),
        updatedAt: DateTime.now().subtract(Duration(days: 10)),
      ),
      Fee(
        id: '2',
        studentId: '2',
        studentName: 'Jane Smith',
        classId: '2',
        section: 'B',
        feeType: 'Transport',
        amount: 2000.0,
        paidAmount: 2000.0,
        dueDate: DateTime.now().subtract(Duration(days: 5)),
        paidDate: DateTime.now().subtract(Duration(days: 5)),
        status: 'Paid',
        payments: [
          FeePayment(
            id: 'payment_2',
            amount: 2000.0,
            paymentDate: DateTime.now().subtract(Duration(days: 5)),
            paymentMethod: 'Cash',
            transactionId: '',
            remarks: 'Full payment',
          ),
        ],
        description: 'Transport fee for the year',
        invoiceDate: DateTime.now().subtract(Duration(days: 30)),
        invoiceNumber: 'INV-002',
        createdAt: DateTime.now().subtract(Duration(days: 30)),
        updatedAt: DateTime.now().subtract(Duration(days: 5)),
      ),
      Fee(
        id: '3',
        studentId: '3',
        studentName: 'Robert Johnson',
        classId: '1',
        section: 'A',
        feeType: 'Library',
        amount: 500.0,
        paidAmount: 0.0,
        dueDate: DateTime.now().add(Duration(days: 15)),
        status: 'Pending',
        payments: [],
        description: 'Library fee',
        invoiceDate: DateTime.now(),
        invoiceNumber: 'INV-003',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    ];
  }
}
