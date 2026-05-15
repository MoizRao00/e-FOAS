import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../models/letter_model.dart';
import '../../models/note_model.dart';

class PdfGenerator {
  static Future<void> generateNoteSheet(LetterModel letter, List<NoteModel> notes) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            // Header
            pw.Header(
              level: 0,
              child: pw.Column(
                children: [
                  pw.Text('GOVERNMENT OF THE PUNJAB', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16)),
                  pw.Text('e-Filing & Office Automation System (e-FOAS)', style: pw.TextStyle(fontSize: 12)),
                  pw.SizedBox(height: 10),
                  pw.Divider(),
                ],
              ),
            ),
            
            // Letter Info
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('Diary No: ${letter.diaryNumber}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                pw.Text('Date: ${DateFormat('dd-MM-yyyy').format(letter.createdAt)}'),
              ],
            ),
            pw.SizedBox(height: 10),
            pw.Text('Subject: ${letter.subject}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
            pw.SizedBox(height: 20),
            
            // Content Label
            pw.Text('NOTE SHEET', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, decoration: pw.TextDecoration.underline)),
            pw.SizedBox(height: 10),

            // Notes
            ...notes.reversed.map((note) {
              return pw.Container(
                margin: const pw.EdgeInsets.only(bottom: 20),
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey300),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(note.content, style: const pw.TextStyle(fontSize: 12)),
                    pw.SizedBox(height: 10),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.end,
                      children: [
                        pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.end,
                          children: [
                            pw.Text(note.createdByName, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                            pw.Text(note.createdByRole.toUpperCase(), style: const pw.TextStyle(fontSize: 10)),
                            pw.Text(DateFormat('dd MMM yyyy, HH:mm').format(note.createdAt), style: const pw.TextStyle(fontSize: 10)),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
          ];
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
  }
}
