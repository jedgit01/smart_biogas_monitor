import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/equipment_history.dart';
import '../../models/sensor_history.dart';
import '../../services/sensor_history_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/connection_status_badge.dart';
import 'report_preview_screen.dart';
import 'report_selection_dialog.dart';

class HistoryScreen extends StatefulWidget {
  final SensorHistoryRepository? historyRepository;

  const HistoryScreen({super.key, this.historyRepository});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  static const _periods = ['Daily', 'Weekly', 'Monthly'];

  late final SensorHistoryRepository _historyService;
  String? _expandedSectionId;
  String _selectedPeriod = 'Daily';
  DateTime _selectedDate = DateTime.now();
  bool _isPrinting = false;

  @override
  void initState() {
    super.initState();
    _historyService =
        widget.historyRepository ?? LocalMockSensorHistoryRepository.instance;
  }

  (DateTime, DateTime) get _selectedRange {
    switch (_selectedPeriod) {
      case 'Weekly':
        final start = DateTime(
          _selectedDate.year,
          _selectedDate.month,
          _selectedDate.day - (_selectedDate.weekday - 1),
        );
        return (start, start.add(const Duration(days: 7)));
      case 'Monthly':
        final start = DateTime(_selectedDate.year, _selectedDate.month);
        return (start, DateTime(_selectedDate.year, _selectedDate.month + 1));
      default:
        final start = DateTime(
          _selectedDate.year,
          _selectedDate.month,
          _selectedDate.day,
        );
        return (start, start.add(const Duration(days: 1)));
    }
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: ColorScheme.light(
            primary: AppColors.primary,
            onPrimary: Colors.white,
            surface: AppColors.surface,
            onSurface: AppColors.textPrimary,
          ),
        ),
        child: child!,
      ),
    );

    if (picked == null || !mounted) return;
    setState(() => _selectedDate = picked);
  }

  Future<void> _selectReportType() async {
    if (_isPrinting) return;

    final selection = await showReportSelectionDialog(context);
    if (selection == null || !mounted) return;

    await _generateReport(
      period: _periodName(selection.period),
      date: selection.date,
    );
  }

  Future<void> _generateReport({
    required String period,
    required DateTime date,
    BiogasSensor? sensor,
  }) async {
    final service = _historyService;
    if (_isPrinting) return;

    setState(() => _isPrinting = true);
    try {
      final (start, end) = _rangeFor(period, date);
      final sensors = sensor == null ? BiogasSensor.all : [sensor];
      final readings = await Future.wait(
        sensors.map(
          (item) =>
              service.getHistory(sensorId: item.id, start: start, end: end),
        ),
      );
      final readingsBySensor = <String, List<SensorReading>>{
        for (var index = 0; index < sensors.length; index++)
          sensors[index].id: readings[index],
      };

      if (!mounted) return;
      await Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => ReportPreviewScreen(
            sensors: sensors,
            readingsBySensor: readingsBySensor,
            reportingPeriod: _reportingPeriodLabel(period, date),
            reportDate: DateTime.now(),
            onlySensor: sensor,
          ),
        ),
      );
    } on Exception {
      _showReportError(
        'Unable to generate the local report. Please try again.',
      );
    } finally {
      if (mounted) setState(() => _isPrinting = false);
    }
  }

  void _showReportError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    AppColors.syncBrightness(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('History')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Text(
              'Sensor History',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Select a sensor to view its readings and trends.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 18),
            const _DashboardNotice(
              icon: Icons.info_outline_rounded,
              message: 'Local mock history — sample records only; no database synchronization.',
            ),
            const SizedBox(height: 16),
            _buildPeriodSelector(),
            const SizedBox(height: 8),
            _buildDateSelector(),
            const SizedBox(height: 10),
            _buildPrintButton(),
            const SizedBox(height: 20),
            ...BiogasSensor.all.map(
              (sensor) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _SensorHistoryCard(
                  key: ValueKey(sensor.id),
                  sensor: sensor,
                  historyService: _historyService,
                  selectedPeriod: _selectedPeriod,
                  selectedDate: _selectedDate,
                  expanded: _expandedSectionId == sensor.id,
                  isPrinting: _isPrinting,
                  onToggle: () => setState(() {
                    _expandedSectionId = _expandedSectionId == sensor.id
                        ? null
                        : sensor.id;
                  }),
                  onPrintSensor: () => _generateReport(
                    period: _selectedPeriod,
                    date: _selectedDate,
                    sensor: sensor,
                  ),
                ),
              ),
            ),
            ...MonitoredEquipment.all.map(
              (equipment) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _EquipmentHistoryCard(
                  key: ValueKey(equipment.id),
                  equipment: equipment,
                  historyService: _historyService,
                  selectedPeriod: _selectedPeriod,
                  selectedDate: _selectedDate,
                  expanded: _expandedSectionId == equipment.id,
                  onToggle: () => setState(() {
                    _expandedSectionId = _expandedSectionId == equipment.id
                        ? null
                        : equipment.id;
                  }),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPeriodSelector() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: _periods.map((period) {
          final selected = _selectedPeriod == period;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedPeriod = period),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 11),
                decoration: BoxDecoration(
                  color: selected ? AppColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Text(
                  period,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: selected ? Colors.white : AppColors.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildDateSelector() {
    return Row(
      children: [
        Expanded(
          child: Text(
            _periodDescription,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
        ),
        TextButton.icon(
          onPressed: _selectDate,
          icon: const Icon(Icons.calendar_month_rounded, size: 18),
          label: const Text('Choose date'),
          style: TextButton.styleFrom(foregroundColor: AppColors.primary),
        ),
      ],
    );
  }

  Widget _buildPrintButton() {
    return OutlinedButton.icon(
      onPressed: _isPrinting ? null : _selectReportType,
      icon: _isPrinting
          ? const SizedBox(
              width: 17,
              height: 17,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.print_rounded),
      label: Text(_isPrinting ? 'Preparing report…' : 'Print Report'),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        side: BorderSide(color: AppColors.primary),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
      ),
    );
  }

  String _reportingPeriodLabel(String period, DateTime date) {
    final (start, end) = _rangeFor(period, date);
    final lastDay = end.subtract(const Duration(days: 1));
    switch (period) {
      case 'Weekly':
        return 'Weekly: ${_formatDate(start)} – ${_formatDate(lastDay)}';
      case 'Monthly':
        return 'Monthly: ${_monthName(start.month)} ${start.year}';
      default:
        return 'Daily: ${_formatDate(start)}';
    }
  }

  String get _periodDescription {
    final (start, end) = _selectedRange;
    final lastDay = end.subtract(const Duration(days: 1));
    switch (_selectedPeriod) {
      case 'Weekly':
        return 'Week of ${_formatDate(start)} – ${_formatDate(lastDay)}';
      case 'Monthly':
        return '${_monthName(start.month)} ${start.year}';
      default:
        return _formatDate(start);
    }
  }
}

class _SensorHistoryCard extends StatefulWidget {
  final BiogasSensor sensor;
  final SensorHistoryRepository historyService;
  final String selectedPeriod;
  final DateTime selectedDate;
  final bool expanded;
  final bool isPrinting;
  final VoidCallback onToggle;
  final VoidCallback onPrintSensor;

  const _SensorHistoryCard({
    super.key,
    required this.sensor,
    required this.historyService,
    required this.selectedPeriod,
    required this.selectedDate,
    required this.expanded,
    required this.isPrinting,
    required this.onToggle,
    required this.onPrintSensor,
  });

  @override
  State<_SensorHistoryCard> createState() => _SensorHistoryCardState();
}

class _SensorHistoryCardState extends State<_SensorHistoryCard> {
  Stream<SensorReading?>? _latestStream;
  Stream<List<SensorReading>>? _historyStream;
  final Set<DateTime> _selectedReadings = <DateTime>{};

  @override
  void initState() {
    super.initState();
    _latestStream = widget.historyService.watchLatest(widget.sensor.id);
    _refreshHistoryStream();
  }

  @override
  void didUpdateWidget(covariant _SensorHistoryCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.historyService != widget.historyService) {
      _latestStream = widget.historyService.watchLatest(widget.sensor.id);
    }
    if (oldWidget.selectedPeriod != widget.selectedPeriod ||
        oldWidget.selectedDate != widget.selectedDate ||
        oldWidget.expanded != widget.expanded ||
        oldWidget.historyService != widget.historyService) {
      _selectedReadings.clear();
      _refreshHistoryStream();
    }
  }

  Future<void> _deleteSelectedReadings(List<SensorReading> readings) async {
    if (_selectedReadings.isEmpty) return;
    final timestamps = List<DateTime>.from(_selectedReadings);
    await widget.historyService.deleteSensorReadings(
      sensorId: widget.sensor.id,
      timestamps: timestamps,
    );
    if (!mounted) return;
    setState(() {
      _selectedReadings.clear();
      _refreshHistoryStream();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${timestamps.length} selected history ${timestamps.length == 1 ? 'record' : 'records'} deleted',
        ),
      ),
    );
  }

  void _refreshHistoryStream() {
    final service = widget.historyService;
    if (!widget.expanded) {
      _historyStream = null;
      return;
    }

    final (start, end) = _rangeFor(widget.selectedPeriod, widget.selectedDate);
    _historyStream = service.watchHistory(
      sensorId: widget.sensor.id,
      start: start,
      end: end,
    );
  }

  @override
  Widget build(BuildContext context) {
    AppColors.syncBrightness(context);
    final description = _sensorDescription(widget.sensor);
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(17),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 9,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            InkWell(
              onTap: widget.onToggle,
              borderRadius: BorderRadius.circular(17),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        widget.sensor.icon,
                        color: AppColors.primary,
                        size: 25,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.sensor.name,
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const ConnectionStatusBadge(
                            status: DeviceConnectionStatus.disconnected,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            description,
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(height: 7),
                          _buildLatestValue(),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    AnimatedRotation(
                      turns: widget.expanded ? 0.5 : 0,
                      duration: const Duration(milliseconds: 220),
                      child: Icon(
                        Icons.expand_more_rounded,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeInOut,
              alignment: Alignment.topCenter,
              child: widget.expanded
                  ? _buildExpandedContent()
                  : const SizedBox(width: double.infinity, height: 0),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLatestValue() {
    final stream = _latestStream;
    if (stream == null) {
      return const _StatusText('No Data Available');
    }

    return StreamBuilder<SensorReading?>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const _StatusText(
            'Unable to load latest reading',
            isError: true,
          );
        }
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const _StatusText(
            'Loading latest reading…',
            showProgress: true,
          );
        }
        final reading = snapshot.data;
        if (reading == null) return const _StatusText('No Data Available');
        return Text(
          'Latest: ${_formatValue(reading.value)} ${reading.unit}',
          style: TextStyle(
            color: AppColors.primaryDark,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        );
      },
    );
  }

  Widget _buildExpandedContent() {
    final stream = _historyStream;
    if (stream == null) {
      return _ExpandedSensorHistory(
        sensor: widget.sensor,
        readings: const [],
        selectedPeriod: widget.selectedPeriod,
        isPrinting: widget.isPrinting,
        onPrint: widget.onPrintSensor,
        selectedReadings: _selectedReadings,
        onToggleReading: (_) {},
        onSelectAll: (_) {},
        onDeleteSelected: () {},
      );
    }

    return StreamBuilder<List<SensorReading>>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _InlineMessage(
            icon: Icons.error_outline_rounded,
            title: 'Unable to load history',
            message: 'Unable to load local sample readings. Please retry.',
            action: TextButton.icon(
              onPressed: () => setState(_refreshHistoryStream),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
            ),
          );
        }
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return _ExpandedSensorHistory(
            sensor: widget.sensor,
            readings: const [],
            selectedPeriod: widget.selectedPeriod,
            isPrinting: widget.isPrinting,
            onPrint: widget.onPrintSensor,
            isLoading: true,
            selectedReadings: _selectedReadings,
            onToggleReading: (_) {},
            onSelectAll: (_) {},
            onDeleteSelected: () {},
          );
        }

        final readings = snapshot.data ?? const <SensorReading>[];
        return _ExpandedSensorHistory(
          sensor: widget.sensor,
          readings: readings,
          selectedPeriod: widget.selectedPeriod,
          isPrinting: widget.isPrinting,
          onPrint: widget.onPrintSensor,
          selectedReadings: _selectedReadings,
          onToggleReading: (timestamp) => setState(() {
            if (_selectedReadings.contains(timestamp)) {
              _selectedReadings.remove(timestamp);
            } else {
              _selectedReadings.add(timestamp);
            }
          }),
          onSelectAll: (selectAll) => setState(() {
            if (selectAll) {
              _selectedReadings
                ..clear()
                ..addAll(readings.map((reading) => reading.timestamp));
            } else {
              _selectedReadings.clear();
            }
          }),
          onDeleteSelected: () => _deleteSelectedReadings(readings),
        );
      },
    );
  }
}

class _EquipmentHistoryCard extends StatefulWidget {
  final MonitoredEquipment equipment;
  final SensorHistoryRepository historyService;
  final String selectedPeriod;
  final DateTime selectedDate;
  final bool expanded;
  final VoidCallback onToggle;

  const _EquipmentHistoryCard({
    super.key,
    required this.equipment,
    required this.historyService,
    required this.selectedPeriod,
    required this.selectedDate,
    required this.expanded,
    required this.onToggle,
  });

  @override
  State<_EquipmentHistoryCard> createState() => _EquipmentHistoryCardState();
}

class _EquipmentHistoryCardState extends State<_EquipmentHistoryCard> {
  Stream<List<EquipmentEvent>>? _eventsStream;
  final Set<DateTime> _selectedEvents = <DateTime>{};

  @override
  void initState() {
    super.initState();
    _refreshEventsStream();
  }

  @override
  void didUpdateWidget(covariant _EquipmentHistoryCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedPeriod != widget.selectedPeriod ||
        oldWidget.selectedDate != widget.selectedDate ||
        oldWidget.expanded != widget.expanded ||
        oldWidget.historyService != widget.historyService) {
      _selectedEvents.clear();
      _refreshEventsStream();
    }
  }

  Future<void> _deleteSelectedEvents(List<EquipmentEvent> events) async {
    if (_selectedEvents.isEmpty) return;
    final timestamps = List<DateTime>.from(_selectedEvents);
    await widget.historyService.deleteEquipmentEvents(
      equipment: widget.equipment,
      timestamps: timestamps,
    );
    if (!mounted) return;
    setState(() {
      _selectedEvents.clear();
      _refreshEventsStream();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${timestamps.length} selected history ${timestamps.length == 1 ? 'record' : 'records'} deleted',
        ),
      ),
    );
  }

  void _refreshEventsStream() {
    final service = widget.historyService;
    if (!widget.expanded) {
      _eventsStream = null;
      return;
    }

    final (start, end) = _rangeFor(widget.selectedPeriod, widget.selectedDate);
    _eventsStream = service.watchEquipmentHistory(
      equipment: widget.equipment,
      start: start,
      end: end,
    );
  }

  @override
  Widget build(BuildContext context) {
    AppColors.syncBrightness(context);
    final equipment = widget.equipment;
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(17),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 9,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            InkWell(
              onTap: widget.onToggle,
              borderRadius: BorderRadius.circular(17),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        equipment.icon,
                        color: AppColors.primary,
                        size: 25,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            equipment.name,
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const ConnectionStatusBadge(
                            status: DeviceConnectionStatus.disconnected,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Activity · ${equipment.activeState} / '
                            '${equipment.inactiveState}',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    AnimatedRotation(
                      turns: widget.expanded ? 0.5 : 0,
                      duration: const Duration(milliseconds: 220),
                      child: Icon(
                        Icons.expand_more_rounded,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeInOut,
              alignment: Alignment.topCenter,
              child: widget.expanded
                  ? _buildExpandedContent()
                  : const SizedBox(width: double.infinity, height: 0),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExpandedContent() {
    final stream = _eventsStream;
    if (stream == null) {
      return _ExpandedEquipmentHistory(
        equipment: widget.equipment,
        events: const [],
        selectedPeriod: widget.selectedPeriod,
        selectedDate: widget.selectedDate,
        selectedEvents: _selectedEvents,
        onToggleEvent: (_) {},
        onSelectAll: (_) {},
        onDeleteSelected: () {},
      );
    }

    return StreamBuilder<List<EquipmentEvent>>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _InlineMessage(
            icon: Icons.error_outline_rounded,
            title: 'Unable to load equipment activity',
            message: 'Unable to load local equipment samples. Please retry.',
            action: TextButton.icon(
              onPressed: () => setState(_refreshEventsStream),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
            ),
          );
        }

        final isLoading =
            snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData;
        return _ExpandedEquipmentHistory(
          equipment: widget.equipment,
          events: snapshot.data ?? const [],
          selectedPeriod: widget.selectedPeriod,
          selectedDate: widget.selectedDate,
          isLoading: isLoading,
          selectedEvents: _selectedEvents,
          onToggleEvent: (timestamp) => setState(() {
            if (_selectedEvents.contains(timestamp)) {
              _selectedEvents.remove(timestamp);
            } else {
              _selectedEvents.add(timestamp);
            }
          }),
          onSelectAll: (selectAll) => setState(() {
            if (selectAll) {
              _selectedEvents
                ..clear()
                ..addAll(
                  (snapshot.data ?? const <EquipmentEvent>[]).map(
                    (event) => event.timestamp,
                  ),
                );
            } else {
              _selectedEvents.clear();
            }
          }),
          onDeleteSelected: () =>
              _deleteSelectedEvents(snapshot.data ?? const <EquipmentEvent>[]),
        );
      },
    );
  }
}

class _ExpandedEquipmentHistory extends StatelessWidget {
  final MonitoredEquipment equipment;
  final List<EquipmentEvent> events;
  final String selectedPeriod;
  final DateTime selectedDate;
  final bool isLoading;
  final Set<DateTime> selectedEvents;
  final ValueChanged<DateTime> onToggleEvent;
  final ValueChanged<bool> onSelectAll;
  final VoidCallback onDeleteSelected;

  const _ExpandedEquipmentHistory({
    required this.equipment,
    required this.events,
    required this.selectedPeriod,
    required this.selectedDate,
    required this.selectedEvents,
    required this.onToggleEvent,
    required this.onSelectAll,
    required this.onDeleteSelected,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    AppColors.syncBrightness(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 14),
          Text(
            '${equipment.name} activity · ${_rangeDescription(selectedPeriod, selectedDate)}',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          _EquipmentActivityChart(
            equipment: equipment,
            events: events,
            isLoading: isLoading,
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Activity records',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (selectedEvents.isNotEmpty)
                IconButton(
                  tooltip: 'Delete selected',
                  onPressed: onDeleteSelected,
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.danger,
                    size: 20,
                  ),
                ),
              TextButton(
                onPressed: events.isEmpty
                    ? null
                    : () => onSelectAll(
                          selectedEvents.length != events.length,
                        ),
                child: Text(
                  selectedEvents.length == events.length && events.isNotEmpty
                      ? 'Clear'
                      : 'Select all',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          if (isLoading)
            Text(
              'Loading activity…',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            )
          else if (events.isEmpty)
            Text(
              'No Data Available',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            )
          else
            ...events.reversed.map(
              (event) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _EquipmentEventRecord(
                  equipment: equipment,
                  event: event,
                  selected: selectedEvents.contains(event.timestamp),
                  onChanged: () => onToggleEvent(event.timestamp),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _EquipmentActivityChart extends StatelessWidget {
  final MonitoredEquipment equipment;
  final List<EquipmentEvent> events;
  final bool isLoading;

  const _EquipmentActivityChart({
    required this.equipment,
    required this.events,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    AppColors.syncBrightness(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: Text(
              'Activity state · ${equipment.activeState} / '
              '${equipment.inactiveState}',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 190,
            child: events.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isLoading)
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.primary,
                            ),
                          )
                        else
                          Icon(
                            Icons.show_chart_rounded,
                            color: AppColors.textSecondary,
                            size: 26,
                          ),
                        const SizedBox(height: 8),
                        Text(
                          isLoading ? 'Loading activity…' : 'No Data Available',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  )
                : LineChart(
                    LineChartData(
                      minX: 0,
                      maxX: events.length > 1
                          ? (events.length - 1).toDouble()
                          : 1,
                      minY: -0.4,
                      maxY: 1.4,
                      lineTouchData: LineTouchData(
                        touchTooltipData: LineTouchTooltipData(
                          getTooltipItems: (spots) => spots.map((spot) {
                            final event = events[spot.x.round()];
                            return LineTooltipItem(
                              '${event.state}\n'
                              '${_formatDateTime(event.timestamp)}',
                              const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      gridData: FlGridData(
                        drawVerticalLine: false,
                        getDrawingHorizontalLine: (value) => FlLine(
                          color: AppColors.border,
                          strokeWidth: 1,
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      titlesData: FlTitlesData(
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 64,
                            interval: 1,
                            getTitlesWidget: (value, meta) {
                              if (value.roundToDouble() != value) {
                                return const SizedBox.shrink();
                              }
                              return SideTitleWidget(
                                meta: meta,
                                child: Text(
                                  value.toInt() == 1
                                      ? equipment.activeState
                                      : equipment.inactiveState,
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 9,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 30,
                            interval: events.length > 4
                                ? (events.length / 4).ceilToDouble()
                                : 1,
                            getTitlesWidget: (value, meta) {
                              final index = value.round();
                              if (index < 0 || index >= events.length) {
                                return const SizedBox.shrink();
                              }
                              return SideTitleWidget(
                                meta: meta,
                                child: Text(
                                  _formatAxisDate(events[index].timestamp),
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 9,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      lineBarsData: [
                        LineChartBarData(
                          spots: List.generate(
                            events.length,
                            (index) => FlSpot(
                              index.toDouble(),
                              events[index].state == equipment.activeState
                                  ? 1
                                  : 0,
                            ),
                          ),
                          isStepLineChart: true,
                          color: AppColors.primary,
                          barWidth: 2.5,
                          dotData: const FlDotData(show: true),
                        ),
                      ],
                    ),
                    duration: const Duration(milliseconds: 320),
                    curve: Curves.easeOut,
                  ),
          ),
        ],
      ),
    );
  }
}

class _EquipmentEventRecord extends StatelessWidget {
  final MonitoredEquipment equipment;
  final EquipmentEvent event;
  final bool selected;
  final VoidCallback onChanged;

  const _EquipmentEventRecord({
    required this.equipment,
    required this.event,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    AppColors.syncBrightness(context);
    final isActive = event.state == equipment.activeState;
    final color = isActive ? AppColors.primary : AppColors.textSecondary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Checkbox(
            value: selected,
            onChanged: (_) => onChanged(),
            visualDensity: VisualDensity.compact,
            side: BorderSide(color: AppColors.border),
            activeColor: AppColors.primary,
          ),
          const SizedBox(width: 6),
          Icon(Icons.schedule_rounded, color: AppColors.primary, size: 18),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              _formatDateTime(event.timestamp),
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              event.state,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExpandedSensorHistory extends StatelessWidget {
  final BiogasSensor sensor;
  final List<SensorReading> readings;
  final String selectedPeriod;
  final bool isPrinting;
  final VoidCallback onPrint;
  final bool isLoading;
  final Set<DateTime> selectedReadings;
  final ValueChanged<DateTime> onToggleReading;
  final ValueChanged<bool> onSelectAll;
  final VoidCallback onDeleteSelected;

  const _ExpandedSensorHistory({
    required this.sensor,
    required this.readings,
    required this.selectedPeriod,
    required this.isPrinting,
    required this.onPrint,
    required this.selectedReadings,
    required this.onToggleReading,
    required this.onSelectAll,
    required this.onDeleteSelected,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    AppColors.syncBrightness(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${sensor.name} · ${sensor.unit}',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: isPrinting ? null : onPrint,
                icon: const Icon(Icons.print_rounded, size: 17),
                label: const Text('Print sensor report'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  textStyle: const TextStyle(fontSize: 11),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          if (readings.isEmpty)
            Text(
              'No Data Available',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
            )
          else
            Text(
              '${_rangeDescription(selectedPeriod, readings.first.timestamp)}'
              ' · Latest in period: ${_formatValue(readings.last.value)} '
              '${readings.last.unit}',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
              ),
            ),
          const SizedBox(height: 14),
          _SensorChart(
            sensor: sensor,
            readings: readings,
            isLoading: isLoading,
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Historical records',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (selectedReadings.isNotEmpty)
                IconButton(
                  tooltip: 'Delete selected',
                  onPressed: onDeleteSelected,
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.danger,
                    size: 20,
                  ),
                ),
              TextButton(
                onPressed: readings.isEmpty
                    ? null
                    : () => onSelectAll(
                          selectedReadings.length != readings.length,
                        ),
                child: Text(
                  selectedReadings.length == readings.length &&
                          readings.isNotEmpty
                      ? 'Clear'
                      : 'Select all',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          if (readings.isEmpty)
            Text(
              'No Data Available',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            )
          else
            ...readings.reversed.map(
              (reading) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _ReadingRecord(
                  reading: reading,
                  selected: selectedReadings.contains(reading.timestamp),
                  onChanged: () => onToggleReading(reading.timestamp),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SensorChart extends StatelessWidget {
  final BiogasSensor sensor;
  final List<SensorReading> readings;
  final bool isLoading;

  const _SensorChart({
    required this.sensor,
    required this.readings,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    AppColors.syncBrightness(context);
    final values = readings.map((reading) => reading.value).toList();
    final minValue = values.isEmpty
        ? 0.0
        : values.reduce((a, b) => a < b ? a : b);
    final maxValue = values.isEmpty
        ? 1.0
        : values.reduce((a, b) => a > b ? a : b);
    final range = maxValue - minValue;
    final padding = range == 0
        ? (maxValue.abs() * 0.1).clamp(1.0, 1000000.0)
        : range * 0.12;

    return Container(
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: Text(
              'Trend (${sensor.unit})',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 190,
            child: readings.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isLoading)
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.primary,
                            ),
                          )
                        else
                          Icon(
                            Icons.show_chart_rounded,
                            color: AppColors.textSecondary,
                            size: 26,
                          ),
                        const SizedBox(height: 8),
                        Text(
                          isLoading ? 'Loading readings…' : 'No Data Available',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  )
                : LineChart(
                    LineChartData(
                      minX: 0,
                      maxX: readings.length > 1
                          ? (readings.length - 1).toDouble()
                          : 1,
                      minY: minValue - padding,
                      maxY: maxValue + padding,
                      lineTouchData: LineTouchData(
                        touchTooltipData: LineTouchTooltipData(
                          getTooltipItems: (spots) => spots.map((spot) {
                            final reading = readings[spot.x.round()];
                            return LineTooltipItem(
                              '${_formatValue(reading.value)} ${reading.unit}\n'
                              '${_formatDateTime(reading.timestamp)}',
                              const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      gridData: FlGridData(
                        drawVerticalLine: false,
                        getDrawingHorizontalLine: (value) => FlLine(
                          color: AppColors.border,
                          strokeWidth: 1,
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      titlesData: FlTitlesData(
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 44,
                            getTitlesWidget: (value, meta) => SideTitleWidget(
                              meta: meta,
                              child: Text(
                                _formatValue(value),
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 9,
                                ),
                              ),
                            ),
                          ),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 30,
                            interval: readings.length > 4
                                ? (readings.length / 4).ceilToDouble()
                                : 1,
                            getTitlesWidget: (value, meta) {
                              final index = value.round();
                              if (index < 0 || index >= readings.length) {
                                return const SizedBox.shrink();
                              }
                              return SideTitleWidget(
                                meta: meta,
                                child: Text(
                                  _formatAxisDate(readings[index].timestamp),
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 9,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      lineBarsData: [
                        LineChartBarData(
                          spots: List.generate(
                            readings.length,
                            (index) =>
                                FlSpot(index.toDouble(), readings[index].value),
                          ),
                          isCurved: true,
                          color: AppColors.primary,
                          barWidth: 2.5,
                          dotData: const FlDotData(show: true),
                          belowBarData: BarAreaData(
                            show: true,
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                AppColors.primary.withValues(alpha: 0.18),
                                AppColors.primary.withValues(alpha: 0.01),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    duration: const Duration(milliseconds: 320),
                    curve: Curves.easeOut,
                  ),
          ),
        ],
      ),
    );
  }
}

class _ReadingRecord extends StatelessWidget {
  final SensorReading reading;
  final bool selected;
  final VoidCallback onChanged;

  const _ReadingRecord({
    required this.reading,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    AppColors.syncBrightness(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Checkbox(
            value: selected,
            onChanged: (_) => onChanged(),
            visualDensity: VisualDensity.compact,
            side: BorderSide(color: AppColors.border),
            activeColor: AppColors.primary,
          ),
          const SizedBox(width: 6),
          Icon(
            Icons.schedule_rounded,
            color: AppColors.primary,
            size: 18,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              _formatDateTime(reading.timestamp),
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
              ),
            ),
          ),
          Text(
            '${_formatValue(reading.value)} ${reading.unit}',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusText extends StatelessWidget {
  final String text;
  final bool isError;
  final bool showProgress;

  const _StatusText(
    this.text, {
    this.isError = false,
    this.showProgress = false,
  });

  @override
  Widget build(BuildContext context) {
    AppColors.syncBrightness(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showProgress) ...[
          SizedBox(
            width: 12,
            height: 12,
            child: CircularProgressIndicator(
              strokeWidth: 1.8,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 7),
        ],
        Flexible(
          child: Text(
            text,
            style: TextStyle(
              color: isError ? AppColors.danger : AppColors.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class _InlineMessage extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  const _InlineMessage({
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    AppColors.syncBrightness(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Icon(icon, size: 34, color: AppColors.primary),
            const SizedBox(height: 9),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
              ),
            ),
            ?action,
          ],
        ),
      ),
    );
  }
}

class _DashboardNotice extends StatelessWidget {
  final IconData icon;
  final String message;

  const _DashboardNotice({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    AppColors.syncBrightness(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: AppColors.primaryDark,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

(DateTime, DateTime) _rangeFor(String period, DateTime date) {
  switch (period) {
    case 'Weekly':
      final start = DateTime(
        date.year,
        date.month,
        date.day - (date.weekday - 1),
      );
      return (start, start.add(const Duration(days: 7)));
    case 'Monthly':
      final start = DateTime(date.year, date.month);
      return (start, DateTime(date.year, date.month + 1));
    default:
      final start = DateTime(date.year, date.month, date.day);
      return (start, start.add(const Duration(days: 1)));
  }
}

String _periodName(SensorReportPeriod period) {
  switch (period) {
    case SensorReportPeriod.daily:
      return 'Daily';
    case SensorReportPeriod.weekly:
      return 'Weekly';
    case SensorReportPeriod.monthly:
      return 'Monthly';
  }
}

String _sensorDescription(BiogasSensor sensor) {
  switch (sensor.id) {
    case 'temperature':
      return 'Temperature · ${sensor.unit}';
    case 'pressure':
      return 'Pressure · ${sensor.unit}';
    case 'methane_outside':
      return 'Outside digester · ${sensor.unit}';
    case 'methane_inside':
      return 'Inside digester · ${sensor.unit}';
    case 'digester_level':
      return 'Liquid/slurry level inside digester · ${sensor.unit}';
    default:
      return sensor.unit;
  }
}

String _rangeDescription(String period, DateTime date) {
  final (start, end) = _rangeFor(period, date);
  final lastDay = end.subtract(const Duration(days: 1));
  switch (period) {
    case 'Weekly':
      return 'Week ${_formatDate(start)} – ${_formatDate(lastDay)}';
    case 'Monthly':
      return '${_monthName(start.month)} ${start.year}';
    default:
      return _formatDate(start);
  }
}

String _formatAxisDate(DateTime timestamp) {
  final date = timestamp.toLocal();
  return '${date.hour.toString().padLeft(2, '0')}:'
      '${date.minute.toString().padLeft(2, '0')}';
}

String _formatDateTime(DateTime timestamp) {
  final date = timestamp.toLocal();
  return '${_formatDate(date)} ${date.hour.toString().padLeft(2, '0')}:'
      '${date.minute.toString().padLeft(2, '0')}:'
      '${date.second.toString().padLeft(2, '0')}';
}

String _formatDate(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/'
    '${date.month.toString().padLeft(2, '0')}/${date.year}';

String _monthName(int month) => const [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
][month - 1];

String _formatValue(double value) {
  if (value == value.roundToDouble()) return value.toStringAsFixed(0);
  return value
      .toStringAsFixed(2)
      .replaceFirst(RegExp(r'0+$'), '')
      .replaceFirst(RegExp(r'\.$'), '');
}
