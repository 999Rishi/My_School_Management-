import 'package:flutter/foundation.dart';
import '../models/fee.dart';
import '../services/fee_service.dart';

class FeeProvider with ChangeNotifier {
  final FeeService _feeService = FeeService();
  List<Fee> _fees = [];
  bool _isLoading = false;

  List<Fee> get fees => _fees;
  bool get isLoading => _isLoading;

  // Load all fees
  Future<void> loadFees() async {
    _isLoading = true;
    notifyListeners();

    try {
      _feeService.getFees().listen((feeList) {
        _fees = feeList;
        _isLoading = false;
        notifyListeners();
      });
    } catch (e) {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load fees by student
  Future<void> loadFeesByStudent(String studentId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _feeService.getFeesByStudent(studentId).listen((feeList) {
        _fees = feeList;
        _isLoading = false;
        notifyListeners();
      });
    } catch (e) {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load fees by class
  Future<void> loadFeesByClass(String classId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _feeService.getFeesByClass(classId).listen((feeList) {
        _fees = feeList;
        _isLoading = false;
        notifyListeners();
      });
    } catch (e) {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load fees by class and section
  Future<void> loadFeesByClassAndSection(String classId, String section) async {
    _isLoading = true;
    notifyListeners();

    try {
      _feeService.getFeesByClassAndSection(classId, section).listen((feeList) {
        _fees = feeList;
        _isLoading = false;
        notifyListeners();
      });
    } catch (e) {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load pending fees
  Future<void> loadPendingFees() async {
    _isLoading = true;
    notifyListeners();

    try {
      _feeService.getPendingFees().listen((feeList) {
        _fees = feeList;
        _isLoading = false;
        notifyListeners();
      });
    } catch (e) {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load overdue fees
  Future<void> loadOverdueFees() async {
    _isLoading = true;
    notifyListeners();

    try {
      _feeService.getOverdueFees().listen((feeList) {
        _fees = feeList;
        _isLoading = false;
        notifyListeners();
      });
    } catch (e) {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Add new fee
  Future<bool> addFee(Fee fee) async {
    _isLoading = true;
    notifyListeners();

    try {
      String? id = await _feeService.addFee(fee);
      _isLoading = false;
      notifyListeners();
      return id != null;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Update fee
  Future<bool> updateFee(Fee fee) async {
    _isLoading = true;
    notifyListeners();

    try {
      bool success = await _feeService.updateFee(fee);
      _isLoading = false;
      notifyListeners();
      return success;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Delete fee
  Future<bool> deleteFee(String id) async {
    _isLoading = true;
    notifyListeners();

    try {
      bool success = await _feeService.deleteFee(id);
      if (success) {
        _fees.removeWhere((fee) => fee.id == id);
      }
      _isLoading = false;
      notifyListeners();
      return success;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Get fee by ID
  Future<Fee?> getFeeById(String id) async {
    return await _feeService.getFeeById(id);
  }
  
  // Add payment to fee
  Future<bool> addPayment(String feeId, FeePayment payment) async {
    try {
      bool success = await _feeService.addPayment(feeId, payment);
      if (success) {
        // Update the local fee model
        final index = _fees.indexWhere((fee) => fee.id == feeId);
        if (index != -1) {
          final updatedPayments = List<FeePayment>.from(_fees[index].payments);
          updatedPayments.add(payment);
          
          // Calculate new paid amount
          double newPaidAmount = _fees[index].paidAmount + payment.amount;
          
          // Determine new status
          String newStatus = _fees[index].status;
          DateTime? newPaidDate = _fees[index].paidDate;
          
          if (newPaidAmount >= _fees[index].amount) {
            newStatus = 'Paid';
            newPaidDate = DateTime.now();
          } else if (newPaidAmount > 0) {
            newStatus = 'Partial';
          }
          
          final updatedFee = _fees[index].copyWith(
            payments: updatedPayments,
            paidAmount: newPaidAmount,
            status: newStatus,
            paidDate: newPaidDate,
            updatedAt: DateTime.now(),
          );
          _fees[index] = updatedFee;
          notifyListeners();
        }
      }
      return success;
    } catch (e) {
      return false;
    }
  }
}