import 'package:equatable/equatable.dart';
import '../../../data/models/report_model.dart';

enum ReportStatus { initial, loading, success, failure, exporting, exported }

class ReportState extends Equatable {
  final ReportStatus status;
  final List<ReportCardModel> reports;
  final ReportCardModel? selectedReport;
  final String? exportedContent;
  final String? errorMessage;
  final bool isPublishing;

  const ReportState({
    this.status = ReportStatus.initial,
    this.reports = const [],
    this.selectedReport,
    this.exportedContent,
    this.errorMessage,
    this.isPublishing = false,
  });

  /// Get reports grouped by academic year
  Map<String, List<ReportCardModel>> get reportsByYear {
    final grouped = <String, List<ReportCardModel>>{};
    for (final report in reports) {
      grouped.putIfAbsent(report.academicYear, () => []).add(report);
    }
    return grouped;
  }

  /// Get reports sorted by date (newest first)
  List<ReportCardModel> get sortedReports {
    final sorted = List<ReportCardModel>.from(reports);
    sorted.sort((a, b) => b.generatedAt.compareTo(a.generatedAt));
    return sorted;
  }

  /// Get most recent report
  ReportCardModel? get latestReport {
    if (reports.isEmpty) return null;
    return sortedReports.first;
  }

  /// Check if there are any reports
  bool get hasReports => reports.isNotEmpty;

  ReportState copyWith({
    ReportStatus? status,
    List<ReportCardModel>? reports,
    ReportCardModel? selectedReport,
    String? exportedContent,
    String? errorMessage,
    bool? isPublishing,
    bool clearSelectedReport = false,
    bool clearExportedContent = false,
    bool clearError = false,
  }) {
    return ReportState(
      status: status ?? this.status,
      reports: reports ?? this.reports,
      selectedReport:
          clearSelectedReport ? null : (selectedReport ?? this.selectedReport),
      exportedContent: clearExportedContent
          ? null
          : (exportedContent ?? this.exportedContent),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isPublishing: isPublishing ?? this.isPublishing,
    );
  }

  @override
  List<Object?> get props => [
        status,
        reports,
        selectedReport,
        exportedContent,
        errorMessage,
        isPublishing,
      ];
}
