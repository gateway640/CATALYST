import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

/// Generates crisp institutional PDFs directly in Flutter (Android, iOS, Web)
/// from canonical Catalyst domain models.
class CatalystPdfService {
  /// Prints or opens system share/download sheet for generated PDF bytes.
  static Future<void> shareOrPrintPdf({
    required Uint8List bytes,
    required String filename,
  }) async {
    await Printing.sharePdf(bytes: bytes, filename: filename);
  }

  /// Generates a canonical Catalyst OMR Answer Sheet matching `services/omr_service/main.py`
  /// exact 1240x1754 pixel coordinate ratios so printed sheets scan deterministically.
  static Future<Uint8List> buildOmrSheetPdf({
    required String collegeName,
    required String examTitle,
    required String subjectName,
    required int questionCount,
    int optionCount = 4,
    int pinDigits = 10,
  }) async {
    final doc = pw.Document();
    // Scale canonical 1240x1754 coordinate space onto A4 (595.28 x 841.89 pt)
    const pageW = 595.28;
    const pageH = 841.89;
    const sx = pageW / 1240.0;
    const sy = pageH / 1754.0;

    final optLabels = ['A', 'B', 'C', 'D', 'E'].take(optionCount).toList();
    final setLabels = ['A', 'B', 'C', 'D'];

    final int rowsPerCol;
    final List<double> colXs;
    final double yStart;
    final double rowStep;
    final double optStep;
    final double qRadius;
    if (questionCount == 20) {
      rowsPerCol = 10;
      colXs = [160, 680];
      yStart = 620;
      rowStep = 74;
      optStep = 58;
      qRadius = 16;
    } else if (questionCount == 50) {
      rowsPerCol = 25;
      colXs = [140, 660];
      yStart = 600;
      rowStep = 42;
      optStep = 52;
      qRadius = 13;
    } else {
      rowsPerCol = 25;
      colXs = [100, 385, 670, 955];
      yStart = 600;
      rowStep = 42;
      optStep = 40;
      qRadius = 11;
    }

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.zero,
        build: (_) {
          return pw.Stack(
            children: [
              // 4 Fiducial Alignment Markers (centered at 60,60 / 1180,60 / 1180,1694 / 60,1694)
              for (final center in const [
                [60.0, 60.0],
                [1180.0, 60.0],
                [1180.0, 1694.0],
                [60.0, 1694.0],
              ])
                pw.Positioned(
                  left: (center[0] - 24) * sx,
                  top: (center[1] - 24) * sy,
                  child: pw.Container(
                    width: 48 * sx,
                    height: 48 * sy,
                    color: PdfColors.black,
                  ),
                ),

              // Header
              pw.Positioned(
                left: 110 * sx,
                top: 42 * sy,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      collegeName.toUpperCase(),
                      style: pw.TextStyle(
                        fontSize: 13,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Text(
                      '$examTitle  |  $subjectName  ($questionCount Questions)',
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                    pw.SizedBox(height: 6),
                    pw.Text(
                      'Candidate Name: _______________________________________    Signature: __________________',
                      style: const pw.TextStyle(fontSize: 9),
                    ),
                  ],
                ),
              ),

              // Student PIN Label
              pw.Positioned(
                left: 90 * sx,
                top: 175 * sy,
                child: pw.Text(
                  'STUDENT PIN NUMBER (SHADE ONE BUBBLE PER COLUMN)',
                  style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold),
                ),
              ),

              // PIN Grid
              for (var col = 0; col < pinDigits; col++)
                for (var row = 0; row < 10; row++)
                  pw.Positioned(
                    left: (100 + col * 44 - 12) * sx,
                    top: (220 + row * 34 - 12) * sy,
                    child: pw.Container(
                      width: 24 * sx,
                      height: 24 * sy,
                      alignment: pw.Alignment.center,
                      decoration: pw.BoxDecoration(
                        shape: pw.BoxShape.circle,
                        border: pw.Border.all(width: 0.8),
                      ),
                      child: pw.Text(
                        '$row',
                        style: const pw.TextStyle(fontSize: 6.5),
                      ),
                    ),
                  ),

              // Set Code Label & Bubbles
              pw.Positioned(
                left: 745 * sx,
                top: 205 * sy,
                child: pw.Text(
                  'PAPER SET CODE',
                  style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold),
                ),
              ),
              for (var i = 0; i < setLabels.length; i++)
                pw.Positioned(
                  left: (760 + i * 56 - 14) * sx,
                  top: (250 - 14) * sy,
                  child: pw.Container(
                    width: 28 * sx,
                    height: 28 * sy,
                    alignment: pw.Alignment.center,
                    decoration: pw.BoxDecoration(
                      shape: pw.BoxShape.circle,
                      border: pw.Border.all(width: 0.9),
                    ),
                    child: pw.Text(
                      setLabels[i],
                      style: const pw.TextStyle(fontSize: 8),
                    ),
                  ),
                ),

              // Instructions Box
              pw.Positioned(
                left: 745 * sx,
                top: 325 * sy,
                child: pw.Container(
                  width: 390 * sx,
                  padding: const pw.EdgeInsets.all(8),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.grey600, width: 0.6),
                    borderRadius: pw.BorderRadius.circular(4),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'INSTRUCTIONS',
                        style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold),
                      ),
                      pw.SizedBox(height: 3),
                      pw.Text(
                        '1. Use black/blue ballpoint pen.\n2. Fill bubbles completely.\n3. Do not fold or mark corner alignment squares.',
                        style: const pw.TextStyle(fontSize: 7.5),
                      ),
                    ],
                  ),
                ),
              ),

              // Question Bubbles
              for (var qIdx = 0; qIdx < questionCount; qIdx++) ...[
                pw.Positioned(
                  left: (colXs[qIdx ~/ rowsPerCol] - 48) * sx,
                  top: (yStart + (qIdx % rowsPerCol) * rowStep - 7) * sy,
                  child: pw.Text(
                    '${qIdx + 1}'.padLeft(2, '0'),
                    style: pw.TextStyle(fontSize: 7.5, fontWeight: pw.FontWeight.bold),
                  ),
                ),
                for (var optI = 0; optI < optionCount; optI++)
                  pw.Positioned(
                    left: (colXs[qIdx ~/ rowsPerCol] + optI * optStep - qRadius) * sx,
                    top: (yStart + (qIdx % rowsPerCol) * rowStep - qRadius) * sy,
                    child: pw.Container(
                      width: (qRadius * 2) * sx,
                      height: (qRadius * 2) * sy,
                      alignment: pw.Alignment.center,
                      decoration: pw.BoxDecoration(
                        shape: pw.BoxShape.circle,
                        border: pw.Border.all(width: 0.75),
                      ),
                      child: pw.Text(
                        optLabels[optI],
                        style: const pw.TextStyle(fontSize: 6.5),
                      ),
                    ),
                  ),
              ],
            ],
          );
        },
      ),
    );

    return doc.save();
  }

  /// Generates a printable Normal Question Paper PDF.
  static Future<Uint8List> buildQuestionPaperPdf({
    required String collegeName,
    required String title,
    required String subjectName,
    required int durationMinutes,
    required double totalMarks,
    String? instructions,
    required List<Map<String, dynamic>> sections,
  }) async {
    final doc = pw.Document();
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (_) => [
          pw.Center(
            child: pw.Column(
              children: [
                pw.Text(
                  collegeName.toUpperCase(),
                  style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  title,
                  style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
                ),
                pw.Text(subjectName, style: const pw.TextStyle(fontSize: 11)),
              ],
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text('Time: $durationMinutes mins', style: const pw.TextStyle(fontSize: 10)),
              pw.Text('Max Marks: ${totalMarks.toStringAsFixed(0)}', style: const pw.TextStyle(fontSize: 10)),
            ],
          ),
          pw.Divider(),
          if (instructions != null && instructions.trim().isNotEmpty) ...[
            pw.Text('Instructions: $instructions', style: const pw.TextStyle(fontSize: 10)),
            pw.SizedBox(height: 10),
          ],
          for (final sec in sections) ...[
            pw.SizedBox(height: 8),
            pw.Text(
              sec['title']?.toString() ?? 'Section',
              style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 6),
            for (final q in (sec['questions'] as List? ?? []))
              pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 8),
                child: pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Expanded(
                      child: pw.Text(
                        '- ${q['question_text'] ?? q['text'] ?? ''}',
                        style: const pw.TextStyle(fontSize: 10.5),
                      ),
                    ),
                    pw.SizedBox(width: 8),
                    pw.Text(
                      '[${q['marks'] ?? 1}M]',
                      style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
    return doc.save();
  }

  /// Generates a Student Report Card PDF.
  static Future<Uint8List> buildReportCardPdf({
    required String collegeName,
    required String examName,
    required String studentName,
    required String pinNumber,
    required double totalMarks,
    required double maxTotal,
    required double percentage,
    required String grade,
    required double? sgpa,
    required String verdict,
    required List<Map<String, dynamic>> subjects,
  }) async {
    final doc = pw.Document();
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(36),
        build: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              collegeName.toUpperCase(),
              style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
            ),
            pw.Text('OFFICIAL GRADE REPORT CARD - $examName', style: const pw.TextStyle(fontSize: 11)),
            pw.Divider(height: 20),
            pw.Text('Student Name: $studentName', style: const pw.TextStyle(fontSize: 11)),
            pw.Text('PIN Number: $pinNumber', style: const pw.TextStyle(fontSize: 11)),
            pw.SizedBox(height: 16),
            pw.TableHelper.fromTextArray(
              headers: ['Subject', 'Obtained', 'Max', 'Pass', 'Grade', 'Status'],
              data: subjects
                  .map((s) {
                    final subObj = s['subjects'] as Map<String, dynamic>?;
                    final subName = subObj != null
                        ? '${subObj['code'] ?? ''} ${subObj['name'] ?? ''}'.trim()
                        : (s['subject_name'] ?? s['subject_code'] ?? 'Subject').toString();
                    return [
                      subName,
                      s['is_absent'] == true ? 'AB' : '${s['marks_obtained'] ?? 0}',
                      '${s['max_marks'] ?? 100}',
                      '${s['pass_marks'] ?? 35}',
                      '${s['grade'] ?? '-'}',
                      s['passed'] == true ? 'PASS' : 'FAIL',
                    ];
                  })
                  .toList(),
            ),
            pw.SizedBox(height: 16),
            pw.Text(
              'Total: ${totalMarks.toStringAsFixed(1)} / ${maxTotal.toStringAsFixed(1)}   |   '
              'Percentage: ${percentage.toStringAsFixed(2)}%   |   '
              'Grade: $grade   |   '
              'SGPA: ${sgpa?.toStringAsFixed(2) ?? '-'}   |   '
              'Result: ${verdict.toUpperCase()}',
              style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold),
            ),
          ],
        ),
      ),
    );
    return doc.save();
  }

  /// Generates a Hall Ticket PDF with QR verification code.
  static Future<Uint8List> buildHallTicketPdf({
    required String collegeName,
    required String examName,
    required String studentName,
    required String pinNumber,
    required String ticketNo,
    required List<Map<String, dynamic>> schedule,
  }) async {
    final doc = pw.Document();
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(36),
        build: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(collegeName.toUpperCase(), style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
                    pw.Text('EXAMINATION HALL TICKET - $examName', style: const pw.TextStyle(fontSize: 11)),
                    pw.SizedBox(height: 6),
                    pw.Text('Student: $studentName  |  PIN: $pinNumber'),
                    pw.Text('Ticket No: $ticketNo'),
                  ],
                ),
                pw.BarcodeWidget(
                  barcode: pw.Barcode.qrCode(),
                  data: 'CATALYST-HT:$ticketNo:$pinNumber',
                  width: 64,
                  height: 64,
                ),
              ],
            ),
            pw.Divider(height: 20),
            pw.TableHelper.fromTextArray(
              headers: ['Subject', 'Date', 'Max Marks'],
              data: schedule
                  .map((s) => [
                        s['subject'] ?? 'Subject',
                        s['date'] ?? '-',
                        '${s['max_marks'] ?? 100}',
                      ])
                  .toList(),
            ),
          ],
        ),
      ),
    );
    return doc.save();
  }

  /// Generates an Official Certificate PDF with embedded QR Verification Link.
  static Future<Uint8List> buildCertificatePdf({
    required String collegeName,
    required String certificateTitle,
    required String studentName,
    required String pinNumber,
    required String serialNumber,
    required String verificationToken,
    required String issueDate,
  }) async {
    final doc = pw.Document();
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(40),
        build: (_) => pw.Container(
          padding: const pw.EdgeInsets.all(32),
          decoration: pw.BoxDecoration(
            border: pw.Border.all(width: 2),
          ),
          child: pw.Column(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              pw.Column(
                children: [
                  pw.Text(collegeName.toUpperCase(), style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
                  pw.SizedBox(height: 10),
                  pw.Text(certificateTitle.toUpperCase(), style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
                ],
              ),
              pw.Column(
                children: [
                  pw.Text('This is to certify that', style: const pw.TextStyle(fontSize: 13)),
                  pw.SizedBox(height: 8),
                  pw.Text(studentName, style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
                  pw.SizedBox(height: 6),
                  pw.Text('Bearing PIN: $pinNumber', style: const pw.TextStyle(fontSize: 13)),
                  pw.SizedBox(height: 12),
                  pw.Text(
                    'is a bonafide student / graduate of $collegeName and is awarded this official institutional record.',
                    textAlign: pw.TextAlign.center,
                    style: const pw.TextStyle(fontSize: 12),
                  ),
                ],
              ),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('Certificate No: $serialNumber', style: const pw.TextStyle(fontSize: 10)),
                      pw.Text('Issued On: $issueDate', style: const pw.TextStyle(fontSize: 10)),
                      pw.Text('Verify Token: $verificationToken', style: const pw.TextStyle(fontSize: 9)),
                    ],
                  ),
                  pw.BarcodeWidget(
                    barcode: pw.Barcode.qrCode(),
                    data: verificationToken,
                    width: 72,
                    height: 72,
                  ),
                  pw.Column(
                    children: [
                      pw.Container(width: 140, height: 1, color: PdfColors.black),
                      pw.SizedBox(height: 4),
                      pw.Text('Principal / Authorized Signatory', style: const pw.TextStyle(fontSize: 10)),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    return doc.save();
  }

  /// Generates a Student ID Card PDF with QR Code.
  static Future<Uint8List> buildStudentIdCardPdf({
    required String collegeName,
    required String studentName,
    required String pinNumber,
    String? guardianPhone,
  }) async {
    final doc = pw.Document();
    doc.addPage(
      pw.Page(
        pageFormat: const PdfPageFormat(243, 153),
        margin: const pw.EdgeInsets.all(12),
        build: (_) => pw.Container(
          padding: const pw.EdgeInsets.all(10),
          decoration: pw.BoxDecoration(border: pw.Border.all(width: 1)),
          child: pw.Row(
            children: [
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  mainAxisAlignment: pw.MainAxisAlignment.center,
                  children: [
                    pw.Text(collegeName, style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
                    pw.Divider(),
                    pw.Text(studentName, style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
                    pw.SizedBox(height: 4),
                    pw.Text('PIN: $pinNumber', style: const pw.TextStyle(fontSize: 9)),
                    if (guardianPhone != null)
                      pw.Text('Emergency: $guardianPhone', style: const pw.TextStyle(fontSize: 8)),
                  ],
                ),
              ),
              pw.BarcodeWidget(
                barcode: pw.Barcode.qrCode(),
                data: 'CATALYST-ID:$pinNumber',
                width: 48,
                height: 48,
              ),
            ],
          ),
        ),
      ),
    );
    return doc.save();
  }

  /// Generates an Official Fee Payment Receipt PDF.
  static Future<Uint8List> buildFeeReceiptPdf({
    required String collegeName,
    String? collegeAddress,
    required String receiptNumber,
    required String paymentDate,
    required String studentName,
    required String pinNumber,
    required String feeName,
    required double assignedAmount,
    required double discountAmount,
    required double amountPaid,
    required double totalPaid,
    required String paymentMode,
    String? transactionRef,
  }) async {
    final doc = pw.Document();
    final netDue = (assignedAmount - discountAmount).clamp(0, double.infinity);
    final balance = (netDue - totalPaid).clamp(0, double.infinity);

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(36),
        build: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              collegeName.toUpperCase(),
              style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
            ),
            if (collegeAddress != null && collegeAddress.trim().isNotEmpty)
              pw.Text(collegeAddress, style: const pw.TextStyle(fontSize: 10)),
            pw.Text(
              'OFFICIAL FEE PAYMENT RECEIPT',
              style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
            ),
            pw.Divider(height: 20),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('Receipt No: $receiptNumber'),
                    pw.Text('Payment Date: $paymentDate'),
                    pw.Text('Student: $studentName ($pinNumber)'),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text('Mode: ${paymentMode.toUpperCase()}'),
                    if (transactionRef != null && transactionRef.isNotEmpty)
                      pw.Text('Ref: $transactionRef'),
                  ],
                ),
              ],
            ),
            pw.SizedBox(height: 16),
            pw.TableHelper.fromTextArray(
              headers: ['Fee Component', 'Net Fee', 'Paid Now', 'Cumulative Paid', 'Balance'],
              data: [
                [
                  feeName,
                  'INR ${netDue.toStringAsFixed(2)}',
                  'INR ${amountPaid.toStringAsFixed(2)}',
                  'INR ${totalPaid.toStringAsFixed(2)}',
                  'INR ${balance.toStringAsFixed(2)}',
                ],
              ],
            ),
            pw.SizedBox(height: 24),
            pw.Text(
              'System-generated receipt verified via Catalyst Campus Registry.',
              style: const pw.TextStyle(fontSize: 9),
            ),
          ],
        ),
      ),
    );
    return doc.save();
  }

  /// Generates a Weekly Class Timetable PDF.
  static Future<Uint8List> buildTimetablePdf({
    required String collegeName,
    required String title,
    required List<Map<String, dynamic>> entries,
  }) async {
    const dayMap = {
      1: 'Monday',
      2: 'Tuesday',
      3: 'Wednesday',
      4: 'Thursday',
      5: 'Friday',
      6: 'Saturday',
    };
    final doc = pw.Document();
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(28),
        build: (_) => [
          pw.Text(
            collegeName.toUpperCase(),
            style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
          ),
          pw.Text(title, style: const pw.TextStyle(fontSize: 12)),
          pw.Divider(height: 16),
          pw.TableHelper.fromTextArray(
            headers: ['Day', 'Period', 'Timing', 'Section', 'Subject', 'Faculty', 'Room'],
            data: entries
                .map((e) => [
                      dayMap[e['day_of_week']] ?? 'Day ${e['day_of_week']}',
                      '${e['timetable_slots']?['name'] ?? ''}',
                      '${e['timetable_slots']?['start_time'] ?? ''}-${e['timetable_slots']?['end_time'] ?? ''}',
                      '${e['sections']?['name'] ?? ''}',
                      '${e['subjects']?['code'] ?? ''} ${e['subjects']?['name'] ?? ''}'.trim(),
                      '${e['faculty']?['profiles']?['full_name'] ?? ''}',
                      '${e['rooms']?['name'] ?? '-'}',
                    ])
                .toList(),
          ),
        ],
      ),
    );
    return doc.save();
  }
}
