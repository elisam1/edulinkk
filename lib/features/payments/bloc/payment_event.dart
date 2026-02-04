import 'package:equatable/equatable.dart';
import '../../../data/models/payment_model.dart';

abstract class PaymentEvent extends Equatable {
  const PaymentEvent();

  @override
  List<Object?> get props => [];
}

/// Load payments list
class LoadPayments extends PaymentEvent {
  final String? studentId;
  final String? payerId;
  final PaymentStatus? status;

  const LoadPayments({
    this.studentId,
    this.payerId,
    this.status,
  });

  @override
  List<Object?> get props => [studentId, payerId, status];
}

/// Load fee structure
class LoadFeeStructure extends PaymentEvent {
  final String schoolId;
  final String? term;
  final String? academicYear;

  const LoadFeeStructure({
    required this.schoolId,
    this.term,
    this.academicYear,
  });

  @override
  List<Object?> get props => [schoolId, term, academicYear];
}

/// Initiate a new payment
class InitiatePayment extends PaymentEvent {
  final String studentId;
  final String studentName;
  final String payerId;
  final String payerPhone;
  final FeeType feeType;
  final double amount;
  final MomoProvider provider;
  final String? term;
  final String? academicYear;

  const InitiatePayment({
    required this.studentId,
    required this.studentName,
    required this.payerId,
    required this.payerPhone,
    required this.feeType,
    required this.amount,
    required this.provider,
    this.term,
    this.academicYear,
  });

  @override
  List<Object?> get props => [
        studentId,
        studentName,
        payerId,
        payerPhone,
        feeType,
        amount,
        provider,
      ];
}

/// Process payment
class ProcessPayment extends PaymentEvent {
  final PaymentModel payment;

  const ProcessPayment({required this.payment});

  @override
  List<Object?> get props => [payment];
}

/// Verify payment status
class VerifyPayment extends PaymentEvent {
  final String paymentId;

  const VerifyPayment({required this.paymentId});

  @override
  List<Object?> get props => [paymentId];
}

/// Cancel payment
class CancelPayment extends PaymentEvent {
  final String paymentId;

  const CancelPayment({required this.paymentId});

  @override
  List<Object?> get props => [paymentId];
}

/// Request refund
class RequestRefund extends PaymentEvent {
  final String paymentId;
  final String reason;

  const RequestRefund({
    required this.paymentId,
    required this.reason,
  });

  @override
  List<Object?> get props => [paymentId, reason];
}

/// Load payment statistics
class LoadPaymentStats extends PaymentEvent {
  final String? schoolId;
  final String? term;
  final String? academicYear;

  const LoadPaymentStats({
    this.schoolId,
    this.term,
    this.academicYear,
  });

  @override
  List<Object?> get props => [schoolId, term, academicYear];
}

/// Subscribe to payment updates
class SubscribeToPayment extends PaymentEvent {
  final String paymentId;

  const SubscribeToPayment({required this.paymentId});

  @override
  List<Object?> get props => [paymentId];
}

/// Clear payment state
class ClearPaymentState extends PaymentEvent {
  const ClearPaymentState();
}
