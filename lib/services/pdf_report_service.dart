import 'package:flutter/material.dart';
import '../data/models/report_model.dart';
import 'package:intl/intl.dart';

/// Service for generating PDF reports from report card data
/// Uses Flutter's built-in rendering to create PDF-like documents
class PdfReportService {
  /// Generate a PDF-like byte data for a report card
  /// In production, this would use a package like pdf or printing
  /// For now, we create a structured data that can be displayed or shared

  /// Generate HTML content for the report card (can be converted to PDF)
  static String generateReportHtml(ReportCardModel report) {
    final dateFormat = DateFormat('MMMM d, yyyy');

    final subjectRows = report.subjectGrades.map((grade) => '''
      <tr>
        <td>${grade.subjectName}</td>
        <td style="text-align: center;">${grade.classScore.toStringAsFixed(1)}</td>
        <td style="text-align: center;">${grade.examScore.toStringAsFixed(1)}</td>
        <td style="text-align: center;">${grade.totalScore.toStringAsFixed(1)}</td>
        <td style="text-align: center;">${grade.grade}</td>
        <td style="text-align: center;">${grade.subjectPosition ?? '-'}</td>
        <td>${grade.remark}</td>
      </tr>
    ''').join('\n');

    return '''
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <title>${report.reportTypeName} - ${report.studentName}</title>
  <style>
    body { 
      font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
      margin: 0;
      padding: 20px;
      color: #333;
    }
    .header {
      text-align: center;
      border-bottom: 3px solid #1a237e;
      padding-bottom: 20px;
      margin-bottom: 20px;
    }
    .school-name {
      font-size: 24px;
      font-weight: bold;
      color: #1a237e;
      margin: 10px 0;
    }
    .school-address {
      font-size: 12px;
      color: #666;
    }
    .report-title {
      font-size: 18px;
      font-weight: bold;
      background-color: #1a237e;
      color: white;
      padding: 10px;
      margin: 20px 0;
    }
    .student-info {
      display: flex;
      flex-wrap: wrap;
      gap: 20px;
      margin-bottom: 20px;
      background-color: #f5f5f5;
      padding: 15px;
      border-radius: 5px;
    }
    .info-item {
      flex: 1;
      min-width: 200px;
    }
    .info-label {
      font-weight: bold;
      color: #666;
      font-size: 12px;
    }
    .info-value {
      font-size: 14px;
      margin-top: 2px;
    }
    table {
      width: 100%;
      border-collapse: collapse;
      margin: 20px 0;
    }
    th, td {
      border: 1px solid #ddd;
      padding: 10px 8px;
      font-size: 12px;
    }
    th {
      background-color: #1a237e;
      color: white;
      font-weight: bold;
    }
    tr:nth-child(even) {
      background-color: #f9f9f9;
    }
    .summary-section {
      display: flex;
      gap: 20px;
      margin: 20px 0;
    }
    .summary-box {
      flex: 1;
      background-color: #e8eaf6;
      padding: 15px;
      border-radius: 5px;
      text-align: center;
    }
    .summary-title {
      font-size: 12px;
      color: #666;
      margin-bottom: 5px;
    }
    .summary-value {
      font-size: 24px;
      font-weight: bold;
      color: #1a237e;
    }
    .attendance-section {
      margin: 20px 0;
      padding: 15px;
      background-color: #f5f5f5;
      border-radius: 5px;
    }
    .conduct-section {
      margin: 20px 0;
    }
    .conduct-grid {
      display: grid;
      grid-template-columns: repeat(3, 1fr);
      gap: 10px;
    }
    .conduct-item {
      display: flex;
      justify-content: space-between;
      padding: 8px;
      background-color: #f9f9f9;
      border-radius: 3px;
    }
    .remarks-section {
      margin: 20px 0;
    }
    .remark-box {
      padding: 15px;
      background-color: #fff3e0;
      border-left: 4px solid #ff9800;
      margin: 10px 0;
    }
    .remark-title {
      font-weight: bold;
      color: #e65100;
      margin-bottom: 5px;
    }
    .signature-section {
      display: flex;
      justify-content: space-between;
      margin-top: 40px;
      padding-top: 20px;
      border-top: 1px solid #ddd;
    }
    .signature-box {
      text-align: center;
      width: 200px;
    }
    .signature-line {
      border-top: 1px solid #333;
      margin-top: 40px;
      padding-top: 5px;
      font-size: 12px;
    }
    .footer {
      text-align: center;
      margin-top: 30px;
      padding-top: 20px;
      border-top: 1px solid #ddd;
      font-size: 12px;
      color: #666;
    }
    .grading-key {
      margin: 20px 0;
      padding: 10px;
      background-color: #f5f5f5;
      border-radius: 5px;
      font-size: 11px;
    }
    .grading-key table {
      margin: 10px 0;
    }
    .grading-key td {
      padding: 3px 8px;
    }
  </style>
</head>
<body>
  <div class="header">
    <div class="school-name">${report.schoolName}</div>
    <div class="school-address">${report.schoolAddress}</div>
    <div class="school-address">${report.schoolContact}</div>
  </div>

  <div class="report-title">${report.reportTypeName.toUpperCase()} - ${report.termName.toUpperCase()} ${report.academicYear}</div>

  <div class="student-info">
    <div class="info-item">
      <div class="info-label">STUDENT NAME</div>
      <div class="info-value">${report.studentName}</div>
    </div>
    <div class="info-item">
      <div class="info-label">ADMISSION NUMBER</div>
      <div class="info-value">${report.studentAdmissionNumber.isNotEmpty ? report.studentAdmissionNumber : 'N/A'}</div>
    </div>
    <div class="info-item">
      <div class="info-label">CLASS</div>
      <div class="info-value">${report.className}</div>
    </div>
    <div class="info-item">
      <div class="info-label">POSITION</div>
      <div class="info-value">${report.classPosition} out of ${report.totalStudents}</div>
    </div>
  </div>

  <h3>ACADEMIC PERFORMANCE</h3>
  <table>
    <thead>
      <tr>
        <th>Subject</th>
        <th>Class Score (30%)</th>
        <th>Exam Score (70%)</th>
        <th>Total (100%)</th>
        <th>Grade</th>
        <th>Position</th>
        <th>Remarks</th>
      </tr>
    </thead>
    <tbody>
      $subjectRows
    </tbody>
  </table>

  <div class="summary-section">
    <div class="summary-box">
      <div class="summary-title">OVERALL AVERAGE</div>
      <div class="summary-value">${report.overallAverage.toStringAsFixed(1)}%</div>
    </div>
    <div class="summary-box">
      <div class="summary-title">OVERALL GRADE</div>
      <div class="summary-value">${report.overallGrade}</div>
    </div>
    <div class="summary-box">
      <div class="summary-title">CLASS POSITION</div>
      <div class="summary-value">${report.classPosition}</div>
    </div>
  </div>

  <div class="attendance-section">
    <h3>ATTENDANCE RECORD</h3>
    <div style="display: flex; gap: 30px;">
      <div><strong>Total Days:</strong> ${report.attendance.totalDays}</div>
      <div><strong>Days Present:</strong> ${report.attendance.daysPresent}</div>
      <div><strong>Days Absent:</strong> ${report.attendance.daysAbsent}</div>
      <div><strong>Days Late:</strong> ${report.attendance.daysLate}</div>
      <div><strong>Attendance Rate:</strong> ${report.attendance.attendancePercentage.toStringAsFixed(1)}%</div>
    </div>
  </div>

  <div class="conduct-section">
    <h3>CONDUCT & BEHAVIOR</h3>
    <div class="conduct-grid">
      <div class="conduct-item"><span>Punctuality</span><span>${report.conduct.punctuality}</span></div>
      <div class="conduct-item"><span>Attentiveness</span><span>${report.conduct.attentiveness}</span></div>
      <div class="conduct-item"><span>Neatness</span><span>${report.conduct.neatness}</span></div>
      <div class="conduct-item"><span>Politeness</span><span>${report.conduct.politeness}</span></div>
      <div class="conduct-item"><span>Honesty</span><span>${report.conduct.honesty}</span></div>
      <div class="conduct-item"><span>Relationship</span><span>${report.conduct.relationshipWithOthers}</span></div>
      <div class="conduct-item"><span>Attitude</span><span>${report.conduct.attitude}</span></div>
      <div class="conduct-item"><span>Sports</span><span>${report.conduct.sportParticipation}</span></div>
      <div class="conduct-item"><span>Extra Activities</span><span>${report.conduct.extracurricularActivities}</span></div>
    </div>
  </div>

  <div class="remarks-section">
    <h3>TEACHER'S REMARKS</h3>
    ${report.classTeacherRemarks.isNotEmpty ? '''
    <div class="remark-box">
      <div class="remark-title">Class Teacher's Remark</div>
      <div>${report.classTeacherRemarks}</div>
    </div>
    ''' : ''}
    ${report.headTeacherRemarks.isNotEmpty ? '''
    <div class="remark-box">
      <div class="remark-title">Head Teacher's Remark</div>
      <div>${report.headTeacherRemarks}</div>
    </div>
    ''' : ''}
  </div>

  <div class="grading-key">
    <strong>GRADING KEY:</strong>
    <table>
      <tr>
        <td>A1 (80-100) - Excellent</td>
        <td>B2 (75-79) - Very Good</td>
        <td>B3 (70-74) - Good</td>
        <td>C4 (65-69) - Credit</td>
        <td>C5 (60-64) - Credit</td>
      </tr>
      <tr>
        <td>C6 (55-59) - Credit</td>
        <td>D7 (50-54) - Pass</td>
        <td>E8 (45-49) - Pass</td>
        <td>F9 (0-44) - Fail</td>
        <td></td>
      </tr>
    </table>
  </div>

  ${report.nextTermResumption != null ? '''
  <div style="margin: 20px 0; padding: 15px; background-color: #e3f2fd; border-radius: 5px;">
    <strong>Next Term Resumes:</strong> ${dateFormat.format(report.nextTermResumption!)}
  </div>
  ''' : ''}

  ${report.feesDue != null && report.feesDue! > 0 ? '''
  <div style="margin: 20px 0; padding: 15px; background-color: #ffebee; border-radius: 5px;">
    <strong>Outstanding Fees:</strong> GH₵ ${report.feesDue!.toStringAsFixed(2)}
  </div>
  ''' : ''}

  <div class="signature-section">
    <div class="signature-box">
      <div class="signature-line">Class Teacher's Signature</div>
    </div>
    <div class="signature-box">
      <div class="signature-line">Head Teacher's Signature</div>
    </div>
    <div class="signature-box">
      <div class="signature-line">Parent/Guardian's Signature</div>
    </div>
  </div>

  <div class="footer">
    <p>Generated on ${dateFormat.format(report.generatedAt)}</p>
    <p>This is a computer-generated report card from EduLink System</p>
  </div>
</body>
</html>
''';
  }

  /// Generate a plain text version of the report
  static String generateReportText(ReportCardModel report) {
    final buffer = StringBuffer();
    final divider = '=' * 60;
    final subDivider = '-' * 60;

    buffer.writeln(divider);
    buffer.writeln(report.schoolName
        .toUpperCase()
        .padLeft((60 + report.schoolName.length) ~/ 2));
    buffer.writeln(
        report.schoolAddress.padLeft((60 + report.schoolAddress.length) ~/ 2));
    buffer.writeln(divider);
    buffer.writeln();
    buffer.writeln(
        '${report.reportTypeName.toUpperCase()} - ${report.termName.toUpperCase()} ${report.academicYear}');
    buffer.writeln(subDivider);
    buffer.writeln();

    // Student Info
    buffer.writeln('STUDENT INFORMATION');
    buffer.writeln('Name: ${report.studentName}');
    buffer.writeln('Admission No: ${report.studentAdmissionNumber}');
    buffer.writeln('Class: ${report.className}');
    buffer.writeln(
        'Position: ${report.classPosition} out of ${report.totalStudents}');
    buffer.writeln();

    // Academic Performance
    buffer.writeln(subDivider);
    buffer.writeln('ACADEMIC PERFORMANCE');
    buffer.writeln(subDivider);
    buffer.writeln();
    buffer.writeln(
        '${'Subject'.padRight(20)}${'Class'.padRight(8)}${'Exam'.padRight(8)}${'Total'.padRight(8)}${'Grade'.padRight(8)}Remark');
    buffer.writeln('-' * 60);

    for (final grade in report.subjectGrades) {
      buffer.writeln(grade.subjectName.padRight(20) +
          grade.classScore.toStringAsFixed(1).padRight(8) +
          grade.examScore.toStringAsFixed(1).padRight(8) +
          grade.totalScore.toStringAsFixed(1).padRight(8) +
          grade.grade.padRight(8) +
          grade.remark);
    }

    buffer.writeln();
    buffer.writeln(
        'Overall Average: ${report.overallAverage.toStringAsFixed(1)}%');
    buffer.writeln('Overall Grade: ${report.overallGrade}');
    buffer.writeln();

    // Attendance
    buffer.writeln(subDivider);
    buffer.writeln('ATTENDANCE');
    buffer.writeln('Total Days: ${report.attendance.totalDays}');
    buffer.writeln('Present: ${report.attendance.daysPresent}');
    buffer.writeln('Absent: ${report.attendance.daysAbsent}');
    buffer.writeln(
        'Attendance Rate: ${report.attendance.attendancePercentage.toStringAsFixed(1)}%');
    buffer.writeln();

    // Remarks
    if (report.classTeacherRemarks.isNotEmpty) {
      buffer.writeln(subDivider);
      buffer.writeln('CLASS TEACHER\'S REMARKS');
      buffer.writeln(report.classTeacherRemarks);
      buffer.writeln();
    }

    if (report.headTeacherRemarks.isNotEmpty) {
      buffer.writeln(subDivider);
      buffer.writeln('HEAD TEACHER\'S REMARKS');
      buffer.writeln(report.headTeacherRemarks);
      buffer.writeln();
    }

    buffer.writeln(divider);
    buffer.writeln(
        'Generated: ${DateFormat('MMMM d, yyyy').format(report.generatedAt)}');
    buffer.writeln(divider);

    return buffer.toString();
  }

  /// Get color for grade
  static Color getGradeColor(String grade) {
    if (grade.startsWith('A')) return Colors.green;
    if (grade.startsWith('B')) return Colors.blue;
    if (grade.startsWith('C')) return Colors.orange;
    if (grade.startsWith('D') || grade.startsWith('E')) {
      return Colors.deepOrange;
    }
    return Colors.red;
  }

  /// Get performance level description
  static String getPerformanceLevel(double average) {
    if (average >= 80) return 'Excellent Performance';
    if (average >= 70) return 'Very Good Performance';
    if (average >= 60) return 'Good Performance';
    if (average >= 50) return 'Average Performance';
    if (average >= 40) return 'Below Average';
    return 'Needs Improvement';
  }

  /// Generate a summary for sharing
  static String generateSharingSummary(ReportCardModel report) {
    return '''
📚 *${report.reportTypeName}*
🏫 ${report.schoolName}
📅 ${report.termName} - ${report.academicYear}

👤 *Student:* ${report.studentName}
🎓 *Class:* ${report.className}
🏆 *Position:* ${report.classPosition} out of ${report.totalStudents}

📊 *Performance Summary:*
• Overall Average: ${report.overallAverage.toStringAsFixed(1)}%
• Overall Grade: ${report.overallGrade}
• Subjects: ${report.subjectGrades.length}

📅 *Attendance:*
• Rate: ${report.attendance.attendancePercentage.toStringAsFixed(1)}%
• Days Present: ${report.attendance.daysPresent}/${report.attendance.totalDays}

${report.nextTermResumption != null ? '📆 Next Term: ${DateFormat('MMMM d, yyyy').format(report.nextTermResumption!)}' : ''}

Generated via EduLink
''';
  }
}
