import 'dart:async';
import 'dart:math';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/payment_model.dart';

class PaymentRepository {
  final SupabaseClient _supabase;

  PaymentRepository({SupabaseClient? supabaseClient})
      : _supabase = supabaseClient ?? Supabase.instance.client;

  /// Generate a unique payment reference
  String _generateReference() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final random = Random().nextInt(9999).toString().padLeft(4, '0');
    return 'EDU$timestamp$random';
  }

  /// Initialize a new payment
  Future<PaymentModel> initiatePayment({
    required String studentId,
    required String studentName,
    required String payerId,
    required String payerPhone,
    required FeeType feeType,
    required double amount,
    required MomoProvider provider,
    String? term,
    String? academicYear,
  }) async {
    final reference = _generateReference();
    final now = DateTime.now().toUtc();

    final paymentData = {
      'student_id': studentId,
      'student_name': studentName,
      'payer_id': payerId,
      'payer_phone': payerPhone,
      'fee_type': feeType.name,
      'amount': amount,
      'currency': 'GHS',
      'provider': provider.name,
      'status': PaymentStatus.pending.name,
      'reference': reference,
      'created_at': now.toIso8601String(),
      'term': term,
      'academic_year': academicYear,
    };

    final response =
        await _supabase.from('payments').insert(paymentData).select().single();

    return PaymentModel.fromJson(response);
  }

  /// Process payment with Mobile Money provider
  /// This is a mock implementation - in production, integrate with actual payment gateway
  Future<PaymentModel> processPayment(PaymentModel payment) async {
    // Update status to processing
    await _supabase.from('payments').update({
      'status': PaymentStatus.processing.name,
    }).eq('id', payment.id);

    // Simulate payment gateway call
    // In production, this would call MTN Momo API, Vodafone Cash API, etc.
    await Future.delayed(const Duration(seconds: 2));

    // Mock successful payment (90% success rate for demo)
    final isSuccess = Random().nextDouble() > 0.1;

    if (isSuccess) {
      final transactionId = 'TXN${DateTime.now().millisecondsSinceEpoch}';
      final now = DateTime.now().toUtc();

      final response = await _supabase
          .from('payments')
          .update({
            'status': PaymentStatus.completed.name,
            'transaction_id': transactionId,
            'completed_at': now.toIso8601String(),
          })
          .eq('id', payment.id)
          .select()
          .single();

      return PaymentModel.fromJson(response);
    } else {
      final response = await _supabase
          .from('payments')
          .update({
            'status': PaymentStatus.failed.name,
            'failure_reason': 'Payment declined by provider',
          })
          .eq('id', payment.id)
          .select()
          .single();

      return PaymentModel.fromJson(response);
    }
  }

  /// Get payment by ID
  Future<PaymentModel?> getPaymentById(String paymentId) async {
    final response = await _supabase
        .from('payments')
        .select()
        .eq('id', paymentId)
        .maybeSingle();

    if (response == null) return null;
    return PaymentModel.fromJson(response);
  }

  /// Get payments for a student
  Future<List<PaymentModel>> getStudentPayments(String studentId) async {
    final response = await _supabase
        .from('payments')
        .select()
        .eq('student_id', studentId)
        .order('created_at', ascending: false);

    return (response as List)
        .map((json) => PaymentModel.fromJson(json))
        .toList();
  }

  /// Get payments by payer (parent)
  Future<List<PaymentModel>> getPayerPayments(String payerId) async {
    final response = await _supabase
        .from('payments')
        .select()
        .eq('payer_id', payerId)
        .order('created_at', ascending: false);

    return (response as List)
        .map((json) => PaymentModel.fromJson(json))
        .toList();
  }

  /// Get all payments (admin view)
  Future<List<PaymentModel>> getAllPayments({
    PaymentStatus? status,
    FeeType? feeType,
    String? term,
    String? academicYear,
    int limit = 50,
    int offset = 0,
  }) async {
    var query = _supabase.from('payments').select();

    if (status != null) {
      query = query.eq('status', status.name);
    }
    if (feeType != null) {
      query = query.eq('fee_type', feeType.name);
    }
    if (term != null) {
      query = query.eq('term', term);
    }
    if (academicYear != null) {
      query = query.eq('academic_year', academicYear);
    }

    final response = await query
        .order('created_at', ascending: false)
        .range(offset, offset + limit - 1);

    return (response as List)
        .map((json) => PaymentModel.fromJson(json))
        .toList();
  }

  /// Get payment statistics
  Future<Map<String, dynamic>> getPaymentStats({
    String? schoolId,
    String? term,
    String? academicYear,
  }) async {
    // Get total collected
    final completedPayments = await _supabase
        .from('payments')
        .select('amount')
        .eq('status', PaymentStatus.completed.name);

    double totalCollected = 0;
    for (var payment in completedPayments) {
      totalCollected += (payment['amount'] as num).toDouble();
    }

    // Get pending amount
    final pendingPayments = await _supabase
        .from('payments')
        .select('amount')
        .inFilter('status',
            [PaymentStatus.pending.name, PaymentStatus.processing.name]);

    double totalPending = 0;
    for (var payment in pendingPayments) {
      totalPending += (payment['amount'] as num).toDouble();
    }

    // Get payment counts by status
    final allPayments = await _supabase.from('payments').select('status');

    Map<PaymentStatus, int> statusCounts = {};
    for (var status in PaymentStatus.values) {
      statusCounts[status] = 0;
    }
    for (var payment in allPayments) {
      final status = PaymentStatus.values.firstWhere(
        (e) => e.name == payment['status'],
        orElse: () => PaymentStatus.pending,
      );
      statusCounts[status] = (statusCounts[status] ?? 0) + 1;
    }

    return {
      'total_collected': totalCollected,
      'total_pending': totalPending,
      'payment_counts': statusCounts,
      'total_transactions': allPayments.length,
    };
  }

  /// Verify payment status
  Future<PaymentModel> verifyPayment(String paymentId) async {
    // In production, this would check with the payment gateway
    final response =
        await _supabase.from('payments').select().eq('id', paymentId).single();

    return PaymentModel.fromJson(response);
  }

  /// Request refund
  Future<PaymentModel> requestRefund(String paymentId, String reason) async {
    final payment = await getPaymentById(paymentId);
    if (payment == null) {
      throw Exception('Payment not found');
    }

    if (payment.status != PaymentStatus.completed) {
      throw Exception('Can only refund completed payments');
    }

    // In production, initiate refund with payment gateway
    final response = await _supabase
        .from('payments')
        .update({
          'status': PaymentStatus.refunded.name,
          'metadata': {
            'refund_reason': reason,
            'refunded_at': DateTime.now().toUtc().toIso8601String(),
          },
        })
        .eq('id', paymentId)
        .select()
        .single();

    return PaymentModel.fromJson(response);
  }

  /// Cancel pending payment
  Future<PaymentModel> cancelPayment(String paymentId) async {
    final payment = await getPaymentById(paymentId);
    if (payment == null) {
      throw Exception('Payment not found');
    }

    if (payment.status != PaymentStatus.pending) {
      throw Exception('Can only cancel pending payments');
    }

    final response = await _supabase
        .from('payments')
        .update({
          'status': PaymentStatus.cancelled.name,
        })
        .eq('id', paymentId)
        .select()
        .single();

    return PaymentModel.fromJson(response);
  }

  /// Get fee structure for a school
  Future<List<FeeStructureModel>> getFeeStructure({
    required String schoolId,
    String? term,
    String? academicYear,
  }) async {
    var query =
        _supabase.from('fee_structures').select().eq('school_id', schoolId);

    if (term != null) {
      query = query.eq('term', term);
    }
    if (academicYear != null) {
      query = query.eq('academic_year', academicYear);
    }

    final response = await query.order('fee_type');

    return (response as List)
        .map((json) => FeeStructureModel.fromJson(json))
        .toList();
  }

  /// Create fee structure entry
  Future<FeeStructureModel> createFeeStructure(FeeStructureModel fee) async {
    final response = await _supabase
        .from('fee_structures')
        .insert(fee.toJson())
        .select()
        .single();

    return FeeStructureModel.fromJson(response);
  }

  /// Update fee structure
  Future<FeeStructureModel> updateFeeStructure(FeeStructureModel fee) async {
    final response = await _supabase
        .from('fee_structures')
        .update(fee.toJson())
        .eq('id', fee.id)
        .select()
        .single();

    return FeeStructureModel.fromJson(response);
  }

  /// Delete fee structure
  Future<void> deleteFeeStructure(String feeId) async {
    await _supabase.from('fee_structures').delete().eq('id', feeId);
  }

  /// Subscribe to payment updates
  Stream<PaymentModel> subscribeToPayment(String paymentId) {
    return _supabase
        .from('payments')
        .stream(primaryKey: ['id'])
        .eq('id', paymentId)
        .map((data) {
          if (data.isEmpty) throw Exception('Payment not found');
          return PaymentModel.fromJson(data.first);
        });
  }

  /// Get outstanding balance for a student
  Future<double> getStudentOutstandingBalance(String studentId) async {
    // Get all fee structures
    final feeStructures = await _supabase
        .from('fee_structures')
        .select('amount, is_required')
        .eq('is_required', true);

    double totalRequired = 0;
    for (var fee in feeStructures) {
      totalRequired += (fee['amount'] as num).toDouble();
    }

    // Get completed payments
    final completedPayments = await _supabase
        .from('payments')
        .select('amount')
        .eq('student_id', studentId)
        .eq('status', PaymentStatus.completed.name);

    double totalPaid = 0;
    for (var payment in completedPayments) {
      totalPaid += (payment['amount'] as num).toDouble();
    }

    return totalRequired - totalPaid;
  }
}
