enum TransactionStatus { 
  pending, 
  awaitingApproval, 
  processing, 
  paid, 
  failed 
}

extension TransactionStatusExtension on TransactionStatus {
  // Returns the human-readable string for your UI tables
  String get displayName {
    switch (this) {
      case TransactionStatus.awaitingApproval: return "Awaiting approval";
      case TransactionStatus.processing:       return "Processing";
      case TransactionStatus.paid:             return "Paid";
      case TransactionStatus.failed:           return "Failed";
      case TransactionStatus.pending:          return "Pending";
    }
  }
}

class TransactionModel {
  final String id;
  final String userId;
  final String crNumber;
  final String phoneNumber;
  final double kesAmount;
  final double? usdAmount;
  final TransactionStatus status;
  final DateTime createdAt;
  final String type; // 'deposit' or 'withdrawal'
  final String? paymentAgent;
  final bool? isApproved;

  TransactionModel({
    required this.id,
    required this.userId,
    required this.crNumber,
    required this.phoneNumber,
    required this.kesAmount,
    this.usdAmount,
    required this.status,
    required this.createdAt,
    required this.type,
    this.paymentAgent,
    this.isApproved,
  });

  // Robust parser to handle all status variations
  static TransactionStatus _parseStatus(String status) {
    String cleanStatus = status.toLowerCase().replaceAll(' ', '');
    switch (cleanStatus) {
      case 'awaitingapproval': return TransactionStatus.awaitingApproval;
      case 'processing':       return TransactionStatus.processing;
      case 'paid':             return TransactionStatus.paid;
      case 'failed':           return TransactionStatus.failed;
      case 'pending':          return TransactionStatus.pending;
      default:                 return TransactionStatus.pending;
    }
  }

  factory TransactionModel.fromFirestore(Map<String, dynamic> data, String id) {
    return TransactionModel(
      id: id,
      userId: data['userId'] ?? '',
      crNumber: data['crNumber'] ?? '',
      phoneNumber: data['phone'] ?? '',
      kesAmount: (data['kesAmount'] ?? 0).toDouble(),
      usdAmount: data['usdAmount'] != null ? (data['usdAmount'] as num).toDouble() : null,
      status: _parseStatus(data['status'] ?? 'pending'),
      createdAt: data['createdAt']?.toDate() ?? DateTime.now(),
      type: data['type'] ?? 'deposit',
      paymentAgent: data['paymentAgent'],
      isApproved: data['isApproved'],
    );
  }

  // Helper for your Admin tables to quickly format currency
  String get formattedKes => "KES ${kesAmount.toStringAsFixed(2)}";
}