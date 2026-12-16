import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Builds a Korrekturkarte PDF matching the paper Vorlage (KW form).
class KorrekturkartePdf {
  KorrekturkartePdf._();

  static Future<Uint8List> build({
    required String name,
    required String weekLabel,
    required List<({String label, String vonBis, bool ohnePause})> days,
    required String weekTotalLabel,
    String schicht = '',
    bool schichttausch = false,
    bool regulaer = true,
    String abteilungsleiter = '',
  }) async {
    final doc = pw.Document();
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              pw.Text(
                'Korrekturkarte',
                style: pw.TextStyle(
                  fontSize: 22,
                  fontWeight: pw.FontWeight.bold,
                ),
                textAlign: pw.TextAlign.center,
              ),
              pw.SizedBox(height: 18),
              _headerRow('Name', name, 'Woche', weekLabel),
              pw.SizedBox(height: 10),
              _headerRow(
                'Schicht',
                schicht.isEmpty ? '—' : schicht,
                'Schichttausch',
                schichttausch ? 'ja' : 'nein',
              ),
              pw.SizedBox(height: 6),
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Text(
                  'regulär: ${regulaer ? 'ja' : 'nein'}',
                  style: const pw.TextStyle(fontSize: 11),
                ),
              ),
              pw.SizedBox(height: 16),
              pw.Table(
                border: pw.TableBorder.all(width: 1),
                columnWidths: {
                  0: const pw.FlexColumnWidth(2.2),
                  1: const pw.FlexColumnWidth(4.2),
                  2: const pw.FlexColumnWidth(1.8),
                },
                children: [
                  pw.TableRow(
                    decoration:
                        const pw.BoxDecoration(color: PdfColors.grey300),
                    children: [
                      _cell('Tag', bold: true),
                      _cell('gearbeitet: von – bis', bold: true),
                      _cell(
                        'ohne Pause',
                        bold: true,
                        align: pw.TextAlign.center,
                      ),
                    ],
                  ),
                  for (final d in days)
                    pw.TableRow(
                      children: [
                        _cell(d.label),
                        _cell(d.vonBis),
                        _cell(
                          d.ohnePause ? '☑' : '☐',
                          align: pw.TextAlign.center,
                        ),
                      ],
                    ),
                ],
              ),
              pw.SizedBox(height: 14),
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(width: 1),
                ),
                child: pw.Row(
                  children: [
                    pw.Expanded(
                      child: pw.Text(
                        'Wochenarbeitszeit',
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                      ),
                    ),
                    pw.Text(
                      weekTotalLabel,
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                    ),
                  ],
                ),
              ),
              pw.Spacer(),
              pw.SizedBox(height: 28),
              pw.Text(
                'Abteilungsleiter',
                style: const pw.TextStyle(fontSize: 11),
              ),
              pw.SizedBox(height: 8),
              pw.Container(
                padding: const pw.EdgeInsets.only(bottom: 4),
                decoration: const pw.BoxDecoration(
                  border: pw.Border(bottom: pw.BorderSide(width: 0.8)),
                ),
                child: pw.Text(
                  abteilungsleiter.isEmpty ? ' ' : abteilungsleiter,
                  style: pw.TextStyle(
                    fontSize: 12,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(height: 8),
              pw.Text(
                'Erstellt mit SchichtZeit · $weekLabel · online ausgefüllt',
                style: const pw.TextStyle(
                  fontSize: 9,
                  color: PdfColors.grey700,
                ),
              ),
            ],
          );
        },
      ),
    );
    return doc.save();
  }

  static pw.Widget _headerRow(
    String aLabel,
    String aValue,
    String bLabel,
    String bValue,
  ) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.end,
      children: [
        pw.Expanded(child: _labeledLine(aLabel, aValue)),
        pw.SizedBox(width: 16),
        pw.Expanded(child: _labeledLine(bLabel, bValue)),
      ],
    );
  }

  static pw.Widget _labeledLine(String label, String value) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [
        pw.Text(label, style: const pw.TextStyle(fontSize: 10)),
        pw.SizedBox(height: 4),
        pw.Container(
          padding: const pw.EdgeInsets.only(bottom: 4),
          decoration: const pw.BoxDecoration(
            border: pw.Border(bottom: pw.BorderSide(width: 0.8)),
          ),
          child: pw.Text(
            value.isEmpty ? ' ' : value,
            style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
          ),
        ),
      ],
    );
  }

  static pw.Widget _cell(
    String text, {
    bool bold = false,
    pw.TextAlign align = pw.TextAlign.left,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      child: pw.Text(
        text,
        textAlign: align,
        style: pw.TextStyle(
          fontSize: 11,
          fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    );
  }
}
