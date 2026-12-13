import 'dart:convert';
import 'dart:typed_data';

import 'package:catalyst/core/services/pdf_generator_service.dart';
import 'package:flutter_test/flutter_test.dart';

bool _startsWithPdfHeader(Uint8List bytes) {
  if (bytes.length < 5) return false;
  return ascii.decode(bytes.sublist(0, 5), allowInvalid: true) == '%PDF-';
}

void main() {
  group('CatalystPdfService deterministic exports', () {
    test('generates valid PDF sheets for 20, 50, and 100 question OMR layouts',
        () async {
      for (final qCount in [20, 50, 100]) {
        final bytes = await CatalystPdfService.buildOmrSheetPdf(
          collegeName: 'Godavari Global University',
          examTitle: 'Midterm Assessment',
          subjectName: 'CS301 Data Structures',
          questionCount: qCount,
          optionCount: qCount == 100 ? 5 : 4,
          pinDigits: 10,
        );
        expect(bytes.lengthInBytes, greaterThan(2000));
        expect(_startsWithPdfHeader(bytes), isTrue);
      }
    });

    test('generates Report Card, Hall Ticket, Certificate, Paper, and ID Card PDFs',
        () async {
      final reportBytes = await CatalystPdfService.buildReportCardPdf(
        collegeName: 'Godavari Global University',
        examName: 'Semester End Exam',
        studentName: 'Aarav Sharma',
        pinNumber: '24GGU001',
        totalMarks: 265,
        maxTotal: 300,
        percentage: 88.33,
        grade: 'A+',
        sgpa: 9.1,
        verdict: 'pass',
        subjects: const [
          {
            'subject_name': 'Algorithms',
            'marks_obtained': 91,
            'max_marks': 100,
            'pass_marks': 35,
            'grade': 'O',
            'passed': true,
          },
        ],
      );
      expect(_startsWithPdfHeader(reportBytes), isTrue);

      final hallBytes = await CatalystPdfService.buildHallTicketPdf(
        collegeName: 'Godavari Global University',
        examName: 'Semester End Exam',
        studentName: 'Aarav Sharma',
        pinNumber: '24GGU001',
        ticketNo: 'HT-24GGU001',
        schedule: const [
          {'subject': 'CS301 Algorithms', 'date': '2026-12-20', 'max_marks': 100},
        ],
      );
      expect(_startsWithPdfHeader(hallBytes), isTrue);

      final certBytes = await CatalystPdfService.buildCertificatePdf(
        collegeName: 'Godavari Global University',
        certificateTitle: 'Bonafide Certificate',
        studentName: 'Aarav Sharma',
        pinNumber: '24GGU001',
        serialNumber: 'CERT-2026-0001',
        verificationToken: 'verify-abc123xyz',
        issueDate: '2026-12-13',
      );
      expect(_startsWithPdfHeader(certBytes), isTrue);

      final paperBytes = await CatalystPdfService.buildQuestionPaperPdf(
        collegeName: 'Godavari Global University',
        title: 'Midterm Paper',
        subjectName: 'CS301 Algorithms',
        durationMinutes: 90,
        totalMarks: 50,
        instructions: 'Answer any five questions.',
        sections: const [
          {
            'title': 'Section A',
            'questions': [
              {'text': 'Explain Dijkstra shortest path algorithm.', 'marks': '10'},
            ],
          }
        ],
      );
      expect(_startsWithPdfHeader(paperBytes), isTrue);

      final idBytes = await CatalystPdfService.buildStudentIdCardPdf(
        collegeName: 'Godavari Global University',
        studentName: 'Aarav Sharma',
        pinNumber: '24GGU001',
        guardianPhone: '+91 9876543210',
      );
      expect(_startsWithPdfHeader(idBytes), isTrue);

      final receiptBytes = await CatalystPdfService.buildFeeReceiptPdf(
        collegeName: 'Godavari Global University',
        collegeAddress: 'NH-16 Chaitanya Knowledge City',
        receiptNumber: 'REC-2026-0042',
        paymentDate: '2026-12-13',
        studentName: 'Aarav Sharma',
        pinNumber: '24GGU001',
        feeName: 'B.Tech Tuition Term 1',
        assignedAmount: 55000,
        discountAmount: 5000,
        amountPaid: 30000,
        totalPaid: 45000,
        paymentMode: 'upi',
        transactionRef: 'UPI44291038',
      );
      expect(_startsWithPdfHeader(receiptBytes), isTrue);

      final timetableBytes = await CatalystPdfService.buildTimetablePdf(
        collegeName: 'Godavari Global University',
        title: 'Weekly Class Timetable',
        entries: const [
          {
            'day_of_week': 1,
            'timetable_slots': {'start_time': '09:00', 'end_time': '09:50'},
            'subjects': {'code': 'CS301', 'name': 'Algorithms'},
            'sections': {
              'name': 'A',
              'classes': {'name': 'CSE Sem 3'}
            },
            'rooms': {'name': 'B-204'},
          },
        ],
      );
      expect(_startsWithPdfHeader(timetableBytes), isTrue);
    });
  });
}
