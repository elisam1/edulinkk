import 'package:equatable/equatable.dart';
import '../../../data/models/report_model.dart';

abstract class ReportEvent extends Equatable {
  const ReportEvent();

  @override
  List<Object?> get props => [];
}

/// Load student's reports
class LoadStudentReports extends ReportEvent {
  final String studentId;

  const LoadStudentReports(this.studentId);

  @override
  List<Object?> get props => [studentId];
}

/// Load class reports (for teachers)
class LoadClassReports extends ReportEvent {
  final String classId;
  final String academicYear;
  final AcademicTerm term;

  const LoadClassReports({
    required this.classId,
    required this.academicYear,
    required this.term,
  });

  @override
  List<Object?> get props => [classId, academicYear, term];
}

/// Generate a single report card
class GenerateReportCard extends ReportEvent {
  final String studentId;
  final String academicYear;
  final AcademicTerm term;
  final ReportType reportType;

  const GenerateReportCard({
    required this.studentId,
    required this.academicYear,
    required this.term,
    this.reportType = ReportType.termReport,
  });

  @override
  List<Object?> get props => [studentId, academicYear, term, reportType];
}

/// Save teacher remarks
class SaveRemarks extends ReportEvent {
  final String studentId;
  final String academicYear;
  final AcademicTerm term;
  final String? classTeacherRemarks;
  final String? headTeacherRemarks;

  const SaveRemarks({
    required this.studentId,
    required this.academicYear,
    required this.term,
    this.classTeacherRemarks,
    this.headTeacherRemarks,
  });

  @override
  List<Object?> get props =>
      [studentId, academicYear, term, classTeacherRemarks, headTeacherRemarks];
}

/// Save conduct report
class SaveConductReport extends ReportEvent {
  final String studentId;
  final String academicYear;
  final AcademicTerm term;
  final ConductReportModel conduct;

  const SaveConductReport({
    required this.studentId,
    required this.academicYear,
    required this.term,
    required this.conduct,
  });

  @override
  List<Object?> get props => [studentId, academicYear, term, conduct];
}

/// Publish class reports
class PublishClassReports extends ReportEvent {
  final String classId;
  final String academicYear;
  final AcademicTerm term;
  final DateTime? nextTermResumption;

  const PublishClassReports({
    required this.classId,
    required this.academicYear,
    required this.term,
    this.nextTermResumption,
  });

  @override
  List<Object?> get props => [classId, academicYear, term, nextTermResumption];
}

/// Export report as PDF/HTML
class ExportReport extends ReportEvent {
  final ReportCardModel report;
  final String format; // 'pdf', 'html', 'text'

  const ExportReport({
    required this.report,
    this.format = 'html',
  });

  @override
  List<Object?> get props => [report, format];
}

/// Share report
class ShareReport extends ReportEvent {
  final ReportCardModel report;

  const ShareReport(this.report);

  @override
  List<Object?> get props => [report];
}

/// Select a report for viewing
class SelectReport extends ReportEvent {
  final ReportCardModel? report;

  const SelectReport(this.report);

  @override
  List<Object?> get props => [report];
}

/// Clear error state
class ClearReportError extends ReportEvent {
  const ClearReportError();
}
