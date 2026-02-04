import 'package:equatable/equatable.dart';
import '../../../data/models/payment_model.dart';

enum PaymentBlocStatus {
  initial,
  loading,
  loaded,
  processing,
  success,
  failure,
}

class PaymentState extends Equatable {
  final PaymentBlocStatus status;
  final List<PaymentModel> payments;
  final List<FeeStructureModel> feeStructure;
  final PaymentModel? currentPayment;
  final Map<String, dynamic>? paymentStats;
  final String? errorMessage;
  final double? outstandingBalance;

  const PaymentState({
    this.status = PaymentBlocStatus.initial,
    this.payments = const [],
    this.feeStructure = const [],
    this.currentPayment,
    this.paymentStats,
    this.errorMessage,
    this.outstandingBalance,
  });

  PaymentState copyWith({
    PaymentBlocStatus? status,
    List<PaymentModel>? payments,
    List<FeeStructureModel>? feeStructure,
    PaymentModel? currentPayment,
    Map<String, dynamic>? paymentStats,
    String? errorMessage,
    double? outstandingBalance,
  }) {
    return PaymentState(
      status: status ?? this.status,
      payments: payments ?? this.payments,
      feeStructure: feeStructure ?? this.feeStructure,
      currentPayment: currentPayment ?? this.currentPayment,
      paymentStats: paymentStats ?? this.paymentStats,
      errorMessage: errorMessage ?? this.errorMessage,
      outstandingBalance: outstandingBalance ?? this.outstandingBalance,
    );
  }

  /// Get total amount paid
  double get totalPaid {
    return payments
        .where((p) => p.status == PaymentStatus.completed)
        .fold(0.0, (sum, p) => sum + p.amount);
  }

  /// Get pending payments
  List<PaymentModel> get pendingPayments {
    return payments
        .where((p) =>
            p.status == PaymentStatus.pending ||
            p.status == PaymentStatus.processing)
        .toList();
  }

  /// Get completed payments
  List<PaymentModel> get completedPayments {
    return payments.where((p) => p.status == PaymentStatus.completed).toList();
  }

  /// Get failed payments
  List<PaymentModel> get failedPayments {
    return payments.where((p) => p.status == PaymentStatus.failed).toList();
  }

  /// Get required fees total
  double get requiredFeesTotal {
    return feeStructure
        .where((f) => f.isRequired)
        .fold(0.0, (sum, f) => sum + f.amount);
  }

  @override
  List<Object?> get props => [
        status,
        payments,
        feeStructure,
        currentPayment,
        paymentStats,
        errorMessage,
        outstandingBalance,
      ];
}
