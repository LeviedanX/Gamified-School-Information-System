// ignore_for_file: unused_import

import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/siswa.dart';
import '../models/nilai.dart';

class PdfService {
  Future<void> generateRapor(Siswa siswa, List<Nilai> nilaiList) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Center(
                child: pw.Text(
                  'RAPOR HASIL BELAJAR',
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(height: 20),

              // Info Siswa
              pw.Row(
                children: [
                  pw.Text(
                    'Nama: ${siswa.nama}',
                    style: const pw.TextStyle(fontSize: 14),
                  ),
                  pw.Spacer(),
                  pw.Text(
                    'NIS: ${siswa.nis}',
                    style: const pw.TextStyle(fontSize: 14),
                  ),
                ],
              ),
              pw.Text(
                'Kelas: ${siswa.kelas} - ${siswa.jurusan}',
                style: const pw.TextStyle(fontSize: 14),
              ),
              pw.Divider(thickness: 2),
              pw.SizedBox(height: 10),

              // Tabel Nilai
              // ignore: deprecated_member_use
              pw.Table.fromTextArray(
                context: context,
                headerStyle: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.white,
                ),
                headerDecoration: const pw.BoxDecoration(
                  color: PdfColors.blue800,
                ),
                cellAlignment: pw.Alignment.center,
                data: <List<String>>[
                  <String>[
                    'Subject',
                    'Task',
                    'Mid',
                    'End',
                    'Final Score',
                    'Predicate',
                  ],
                  ...nilaiList.map(
                    (n) => [
                      n.mapel,
                      n.tugas.toString(),
                      n.uts.toString(),
                      n.uas.toString(),
                      n.nilaiAkhir.toStringAsFixed(1),
                      n.predikat,
                    ],
                  ),
                ],
              ),

              pw.Spacer(),
              pw.Text(
                'Dicetak pada: ${DateTime.now().toString().substring(0, 16)}',
                style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey),
              ),
            ],
          );
        },
      ),
    );

    // Tampilkan Preview & Print
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }
}
