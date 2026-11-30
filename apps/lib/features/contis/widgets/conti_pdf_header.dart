part of 'conti_pdf_layout.dart';

pw.Widget _buildHeader(
  ContiDetail conti,
  ContiSongItem cs,
  int i,
  int? bpm,
  String? songKey,
  PdfColor borderColor,
  pw.BorderSide borderSide,
  List<String> songFormItems,
  pw.Font ttf,
) {
  const purple = PdfColor.fromInt(0xFF7C3AED);
  const dark = PdfColor.fromInt(0xFF333333);
  final titleText = cs.song.artist != null && cs.song.artist!.isNotEmpty
      ? '${cs.song.title} - ${cs.song.artist}'
      : cs.song.title;

  return pw.Column(
    mainAxisSize: pw.MainAxisSize.min,
    children: [
      pw.Container(
        alignment: pw.Alignment.center,
        margin: const pw.EdgeInsets.only(bottom: 10),
        child: pw.Column(
          children: [
            pw.Text(
              conti.title,
              style: pw.TextStyle(
                font: ttf,
                fontSize: 18,
                fontWeight: pw.FontWeight.bold,
                color: const PdfColor.fromInt(0xFF111111),
              ),
            ),
            if (conti.worshipDate != null) ...[
              pw.SizedBox(height: 2),
              pw.Text(
                '${conti.worshipDate!.year}년 ${conti.worshipDate!.month}월 ${conti.worshipDate!.day}일',
                style: pw.TextStyle(font: ttf, fontSize: 13, color: purple),
              ),
            ],
          ],
        ),
      ),
      pw.Table(
        border: pw.TableBorder.all(color: borderColor, width: 1),
        columnWidths: const {
          0: pw.FixedColumnWidth(68),
          1: pw.FlexColumnWidth(),
          2: pw.FixedColumnWidth(40),
          3: pw.FixedColumnWidth(45),
          4: pw.FixedColumnWidth(55),
          5: pw.FixedColumnWidth(75),
        },
        children: [
          pw.TableRow(
            children: [
              _cell(
                pw.Text(
                  '${i + 1}번',
                  style: pw.TextStyle(
                    font: ttf,
                    fontSize: 12,
                    fontWeight: pw.FontWeight.bold,
                    color: purple,
                  ),
                ),
                center: true,
                hPad: 4,
              ),
              _cell(
                pw.Text(
                  titleText,
                  style: pw.TextStyle(
                    font: ttf,
                    fontSize: 13,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              _cell(
                pw.Text(
                  'Key',
                  style: pw.TextStyle(
                    font: ttf,
                    fontSize: 12,
                    fontWeight: pw.FontWeight.bold,
                    color: purple,
                  ),
                ),
                center: true,
                hPad: 4,
              ),
              _cell(
                pw.Text(
                  (songKey != null && songKey.isNotEmpty) ? songKey : '-',
                  style: pw.TextStyle(font: ttf, fontSize: 12, color: dark),
                ),
                center: true,
                hPad: 4,
              ),
              _cell(
                pw.Text(
                  'tempo',
                  style: pw.TextStyle(
                    font: ttf,
                    fontSize: 12,
                    fontWeight: pw.FontWeight.bold,
                    color: purple,
                  ),
                ),
                center: true,
                hPad: 4,
              ),
              _cell(
                pw.Text(
                  bpm != null ? '$bpm BPM' : '-',
                  style: pw.TextStyle(font: ttf, fontSize: 12, color: dark),
                ),
                center: true,
              ),
            ],
          ),
        ],
      ),
      if (songFormItems.isNotEmpty)
        pw.Table(
          border: pw.TableBorder(
            left: borderSide,
            right: borderSide,
            bottom: borderSide,
            verticalInside: borderSide,
          ),
          columnWidths: const {
            0: pw.FixedColumnWidth(68),
            1: pw.FlexColumnWidth(),
          },
          children: [
            pw.TableRow(
              children: [
                _cell(
                  pw.Text(
                    '송폼',
                    style: pw.TextStyle(
                      font: ttf,
                      fontSize: 12,
                      fontWeight: pw.FontWeight.bold,
                      color: purple,
                    ),
                  ),
                  center: true,
                ),
                _cell(
                  pw.Text(
                    songFormItems.join('  |  '),
                    style: pw.TextStyle(font: ttf, fontSize: 15, color: dark),
                  ),
                ),
              ],
            ),
          ],
        ),
      pw.SizedBox(height: 8),
    ],
  );
}
