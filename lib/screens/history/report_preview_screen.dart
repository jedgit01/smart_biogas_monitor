import 'package:material_ui/material_ui.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

import '../../models/sensor_history.dart';
import '../../services/sensor_report_service.dart';
import '../../theme/app_colors.dart';

class ReportPreviewScreen extends StatelessWidget {
  final List<BiogasSensor> sensors;
  final Map<String, List<SensorReading>> readingsBySensor;
  final String reportingPeriod;
  final DateTime reportDate;
  final BiogasSensor? onlySensor;

  const ReportPreviewScreen({
    super.key,
    required this.sensors,
    required this.readingsBySensor,
    required this.reportingPeriod,
    required this.reportDate,
    this.onlySensor,
  });

  @override
  Widget build(BuildContext context) {
    AppColors.syncBrightness(context);
    final reportName = onlySensor == null
        ? 'smart-biogas-sensor-report.pdf'
        : 'smart-biogas-${onlySensor!.id}-report.pdf';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Report Preview')),
      body: PdfPreview(
        build: (pageFormat) => SensorReportService.generatePdf(
          sensors: sensors,
          readingsBySensor: readingsBySensor,
          reportingPeriod: reportingPeriod,
          reportDate: reportDate,
          pageFormat: pageFormat,
          onlySensor: onlySensor,
        ),
        initialPageFormat: PdfPageFormat.a4,
        pdfFileName: reportName,
        allowPrinting: true,
        allowSharing: true,
        canDebug: false,
        maxPageWidth: 760,
        loadingWidget: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        onError: (context, error) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Unable to preview this report: $error',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.danger),
            ),
          ),
        ),
        onPrintError: (context, error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Unable to print this report: $error')),
          );
        },
      ),
    );
  }
}
