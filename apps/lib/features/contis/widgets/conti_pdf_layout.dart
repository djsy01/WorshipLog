import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../models/conti_detail.dart';

part 'conti_pdf_header.dart';

pw.Document buildContiPdfDoc(
  ContiDetail conti,
  List<List<pw.ImageProvider>> songImages,
  List<List<String>> errorMsgs,
  pw.Font ttf,
  pw.Font ttfBold,
) {
  final doc = pw.Document(
    theme: pw.ThemeData.withFont(base: ttf, bold: ttfBold),
  );

  if (conti.songs.isEmpty) {
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (_) => pw.Center(
          child: pw.Text(
            '찬양이 없습니다.',
            style: pw.TextStyle(font: ttf, fontSize: 16),
          ),
        ),
      ),
    );
    return doc;
  }

  const borderColor = PdfColor.fromInt(0xFFD1D5DB);

  for (int i = 0; i < conti.songs.length; i++) {
    final cs = conti.songs[i];
    final bpm = cs.tempo ?? cs.song.tempo;
    final songKey = cs.key ?? cs.song.defaultKey;
    final borderSide = const pw.BorderSide(color: borderColor, width: 1);
    final songFormItems = [
      if (cs.note != null && cs.note!.isNotEmpty) cs.note!,
    ];

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        header: (_) => _buildHeader(
          conti,
          cs,
          i,
          bpm,
          songKey,
          borderColor,
          borderSide,
          songFormItems,
          ttf,
        ),
        build: (_) => _buildBody(i, songImages, errorMsgs, ttf),
      ),
    );
  }

  return doc;
}

List<pw.Widget> _buildBody(
  int i,
  List<List<pw.ImageProvider>> songImages,
  List<List<String>> errorMsgs,
  pw.Font ttf,
) {
  final widgets = <pw.Widget>[];

  if (errorMsgs[i].isNotEmpty) {
    widgets.add(
      pw.Container(
        margin: const pw.EdgeInsets.only(bottom: 8),
        padding: const pw.EdgeInsets.all(8),
        decoration: pw.BoxDecoration(
          color: PdfColors.red50,
          border: pw.Border.all(color: PdfColors.red200),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: errorMsgs[i]
              .map(
                (err) => pw.Text(
                  err,
                  style: pw.TextStyle(
                    font: ttf,
                    fontSize: 10,
                    color: PdfColors.red600,
                  ),
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  if (songImages[i].isEmpty && errorMsgs[i].isEmpty) {
    widgets.add(
      pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 12),
        child: pw.Text(
          '(이 곡은 등록된 악보가 없습니다.)',
          style: pw.TextStyle(
            font: ttf,
            fontSize: 11,
            color: PdfColors.grey500,
          ),
        ),
      ),
    );
  }

  for (final img in songImages[i]) {
    widgets.add(
      pw.Container(
        alignment: pw.Alignment.center,
        constraints: const pw.BoxConstraints(maxHeight: 650),
        width: double.infinity,
        margin: const pw.EdgeInsets.only(top: 8, bottom: 20),
        child: pw.Image(img, fit: pw.BoxFit.contain),
      ),
    );
  }

  return widgets;
}

pw.Widget _cell(pw.Widget child, {bool center = false, double hPad = 8}) =>
    pw.Container(
      padding: pw.EdgeInsets.symmetric(horizontal: hPad, vertical: 4),
      alignment: center ? pw.Alignment.center : pw.Alignment.centerLeft,
      child: child,
    );
