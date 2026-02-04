import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/repositories/payment_repository.dart';
import '../../../data/models/payment_model.dart';
import 'payment_event.dart';
import 'payment_state.dart';

class PaymentBloc extends Bloc<PaymentEvent, PaymentState> {
  final PaymentRepository _paymentRepository;
  StreamSubscription? _paymentSubscription;

  PaymentBloc({
    PaymentRepository? paymentRepository,
  })  : _paymentRepository = paymentRepository ?? PaymentRepository(),
        super(const PaymentState()) {
    on<LoadPayments>(_onLoadPayments);
    on<LoadFeeStructure>(_onLoadFeeStructure);
    on<InitiatePayment>(_onInitiatePayment);
    on<ProcessPayment>(_onProcessPayment);
    on<VerifyPayment>(_onVerifyPayment);
    on<CancelPayment>(_onCancelPayment);
    on<RequestRefund>(_onRequestRefund);
    on<LoadPaymentStats>(_onLoadPaymentStats);
    on<SubscribeToPayment>(_onSubscribeToPayment);
    on<ClearPaymentState>(_onClearPaymentState);
  }

  Future<void> _onLoadPayments(
    LoadPayments event,
    Emitter<PaymentState> emit,
  ) async {
    emit(state.copyWith(status: PaymentBlocStatus.loading));

    try {
      List<PaymentModel> payments;

      if (event.studentId != null) {
        payments =
            await _paymentRepository.getStudentPayments(event.studentId!);
      } else if (event.payerId != null) {
        payments = await _paymentRepository.getPayerPayments(event.payerId!);
      } else {
        payments = await _paymentRepository.getAllPayments(
          status: event.status,
        );
      }

      emit(state.copyWith(
        status: PaymentBlocStatus.loaded,
        payments: payments,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: PaymentBlocStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onLoadFeeStructure(
    LoadFeeStructure event,
    Emitter<PaymentState> emit,
  ) async {
    emit(state.copyWith(status: PaymentBlocStatus.loading));

    try {
      final feeStructure = await _paymentRepository.getFeeStructure(
        schoolId: event.schoolId,
        term: event.term,
        academicYear: event.academicYear,
      );

      emit(state.copyWith(
        status: PaymentBlocStatus.loaded,
        feeStructure: feeStructure,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: PaymentBlocStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onInitiatePayment(
    InitiatePayment event,
    Emitter<PaymentState> emit,
  ) async {
    emit(state.copyWith(status: PaymentBlocStatus.processing));

    try {
      final payment = await _paymentRepository.initiatePayment(
        studentId: event.studentId,
        studentName: event.studentName,
        payerId: event.payerId,
        payerPhone: event.payerPhone,
        feeType: event.feeType,
        amount: event.amount,
        provider: event.provider,
        term: event.term,
        academicYear: event.academicYear,
      );

      emit(state.copyWith(
        status: PaymentBlocStatus.success,
        currentPayment: payment,
      ));

      // Automatically start processing
      add(ProcessPayment(payment: payment));
    } catch (e) {
      emit(state.copyWith(
        status: PaymentBlocStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onProcessPayment(
    ProcessPayment event,
    Emitter<PaymentState> emit,
  ) async {
    emit(state.copyWith(status: PaymentBlocStatus.processing));

    try {
      final processedPayment = await _paymentRepository.processPayment(
        event.payment,
      );

      // Update payments list
      final updatedPayments = state.payments.map((p) {
        return p.id == processedPayment.id ? processedPayment : p;
      }).toList();

      // Add if not exists
      if (!updatedPayments.any((p) => p.id == processedPayment.id)) {
        updatedPayments.insert(0, processedPayment);
      }

      emit(state.copyWith(
        status: processedPayment.status == PaymentStatus.completed
            ? PaymentBlocStatus.success
            : PaymentBlocStatus.failure,
        currentPayment: processedPayment,
        payments: updatedPayments,
        errorMessage: processedPayment.failureReason,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: PaymentBlocStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onVerifyPayment(
    VerifyPayment event,
    Emitter<PaymentState> emit,
  ) async {
    emit(state.copyWith(status: PaymentBlocStatus.loading));

    try {
      final payment = await _paymentRepository.verifyPayment(event.paymentId);

      // Update payments list
      final updatedPayments = state.payments.map((p) {
        return p.id == payment.id ? payment : p;
      }).toList();

      emit(state.copyWith(
        status: PaymentBlocStatus.loaded,
        currentPayment: payment,
        payments: updatedPayments,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: PaymentBlocStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onCancelPayment(
    CancelPayment event,
    Emitter<PaymentState> emit,
  ) async {
    emit(state.copyWith(status: PaymentBlocStatus.processing));

    try {
      final payment = await _paymentRepository.cancelPayment(event.paymentId);

      // Update payments list
      final updatedPayments = state.payments.map((p) {
        return p.id == payment.id ? payment : p;
      }).toList();

      emit(state.copyWith(
        status: PaymentBlocStatus.success,
        currentPayment: payment,
        payments: updatedPayments,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: PaymentBlocStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onRequestRefund(
    RequestRefund event,
    Emitter<PaymentState> emit,
  ) async {
    emit(state.copyWith(status: PaymentBlocStatus.processing));

    try {
      final payment = await _paymentRepository.requestRefund(
        event.paymentId,
        event.reason,
      );

      // Update payments list
      final updatedPayments = state.payments.map((p) {
        return p.id == payment.id ? payment : p;
      }).toList();

      emit(state.copyWith(
        status: PaymentBlocStatus.success,
        currentPayment: payment,
        payments: updatedPayments,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: PaymentBlocStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onLoadPaymentStats(
    LoadPaymentStats event,
    Emitter<PaymentState> emit,
  ) async {
    try {
      final stats = await _paymentRepository.getPaymentStats(
        schoolId: event.schoolId,
        term: event.term,
        academicYear: event.academicYear,
      );

      emit(state.copyWith(paymentStats: stats));
    } catch (e) {
      emit(state.copyWith(
        status: PaymentBlocStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onSubscribeToPayment(
    SubscribeToPayment event,
    Emitter<PaymentState> emit,
  ) async {
    await _paymentSubscription?.cancel();

    _paymentSubscription = _paymentRepository
        .subscribeToPayment(event.paymentId)
        .listen((payment) {
      // Update payments list
      final updatedPayments = state.payments.map((p) {
        return p.id == payment.id ? payment : p;
      }).toList();

      // Emit new state
      emit(state.copyWith(
        currentPayment: payment,
        payments: updatedPayments,
        status: payment.status == PaymentStatus.completed
            ? PaymentBlocStatus.success
            : payment.status == PaymentStatus.failed
                ? PaymentBlocStatus.failure
                : state.status,
      ));
    });
  }

  void _onClearPaymentState(
    ClearPaymentState event,
    Emitter<PaymentState> emit,
  ) {
    emit(const PaymentState());
  }

  @override
  Future<void> close() {
    _paymentSubscription?.cancel();
    return super.close();
  }
}
