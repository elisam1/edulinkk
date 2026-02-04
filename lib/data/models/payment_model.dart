import 'package:equatable/equatable.dart';

/// Mobile Money Provider enum
enum MomoProvider {
  mtn,
  vodafone,
  airtelTigo,
}

extension MomoProviderExtension on MomoProvider {
  String get displayName {
    switch (this) {
      case MomoProvider.mtn:
        return 'MTN Mobile Money';
      case MomoProvider.vodafone:
        return 'Vodafone Cash';
      case MomoProvider.airtelTigo:
        return 'AirtelTigo Money';
    }
  }

  String get code {
    switch (this) {
      case MomoProvider.mtn:
        return 'MTN';
      case MomoProvider.vodafone:
        return 'VOD';
      case MomoProvider.airtelTigo:
        return 'ATL';
    }
  }

  String get iconPath {
    switch (this) {
      case MomoProvider.mtn:
        return 'assets/icons/mtn_momo.png';
      case MomoProvider.vodafone:
        return 'assets/icons/vodafone_cash.png';
      case MomoProvider.airtelTigo:
        return 'assets/icons/airteltigo_money.png';
    }
  }
}

/// Payment Status enum
enum PaymentStatus {
  pending,
  processing,
  completed,
  failed,
  refunded,
  cancelled,
}

extension PaymentStatusExtension on PaymentStatus {
  String get displayName {
    switch (this) {
      case PaymentStatus.pending:
        return 'Pending';
      case PaymentStatus.processing:
        return 'Processing';
      case PaymentStatus.completed:
        return 'Completed';
      case PaymentStatus.failed:
        return 'Failed';
      case PaymentStatus.refunded:
        return 'Refunded';
      case PaymentStatus.cancelled:
        return 'Cancelled';
    }
  }
}

/// Fee Type enum
enum FeeType {
  tuition,
  pta,
  sports,
  library,
  exam,
  uniform,
  transport,
  feeding,
  other,
}

extension FeeTypeExtension on FeeType {
  String get displayName {
    switch (this) {
      case FeeType.tuition:
        return 'Tuition Fee';
      case FeeType.pta:
        return 'PTA Dues';
      case FeeType.sports:
        return 'Sports Fee';
      case FeeType.library:
        return 'Library Fee';
      case FeeType.exam:
        return 'Exam Fee';
      case FeeType.uniform:
        return 'Uniform Fee';
      case FeeType.transport:
        return 'Transport Fee';
      case FeeType.feeding:
        return 'Feeding Fee';
      case FeeType.other:
        return 'Other';
    }
  }
}

/// Payment model
class PaymentModel extends Equatable {
  final String id;
  final String studentId;
  final String studentName;
  final String payerId;
  final String payerPhone;
  final FeeType feeType;
  final double amount;
  final String currency;
  final MomoProvider? provider;
  final PaymentStatus status;
  final String? transactionId;
  final String? reference;
  final DateTime createdAt;
  final DateTime? completedAt;
  final String? failureReason;
  final String? term;
  final String? academicYear;
  final Map<String, dynamic>? metadata;

  const PaymentModel({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.payerId,
    required this.payerPhone,
    required this.feeType,
    required this.amount,
    this.currency = 'GHS',
    this.provider,
    required this.status,
    this.transactionId,
    this.reference,
    required this.createdAt,
    this.completedAt,
    this.failureReason,
    this.term,
    this.academicYear,
    this.metadata,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      id: json['id'] as String,
      studentId: json['student_id'] as String,
      studentName: json['student_name'] as String? ?? 'Unknown',
      payerId: json['payer_id'] as String,
      payerPhone: json['payer_phone'] as String,
      feeType: FeeType.values.firstWhere(
        (e) => e.name == json['fee_type'],
        orElse: () => FeeType.other,
      ),
      amount: (json['amount'] as num).toDouble(),
      currency: json['currency'] as String? ?? 'GHS',
      provider: json['provider'] != null
          ? MomoProvider.values.firstWhere(
              (e) => e.name == json['provider'],
              orElse: () => MomoProvider.mtn,
            )
          : null,
      status: PaymentStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => PaymentStatus.pending,
      ),
      transactionId: json['transaction_id'] as String?,
      reference: json['reference'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'] as String)
          : null,
      failureReason: json['failure_reason'] as String?,
      term: json['term'] as String?,
      academicYear: json['academic_year'] as String?,
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'student_id': studentId,
      'student_name': studentName,
      'payer_id': payerId,
      'payer_phone': payerPhone,
      'fee_type': feeType.name,
      'amount': amount,
      'currency': currency,
      'provider': provider?.name,
      'status': status.name,
      'transaction_id': transactionId,
      'reference': reference,
      'created_at': createdAt.toIso8601String(),
      'completed_at': completedAt?.toIso8601String(),
      'failure_reason': failureReason,
      'term': term,
      'academic_year': academicYear,
      'metadata': metadata,
    };
  }

  PaymentModel copyWith({
    String? id,
    String? studentId,
    String? studentName,
    String? payerId,
    String? payerPhone,
    FeeType? feeType,
    double? amount,
    String? currency,
    MomoProvider? provider,
    PaymentStatus? status,
    String? transactionId,
    String? reference,
    DateTime? createdAt,
    DateTime? completedAt,
    String? failureReason,
    String? term,
    String? academicYear,
    Map<String, dynamic>? metadata,
  }) {
    return PaymentModel(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      studentName: studentName ?? this.studentName,
      payerId: payerId ?? this.payerId,
      payerPhone: payerPhone ?? this.payerPhone,
      feeType: feeType ?? this.feeType,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      provider: provider ?? this.provider,
      status: status ?? this.status,
      transactionId: transactionId ?? this.transactionId,
      reference: reference ?? this.reference,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      failureReason: failureReason ?? this.failureReason,
      term: term ?? this.term,
      academicYear: academicYear ?? this.academicYear,
      metadata: metadata ?? this.metadata,
    );
  }

  String get formattedAmount => 'GH₵ ${amount.toStringAsFixed(2)}';

  String get dateFormatted {
    return '${createdAt.day}/${createdAt.month}/${createdAt.year}';
  }

  @override
  List<Object?> get props => [
        id,
        studentId,
        payerId,
        feeType,
        amount,
        status,
        transactionId,
        createdAt,
      ];
}

/// Fee structure model
class FeeStructureModel extends Equatable {
  final String id;
  final String schoolId;
  final FeeType feeType;
  final double amount;
  final String? term;
  final String? academicYear;
  final String? description;
  final bool isRequired;
  final DateTime? dueDate;

  const FeeStructureModel({
    required this.id,
    required this.schoolId,
    required this.feeType,
    required this.amount,
    this.term,
    this.academicYear,
    this.description,
    this.isRequired = true,
    this.dueDate,
  });

  factory FeeStructureModel.fromJson(Map<String, dynamic> json) {
    return FeeStructureModel(
      id: json['id'] as String,
      schoolId: json['school_id'] as String,
      feeType: FeeType.values.firstWhere(
        (e) => e.name == json['fee_type'],
        orElse: () => FeeType.other,
      ),
      amount: (json['amount'] as num).toDouble(),
      term: json['term'] as String?,
      academicYear: json['academic_year'] as String?,
      description: json['description'] as String?,
      isRequired: json['is_required'] as bool? ?? true,
      dueDate: json['due_date'] != null
          ? DateTime.parse(json['due_date'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'school_id': schoolId,
      'fee_type': feeType.name,
      'amount': amount,
      'term': term,
      'academic_year': academicYear,
      'description': description,
      'is_required': isRequired,
      'due_date': dueDate?.toIso8601String(),
    };
  }

  String get formattedAmount => 'GH₵ ${amount.toStringAsFixed(2)}';

  @override
  List<Object?> get props =>
      [id, schoolId, feeType, amount, term, academicYear];
}
