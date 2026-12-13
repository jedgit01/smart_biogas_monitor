import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/sensor_history.dart';

class SensorReportService {
  const SensorReportService._();

  static Future<Uint8List> generatePdf({
    required List<BiogasSensor> sensors,
    required Map<String, List<SensorReading>> readingsBySensor,
    required String reportingPeriod,
    required DateTime reportDate,
    required PdfPageFormat pageFormat,
    BiogasSensor? onlySensor,
  }) async {
    final document = pw.Document();
    final reportSensors = onlySensor == null ? sensors : [onlySensor];

    document.addPage(
      pw.MultiPage(
        pageFormat: pageFormat,
        margin: const pw.EdgeInsets.all(32),
        footer: (context) => pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text(
            'Page ${context.pageNumber} of ${context.pagesCount}',
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
          ),
        ),
        build: (context) => [
          pw.Text(
            'Smart Biogas Monitor – Sensor Monitoring Report',
            style: pw.TextStyle(
              fontSize: 19,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.green900,
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Text('Reporting period: $reportingPeriod'),
          pw.Text('Report date: ${_formatDate(reportDate)}'),
          pw.SizedBox(height: 20),
          for (final sensor in reportSensors) ...[
            pw.Text(
              sensor.name,
              style: pw.TextStyle(
                fontSize: 14,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.green800,
              ),
            ),
            pw.SizedBox(height: 4),
            pw.Text('Unit: ${sensor.unit}'),
            pw.SizedBox(height: 8),
            _buildSensorTable(sensor, readingsBySensor[sensor.id] ?? const []),
            pw.SizedBox(height: 18),
          ],
        ],
      ),
    );

    return document.save();
  }

  static pw.Widget _buildSensorTable(
    BiogasSensor sensor,
    List<SensorReading> readings,
  ) {
    if (readings.isEmpty) {
      return pw.Container(
        width: double.infinity,
        padding: const pw.EdgeInsets.all(10),
        decoration: pw.BoxDecoration(
          color: PdfColors.grey100,
          border: pw.Border.all(color: PdfColors.grey300),
        ),
        child: pw.Text(
          'No Data Available',
          style: const pw.TextStyle(color: PdfColors.grey700),
        ),
      );
    }

    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
      columnWidths: const {
        0: pw.FlexColumnWidth(1.7),
        1: pw.FlexColumnWidth(0.9),
        2: pw.FlexColumnWidth(0.7),
        3: pw.FlexColumnWidth(1.15),
        4: pw.FlexColumnWidth(1.25),
      },
      children: [
        _tableRow([
          'Sensor',
          'Value',
          'Unit',
          'Date',
          'Timestamp',
        ], header: true),
        for (final reading in readings)
          _tableRow([
            sensor.name,
            _formatValue(reading.value),
            reading.unit,
            _formatDate(reading.timestamp),
            _formatTime(reading.timestamp),
          ]),
      ],
    );
  }

  static pw.TableRow _tableRow(List<String> cells, {bool header = false}) {
    return pw.TableRow(
      decoration: header
          ? const pw.BoxDecoration(color: PdfColors.green50)
          : null,
      children: cells
          .map(
            (cell) => pw.Padding(
              padding: const pw.EdgeInsets.symmetric(
                horizontal: 5,
                vertical: 6,
              ),
              child: pw.Text(
                cell,
                style: pw.TextStyle(
                  fontSize: 8,
                  fontWeight: header
                      ? pw.FontWeight.bold
                      : pw.FontWeight.normal,
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  static String _formatDate(DateTime timestamp) {
    final date = timestamp.toLocal();
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  static String _formatTime(DateTime timestamp) {
    final date = timestamp.toLocal();
    return '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}:'
        '${date.second.toString().padLeft(2, '0')}';
  }

  static String _formatValue(double value) {
    if (value == value.roundToDouble()) return value.toStringAsFixed(0);
    return value
        .toStringAsFixed(2)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }
}
