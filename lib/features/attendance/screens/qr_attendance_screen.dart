import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../../core/theme/modern_theme.dart';
import '../../../core/constants/app_constants.dart';

/// QR Code Attendance Screen
///
/// Teachers can generate time-limited QR codes for attendance
/// Students can scan QR codes to mark their attendance
class QrAttendanceScreen extends StatefulWidget {
  final bool isTeacher;
  final String classId;
  final String className;
  final String? teacherId;
  final String? studentId;

  const QrAttendanceScreen({
    super.key,
    required this.isTeacher,
    required this.classId,
    required this.className,
    this.teacherId,
    this.studentId,
  });

  @override
  State<QrAttendanceScreen> createState() => _QrAttendanceScreenState();
}

class _QrAttendanceScreenState extends State<QrAttendanceScreen>
    with TickerProviderStateMixin {
  // QR Code state
  String? _currentQrCode;
  // ignore: unused_field
  DateTime? _qrGeneratedAt;
  Timer? _qrTimer;
  Timer? _countdownTimer;
  int _remainingSeconds = 0;
  bool _isLateMode = false;

  // Scanner state
  MobileScannerController? _scannerController;
  bool _hasScanned = false;
  // ignore: unused_field
  String? _scanResult;

  // Animation
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  // Constants
  static const int qrValidDurationSeconds = 300; // 5 minutes for on-time
  static const int qrLateDurationSeconds = 180; // 3 minutes for late marking

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    if (widget.isTeacher) {
      _generateNewQrCode();
    } else {
      _initScanner();
    }
  }

  @override
  void dispose() {
    _qrTimer?.cancel();
    _countdownTimer?.cancel();
    _pulseController.dispose();
    _scannerController?.dispose();
    super.dispose();
  }

  void _initScanner() {
    _scannerController = MobileScannerController(
      detectionSpeed: DetectionSpeed.normal,
      facing: CameraFacing.back,
    );
  }

  String _generateUniqueCode() {
    final random = Random.secure();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final randomPart =
        List.generate(8, (_) => random.nextInt(36).toRadixString(36)).join();
    return '${widget.classId}_${timestamp}_$randomPart';
  }

  void _generateNewQrCode() {
    setState(() {
      _currentQrCode = _generateUniqueCode();
      _qrGeneratedAt = DateTime.now();
      _remainingSeconds =
          _isLateMode ? qrLateDurationSeconds : qrValidDurationSeconds;
      _hasScanned = false;
    });

    // Cancel existing timers
    _qrTimer?.cancel();
    _countdownTimer?.cancel();

    // Start countdown timer
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _remainingSeconds--;
          if (_remainingSeconds <= 0) {
            timer.cancel();
            if (!_isLateMode) {
              // Switch to late mode
              _isLateMode = true;
              _generateNewQrCode();
              _showLateModeNotification();
            } else {
              // Session ended
              _showSessionEndedDialog();
            }
          }
        });
      }
    });
  }

  void _showLateModeNotification() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: const [
            Icon(Icons.access_time, color: Colors.white),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'On-time window closed. Now marking late arrivals.',
              ),
            ),
          ],
        ),
        backgroundColor: Colors.orange,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  void _showSessionEndedDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: const [
            Icon(Icons.timer_off, color: Colors.red),
            SizedBox(width: 8),
            Text('Session Ended'),
          ],
        ),
        content: const Text(
          'The attendance session has ended. Students who haven\'t scanned will be marked absent.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('View Report'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _isLateMode = false;
              });
              _generateNewQrCode();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: ModernTheme.primaryBlue,
            ),
            child: const Text('Start New Session'),
          ),
        ],
      ),
    );
  }

  void _onQrDetected(BarcodeCapture capture) {
    if (_hasScanned) return;

    final List<Barcode> barcodes = capture.barcodes;
    for (final barcode in barcodes) {
      if (barcode.rawValue != null) {
        setState(() {
          _hasScanned = true;
          _scanResult = barcode.rawValue;
        });
        _processScannedCode(barcode.rawValue!);
        break;
      }
    }
  }

  void _processScannedCode(String code) {
    // Parse the QR code
    final parts = code.split('_');
    if (parts.length >= 2) {
      final classId = parts[0];
      final timestamp = int.tryParse(parts[1]) ?? 0;
      final scanTime = DateTime.now().millisecondsSinceEpoch;
      final elapsedSeconds = (scanTime - timestamp) / 1000;

      if (classId != widget.classId) {
        _showScanError('This QR code is for a different class.');
        return;
      }

      if (elapsedSeconds > qrValidDurationSeconds + qrLateDurationSeconds) {
        _showScanError('This QR code has expired.');
        return;
      }

      // Determine attendance status
      String status;
      String message;
      Color color;

      if (elapsedSeconds <= qrValidDurationSeconds) {
        status = AppConstants.attendancePresent;
        message = 'You\'ve been marked PRESENT!';
        color = Colors.green;
      } else {
        status = AppConstants.attendanceLate;
        message = 'You\'ve been marked LATE.';
        color = Colors.orange;
      }

      _showScanSuccess(status, message, color);
    } else {
      _showScanError('Invalid QR code format.');
    }
  }

  void _showScanError(String message) {
    _scannerController?.stop();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: const [
            Icon(Icons.error, color: Colors.red),
            SizedBox(width: 8),
            Text('Scan Error'),
          ],
        ),
        content: Text(message),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _hasScanned = false;
              });
              _scannerController?.start();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: ModernTheme.primaryBlue,
            ),
            child: const Text('Try Again'),
          ),
        ],
      ),
    );
  }

  void _showScanSuccess(String status, String message, Color color) {
    _scannerController?.stop();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: color.withAlpha(26),
                shape: BoxShape.circle,
              ),
              child: Icon(
                status == AppConstants.attendancePresent
                    ? Icons.check_circle
                    : Icons.access_time,
                size: 64,
                color: color,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              message,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              widget.className,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Time: ${_formatTime(DateTime.now())}',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
        actions: [
          Center(
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: color,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              ),
              child: const Text('Done'),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime time) {
    final hour = time.hour > 12 ? time.hour - 12 : time.hour;
    final period = time.hour >= 12 ? 'PM' : 'AM';
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute $period';
  }

  String _formatCountdown(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isTeacher ? 'Generate QR Code' : 'Scan Attendance'),
        backgroundColor:
            widget.isTeacher ? ModernTheme.primaryBlue : Colors.green,
        foregroundColor: Colors.white,
      ),
      body: widget.isTeacher ? _buildTeacherView() : _buildStudentView(),
    );
  }

  Widget _buildTeacherView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // Class Info
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: ModernTheme.primaryBlue.withAlpha(26),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: ModernTheme.primaryBlue,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.class_, color: Colors.white),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.className,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      Text(
                        'Attendance Session',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Status Banner
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: _isLateMode ? Colors.orange : Colors.green,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _isLateMode ? Icons.access_time : Icons.check_circle,
                  color: Colors.white,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  _isLateMode ? 'LATE MARKING MODE' : 'ON-TIME MODE',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // QR Code
          if (_currentQrCode != null) ...[
            ScaleTransition(
              scale: _pulseAnimation,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: (_isLateMode
                              ? Colors.orange
                              : ModernTheme.primaryBlue)
                          .withAlpha(77),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: QrImageView(
                  data: _currentQrCode!,
                  version: QrVersions.auto,
                  size: 250,
                  backgroundColor: Colors.white,
                  eyeStyle: QrEyeStyle(
                    eyeShape: QrEyeShape.square,
                    color:
                        _isLateMode ? Colors.orange : ModernTheme.primaryBlue,
                  ),
                  dataModuleStyle: QrDataModuleStyle(
                    dataModuleShape: QrDataModuleShape.square,
                    color:
                        _isLateMode ? Colors.orange : ModernTheme.primaryBlue,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Countdown Timer
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: _remainingSeconds <= 60
                    ? Colors.red.withAlpha(26)
                    : Colors.grey[100],
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Text(
                    'Time Remaining',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _formatCountdown(_remainingSeconds),
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: _remainingSeconds <= 60
                          ? Colors.red
                          : (_isLateMode
                              ? Colors.orange
                              : ModernTheme.primaryBlue),
                    ),
                  ),
                  if (_remainingSeconds <= 60)
                    Text(
                      'QR code expiring soon!',
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 24),

          // Refresh Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  _isLateMode = false;
                });
                _generateNewQrCode();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: ModernTheme.primaryBlue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.refresh),
              label: const Text(
                'Generate New QR Code',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Instructions
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.blue[100]!),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.blue[700]),
                    const SizedBox(width: 8),
                    Text(
                      'Instructions',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue[700],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildInstruction('1', 'Show this QR code to your students'),
                _buildInstruction(
                    '2', 'Students scan within 5 minutes to be marked present'),
                _buildInstruction(
                    '3', 'After 5 minutes, QR changes for late arrivals'),
                _buildInstruction('4', 'Session ends after 3 more minutes'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstruction(String number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: Colors.blue[700],
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                number,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: Colors.blue[800]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentView() {
    return Column(
      children: [
        // Header Info
        Container(
          padding: const EdgeInsets.all(20),
          color: Colors.green.withAlpha(26),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.qr_code_scanner,
                    color: Colors.white, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.className,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Point your camera at the teacher\'s QR code',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Scanner Area
        Expanded(
          child: Stack(
            children: [
              if (_scannerController != null && !_hasScanned)
                MobileScanner(
                  controller: _scannerController!,
                  onDetect: _onQrDetected,
                ),

              // Scanner Overlay
              Container(
                decoration: BoxDecoration(
                  color: Colors.black.withAlpha(128),
                ),
                child: Center(
                  child: Container(
                    width: 280,
                    height: 280,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.green, width: 3),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(17),
                      child: _scannerController != null && !_hasScanned
                          ? MobileScanner(
                              controller: _scannerController!,
                              onDetect: _onQrDetected,
                            )
                          : Container(
                              color: Colors.grey[300],
                              child: const Center(
                                child: CircularProgressIndicator(),
                              ),
                            ),
                    ),
                  ),
                ),
              ),

              // Corner Decorations
              Positioned.fill(
                child: Center(
                  child: SizedBox(
                    width: 300,
                    height: 300,
                    child: CustomPaint(
                      painter: _ScannerCornerPainter(),
                    ),
                  ),
                ),
              ),

              // Scanning indicator
              if (!_hasScanned)
                Positioned(
                  bottom: 40,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withAlpha(179),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.green,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'Scanning for QR code...',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Custom painter for scanner corners
class _ScannerCornerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.green
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    const cornerLength = 30.0;
    const offset = 10.0;

    // Top-left
    canvas.drawLine(
      Offset(offset, offset + cornerLength),
      Offset(offset, offset),
      paint,
    );
    canvas.drawLine(
      Offset(offset, offset),
      Offset(offset + cornerLength, offset),
      paint,
    );

    // Top-right
    canvas.drawLine(
      Offset(size.width - offset - cornerLength, offset),
      Offset(size.width - offset, offset),
      paint,
    );
    canvas.drawLine(
      Offset(size.width - offset, offset),
      Offset(size.width - offset, offset + cornerLength),
      paint,
    );

    // Bottom-left
    canvas.drawLine(
      Offset(offset, size.height - offset - cornerLength),
      Offset(offset, size.height - offset),
      paint,
    );
    canvas.drawLine(
      Offset(offset, size.height - offset),
      Offset(offset + cornerLength, size.height - offset),
      paint,
    );

    // Bottom-right
    canvas.drawLine(
      Offset(size.width - offset - cornerLength, size.height - offset),
      Offset(size.width - offset, size.height - offset),
      paint,
    );
    canvas.drawLine(
      Offset(size.width - offset, size.height - offset - cornerLength),
      Offset(size.width - offset, size.height - offset),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
