class Fee {
  final String id;
  final String studentId; // ID of the student
  final String studentName; // Name of the student
  final String classId; // ID of the class
  final String section; // Section of the class
  final String feeType; // Type of fee (e.g., "Tuition", "Transport", "Library")
  final double amount; // Total amount of the fee
  final double paidAmount; // Amount already paid
  final DateTime dueDate; // Due date for the fee
  final DateTime? paidDate; // Date when the fee was fully paid
  final String status; // Status of the fee (e.g., "Pending", "Paid", "Overdue")
  final List<FeePayment> payments; // List of payments made
  final String description; // Description of the fee
  final DateTime invoiceDate; // Date when the invoice was generated
  final String invoiceNumber; // Unique invoice number
  final DateTime createdAt;
  final DateTime updatedAt;

  Fee({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.classId,
    required this.section,
    required this.feeType,
    required this.amount,
    required this.paidAmount,
    required this.dueDate,
    this.paidDate,
    required this.status,
    required this.payments,
    required this.description,
    required this.invoiceDate,
    required this.invoiceNumber,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'studentId': studentId,
      'studentName': studentName,
      'classId': classId,
      'section': section,
      'feeType': feeType,
      'amount': amount,
      'paidAmount': paidAmount,
      'dueDate': dueDate.toIso8601String(),
      'paidDate': paidDate?.toIso8601String(),
      'status': status,
      'payments': payments.map((payment) => payment.toJson()).toList(),
      'description': description,
      'invoiceDate': invoiceDate.toIso8601String(),
      'invoiceNumber': invoiceNumber,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Fee.fromJson(Map<String, dynamic> json) {
    return Fee(
      id: json['id'] as String,
      studentId: json['studentId'] as String,
      studentName: json['studentName'] as String,
      classId: json['classId'] as String,
      section: json['section'] as String,
      feeType: json['feeType'] as String,
      amount: (json['amount'] as num).toDouble(),
      paidAmount: (json['paidAmount'] as num).toDouble(),
      dueDate: DateTime.parse(json['dueDate']),
      paidDate: json['paidDate'] != null ? DateTime.parse(json['paidDate']) : null,
      status: json['status'] as String,
      payments: (json['payments'] as List)
          .map((payment) => FeePayment.fromJson(Map<String, dynamic>.from(payment)))
          .toList(),
      description: json['description'] as String,
      invoiceDate: DateTime.parse(json['invoiceDate']),
      invoiceNumber: json['invoiceNumber'] as String,
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }
  
  // Copy with method for updating
  Fee copyWith({
    String? id,
    String? studentId,
    String? studentName,
    String? classId,
    String? section,
    String? feeType,
    double? amount,
    double? paidAmount,
    DateTime? dueDate,
    DateTime? paidDate,
    String? status,
    List<FeePayment>? payments,
    String? description,
    DateTime? invoiceDate,
    String? invoiceNumber,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Fee(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      studentName: studentName ?? this.studentName,
      classId: classId ?? this.classId,
      section: section ?? this.section,
      feeType: feeType ?? this.feeType,
      amount: amount ?? this.amount,
      paidAmount: paidAmount ?? this.paidAmount,
      dueDate: dueDate ?? this.dueDate,
      paidDate: paidDate ?? this.paidDate,
      status: status ?? this.status,
      payments: payments ?? this.payments,
      description: description ?? this.description,
      invoiceDate: invoiceDate ?? this.invoiceDate,
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
  
  // Get formatted due date
  String get formattedDueDate {
    return '${dueDate.day}/${dueDate.month}/${dueDate.year}';
  }
  
  // Get formatted paid date
  String? get formattedPaidDate {
    if (paidDate == null) return null;
    return '${paidDate!.day}/${paidDate!.month}/${paidDate!.year}';
  }
  
  // Get formatted invoice date
  String get formattedInvoiceDate {
    return '${invoiceDate.day}/${invoiceDate.month}/${invoiceDate.year}';
  }
  
  // Get remaining amount to be paid
  double get remainingAmount {
    return amount - paidAmount;
  }
  
  // Check if fee is overdue
  bool get isOverdue {
    return DateTime.now().isAfter(dueDate) && status != 'Paid';
  }
  
  // Check if fee is due today
  bool get isDueToday {
    final now = DateTime.now();
    return now.year == dueDate.year &&
           now.month == dueDate.month &&
           now.day == dueDate.day;
  }
  
  // Get total payments made
  double get totalPayments {
    return payments.fold(0.0, (sum, payment) => sum + payment.amount);
  }
}

// Fee payment record
class FeePayment {
  final String id;
  final double amount; // Amount paid in this payment
  final DateTime paymentDate; // Date of payment
  final String paymentMethod; // Method of payment (e.g., "Cash", "Card", "Online")
  final String transactionId; // Transaction ID for online payments
  final String remarks; // Remarks for the payment

  FeePayment({
    required this.id,
    required this.amount,
    required this.paymentDate,
    required this.paymentMethod,
    required this.transactionId,
    required this.remarks,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'amount': amount,
      'paymentDate': paymentDate.toIso8601String(),
      'paymentMethod': paymentMethod,
      'transactionId': transactionId,
      'remarks': remarks,
    };
  }

  factory FeePayment.fromJson(Map<String, dynamic> json) {
    return FeePayment(
      id: json['id'] as String,
      amount: (json['amount'] as num).toDouble(),
      paymentDate: DateTime.parse(json['paymentDate']),
      paymentMethod: json['paymentMethod'] as String,
      transactionId: json['transactionId'] as String,
      remarks: json['remarks'] as String,
    );
  }
  
  // Copy with method for updating
  FeePayment copyWith({
    String? id,
    double? amount,
    DateTime? paymentDate,
    String? paymentMethod,
    String? transactionId,
    String? remarks,
  }) {
    return FeePayment(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      paymentDate: paymentDate ?? this.paymentDate,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      transactionId: transactionId ?? this.transactionId,
      remarks: remarks ?? this.remarks,
    );
  }
  
  // Get formatted payment date
  String get formattedPaymentDate {
    return '${paymentDate.day}/${paymentDate.month}/${paymentDate.year}';
  }
}