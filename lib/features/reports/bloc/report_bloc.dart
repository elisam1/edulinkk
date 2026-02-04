import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/repositories/report_repository.dart';
import '../../../services/pdf_report_service.dart';
import 'report_event.dart';
import 'report_state.dart';

class ReportBloc extends Bloc<ReportEvent, ReportState> {
  final ReportRepository _reportRepository;

  ReportBloc({ReportRepository? reportRepository})
      : _reportRepository = reportRepository ?? ReportRepository(),
        super(const ReportState()) {
    on<LoadStudentReports>(_onLoadStudentReports);
    on<LoadClassReports>(_onLoadClassReports);
    on<GenerateReportCard>(_onGenerateReportCard);
    on<SaveRemarks>(_onSaveRemarks);
    on<SaveConductReport>(_onSaveConductReport);
    on<PublishClassReports>(_onPublishClassReports);
    on<ExportReport>(_onExportReport);
    on<ShareReport>(_onShareReport);
    on<SelectReport>(_onSelectReport);
    on<ClearReportError>(_onClearReportError);
  }

  Future<void> _onLoadStudentReports(
    LoadStudentReports event,
    Emitter<ReportState> emit,
  ) async {
    emit(state.copyWith(status: ReportStatus.loading, clearError: true));

    try {
      final reports =
          await _reportRepository.getStudentReports(event.studentId);
      emit(state.copyWith(
        status: ReportStatus.success,
        reports: reports,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: ReportStatus.failure,
        errorMessage: 'Failed to load reports: ${e.toString()}',
      ));
    }
  }

  Future<void> _onLoadClassReports(
    LoadClassReports event,
    Emitter<ReportState> emit,
  ) async {
    emit(state.copyWith(status: ReportStatus.loading, clearError: true));

    try {
      final reports = await _reportRepository.getClassReports(
        classId: event.classId,
        academicYear: event.academicYear,
        term: event.term,
      );
      emit(state.copyWith(
        status: ReportStatus.success,
        reports: reports,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: ReportStatus.failure,
        errorMessage: 'Failed to load class reports: ${e.toString()}',
      ));
    }
  }

  Future<void> _onGenerateReportCard(
    GenerateReportCard event,
    Emitter<ReportState> emit,
  ) async {
    emit(state.copyWith(status: ReportStatus.loading, clearError: true));

    try {
      final report = await _reportRepository.generateReportCard(
        studentId: event.studentId,
        academicYear: event.academicYear,
        term: event.term,
        reportType: event.reportType,
      );
      emit(state.copyWith(
        status: ReportStatus.success,
        selectedReport: report,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: ReportStatus.failure,
        errorMessage: 'Failed to generate report: ${e.toString()}',
      ));
    }
  }

  Future<void> _onSaveRemarks(
    SaveRemarks event,
    Emitter<ReportState> emit,
  ) async {
    try {
      await _reportRepository.saveRemarks(
        studentId: event.studentId,
        academicYear: event.academicYear,
        term: event.term,
        classTeacherRemarks: event.classTeacherRemarks,
        headTeacherRemarks: event.headTeacherRemarks,
      );

      // Refresh the report
      if (state.selectedReport?.studentId == event.studentId) {
        final updatedReport = await _reportRepository.generateReportCard(
          studentId: event.studentId,
          academicYear: event.academicYear,
          term: event.term,
        );
        emit(state.copyWith(selectedReport: updatedReport));
      }
    } catch (e) {
      emit(state.copyWith(
        errorMessage: 'Failed to save remarks: ${e.toString()}',
      ));
    }
  }

  Future<void> _onSaveConductReport(
    SaveConductReport event,
    Emitter<ReportState> emit,
  ) async {
    try {
      await _reportRepository.saveConductReport(
        studentId: event.studentId,
        academicYear: event.academicYear,
        term: event.term,
        conduct: event.conduct,
      );

      // Refresh the report
      if (state.selectedReport?.studentId == event.studentId) {
        final updatedReport = await _reportRepository.generateReportCard(
          studentId: event.studentId,
          academicYear: event.academicYear,
          term: event.term,
        );
        emit(state.copyWith(selectedReport: updatedReport));
      }
    } catch (e) {
      emit(state.copyWith(
        errorMessage: 'Failed to save conduct report: ${e.toString()}',
      ));
    }
  }

  Future<void> _onPublishClassReports(
    PublishClassReports event,
    Emitter<ReportState> emit,
  ) async {
    emit(state.copyWith(isPublishing: true, clearError: true));

    try {
      await _reportRepository.publishClassReports(
        classId: event.classId,
        academicYear: event.academicYear,
        term: event.term,
        nextTermResumption: event.nextTermResumption,
      );
      emit(state.copyWith(isPublishing: false));
    } catch (e) {
      emit(state.copyWith(
        isPublishing: false,
        errorMessage: 'Failed to publish reports: ${e.toString()}',
      ));
    }
  }

  Future<void> _onExportReport(
    ExportReport event,
    Emitter<ReportState> emit,
  ) async {
    emit(state.copyWith(
        status: ReportStatus.exporting, clearExportedContent: true));

    try {
      String content;
      switch (event.format) {
        case 'html':
          content = PdfReportService.generateReportHtml(event.report);
          break;
        case 'text':
          content = PdfReportService.generateReportText(event.report);
          break;
        default:
          content = PdfReportService.generateReportHtml(event.report);
      }

      emit(state.copyWith(
        status: ReportStatus.exported,
        exportedContent: content,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: ReportStatus.failure,
        errorMessage: 'Failed to export report: ${e.toString()}',
      ));
    }
  }

  Future<void> _onShareReport(
    ShareReport event,
    Emitter<ReportState> emit,
  ) async {
    try {
      final shareText = PdfReportService.generateSharingSummary(event.report);
      emit(state.copyWith(exportedContent: shareText));
    } catch (e) {
      emit(state.copyWith(
        errorMessage: 'Failed to prepare report for sharing: ${e.toString()}',
      ));
    }
  }

  void _onSelectReport(
    SelectReport event,
    Emitter<ReportState> emit,
  ) {
    emit(state.copyWith(
      selectedReport: event.report,
      clearSelectedReport: event.report == null,
    ));
  }

  void _onClearReportError(
    ClearReportError event,
    Emitter<ReportState> emit,
  ) {
    emit(state.copyWith(clearError: true));
  }
}
