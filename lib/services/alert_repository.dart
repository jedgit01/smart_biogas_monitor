import '../models/sensor_alert.dart';

abstract interface class AlertRepository {
  List<SensorAlert> getAlerts({AlertFilter filter = AlertFilter.all});

  AlertCounts getCounts();

  Future<bool> addAlertIfNotActive(SensorAlert alert);

  Future<void> markAsRead(String alertId);

  Future<void> resolveAlert(String alertId);
}

class LocalMockAlertRepository implements AlertRepository {
  LocalMockAlertRepository({List<SensorAlert>? initialAlerts})
    : _alerts = List.of(initialAlerts ?? _createMockAlerts());

  static final LocalMockAlertRepository instance = LocalMockAlertRepository();

  final List<SensorAlert> _alerts;

  static const _recommendedAction =
      'Illustrative only: review this sample reading and verify sensor data '
      'when monitoring is connected. No operating or safety procedure is configured.';

  static List<SensorAlert> _createMockAlerts() {
    final now = DateTime.now();
    return [
      SensorAlert(
        id: 'pressure-critical-example',
        sensor: AlertSensors.pressure,
        conditionId: 'critical-example',
        severity: AlertSeverity.critical,
        reading: 1.84,
        description:
            'Illustrative critical example only; this reading is not checked '
            'against a configured threshold.',
        occurredAt: now.subtract(const Duration(minutes: 12)),
        recommendedAction: _recommendedAction,
      ),
      SensorAlert(
        id: 'methane-inside-critical-example',
        sensor: AlertSensors.methaneInside,
        conditionId: 'critical-example',
        severity: AlertSeverity.critical,
        reading: 1820,
        description:
            'Illustrative critical example only; this reading is not checked '
            'against a configured threshold.',
        occurredAt: now.subtract(const Duration(minutes: 8)),
        recommendedAction: _recommendedAction,
      ),
      SensorAlert(
        id: 'temperature-warning-example',
        sensor: AlertSensors.temperature,
        conditionId: 'warning-example',
        severity: AlertSeverity.warning,
        reading: 38.6,
        description:
            'Illustrative warning example only; no operating range is '
            'configured for this prototype.',
        occurredAt: now.subtract(const Duration(minutes: 25)),
        recommendedAction: _recommendedAction,
      ),
      SensorAlert(
        id: 'methane-outside-warning-example',
        sensor: AlertSensors.methaneOutside,
        conditionId: 'warning-example',
        severity: AlertSeverity.warning,
        reading: 64,
        description:
            'Illustrative warning example only; no operating range is '
            'configured for this prototype.',
        occurredAt: now.subtract(const Duration(minutes: 50)),
        recommendedAction: _recommendedAction,
        isRead: true,
      ),
      SensorAlert(
        id: 'ph-resolved-example',
        sensor: AlertSensors.ph,
        conditionId: 'warning-example',
        severity: AlertSeverity.warning,
        reading: 7.8,
        description:
            'Illustrative resolved example; this record does not represent a '
            'live pH measurement.',
        occurredAt: now.subtract(const Duration(hours: 4)),
        recommendedAction: _recommendedAction,
        status: AlertStatus.resolved,
        isRead: true,
      ),
    ];
  }

  @override
  List<SensorAlert> getAlerts({AlertFilter filter = AlertFilter.all}) {
    final matches = _alerts.where((alert) {
      if (alert.severity == AlertSeverity.normal) return false;
      return switch (filter) {
        AlertFilter.all => true,
        AlertFilter.warning =>
          alert.status == AlertStatus.active &&
              alert.severity == AlertSeverity.warning,
        AlertFilter.critical =>
          alert.status == AlertStatus.active &&
              alert.severity == AlertSeverity.critical,
        AlertFilter.resolved => alert.status == AlertStatus.resolved,
      };
    }).toList();

    matches.sort(_compareAlerts);
    return List.unmodifiable(matches);
  }

  @override
  AlertCounts getCounts() => AlertCounts.fromAlerts(_alerts);

  @override
  Future<bool> addAlertIfNotActive(SensorAlert alert) async {
    if (alert.severity == AlertSeverity.normal ||
        alert.status != AlertStatus.active) {
      return false;
    }

    final alreadyActive = _alerts.any(
      (existing) =>
          existing.sensor.id == alert.sensor.id &&
          existing.conditionId == alert.conditionId &&
          existing.status == AlertStatus.active,
    );
    if (alreadyActive) return false;

    _alerts.add(alert);
    return true;
  }

  @override
  Future<void> markAsRead(String alertId) async {
    final index = _indexOf(alertId);
    _alerts[index] = _alerts[index].copyWith(isRead: true);
  }

  @override
  Future<void> resolveAlert(String alertId) async {
    final index = _indexOf(alertId);
    final alert = _alerts[index];
    if (alert.status == AlertStatus.active) {
      _alerts[index] = alert.copyWith(
        status: AlertStatus.resolved,
        isRead: true,
      );
    }
  }

  int _indexOf(String alertId) {
    final index = _alerts.indexWhere((alert) => alert.id == alertId);
    if (index < 0) {
      throw StateError('Alert "$alertId" was not found.');
    }
    return index;
  }

  static int _compareAlerts(SensorAlert first, SensorAlert second) {
    final priorityComparison = _priority(first).compareTo(_priority(second));
    if (priorityComparison != 0) return priorityComparison;
    return second.occurredAt.compareTo(first.occurredAt);
  }

  static int _priority(SensorAlert alert) {
    if (alert.status == AlertStatus.resolved) return 2;
    return switch (alert.severity) {
      AlertSeverity.critical => 0,
      AlertSeverity.warning => 1,
      AlertSeverity.normal => 2,
    };
  }
}
