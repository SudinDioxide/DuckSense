import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../models/telemetry_model.dart';
import '../models/alert_model.dart';
import '../services/firebase_service.dart';
import '../services/notification_service.dart';

class CoopProvider extends ChangeNotifier {
  final String coopId = 'coop_alpha';
  final FirebaseService _firebaseService = FirebaseService();

  TelemetryData _currentTelemetry = TelemetryData(
    temperatureC: 29.8,
    humidityRh: 65.2,
    ammoniaPpm: 14.5,
    timestamp: DateTime.now(),
    predatorConfidence: 0.03,
    predatorDetected: false,
    uptimeSec: 120,
  );

  ActuatorState _currentActuator = ActuatorState(
    exhaustFan: false,
    fanSpeed: 0,
    siren: false,
    manualOverride: false,
    mode: 'AUTOMATIC_AI',
    lastUpdated: DateTime.now(),
  );

  final List<TelemetryData> _telemetryHistory = [];
  final List<SystemAlert> _alerts = [];
  Timer? _simulationTimer;
  final Random _random = Random();

  // Configurable Fan Automation Thresholds (Manager-configurable)
  double _ammoniaWarnThreshold = 20.0;
  double _ammoniaHazardThreshold = 25.0;
  double _tempWarnThreshold = 32.0;
  double _tempHazardThreshold = 35.0;

  double get ammoniaWarnThreshold => _ammoniaWarnThreshold;
  double get ammoniaHazardThreshold => _ammoniaHazardThreshold;
  double get tempWarnThreshold => _tempWarnThreshold;
  double get tempHazardThreshold => _tempHazardThreshold;

  bool isAmmoniaHazardFor(TelemetryData t) => t.ammoniaPpm >= _ammoniaHazardThreshold;
  bool isAmmoniaWarningFor(TelemetryData t) =>
      t.ammoniaPpm >= _ammoniaWarnThreshold && t.ammoniaPpm < _ammoniaHazardThreshold;
  bool isTempHazardFor(TelemetryData t) => t.temperatureC >= _tempHazardThreshold;
  bool isTempWarningFor(TelemetryData t) =>
      t.temperatureC >= _tempWarnThreshold && t.temperatureC < _tempHazardThreshold;
  bool hasAnyHazardFor(TelemetryData t) =>
      isAmmoniaHazardFor(t) || isTempHazardFor(t) || t.predatorDetected;

  TelemetryData get currentTelemetry => _currentTelemetry;
  ActuatorState get currentActuator => _currentActuator;
  List<TelemetryData> get telemetryHistory => List.unmodifiable(_telemetryHistory);
  List<SystemAlert> get alerts => List.unmodifiable(_alerts);

  int get flockSize => 450; // Ducks in coop_alpha
  double get ambientRiskScore {
    double nh3Risk = (_currentTelemetry.ammoniaPpm / 25.0) * 50.0;
    double tempRisk = ((_currentTelemetry.temperatureC - 20.0) / 18.0) * 50.0;
    return (nh3Risk + tempRisk).clamp(0.0, 100.0);
  }

  CoopProvider() {
    _initializeSeedData();
    _listenToFirebase();
    _startTelemetryLoop();
  }

  void _listenToFirebase() {
    if (!_firebaseService.isFirebaseInitialized) return;

    _firebaseService.streamTelemetry(coopId).listen((telemetry) {
      _currentTelemetry = telemetry;
      _telemetryHistory.add(telemetry);
      if (_telemetryHistory.length > 30) {
        _telemetryHistory.removeAt(0);
      }
      notifyListeners();
    });

    _firebaseService.streamActuatorState(coopId).listen((actuator) {
      _currentActuator = actuator;
      notifyListeners();
    });

    _firebaseService.streamAlerts(coopId).listen((alertList) {
      if (alertList.isNotEmpty) {
        _alerts.clear();
        _alerts.addAll(alertList);
        notifyListeners();
      }
    });

    _firebaseService.streamConfig(coopId).listen((config) {
      if (config != null) {
        _ammoniaWarnThreshold = config['ammonia_warn'] ?? _ammoniaWarnThreshold;
        _ammoniaHazardThreshold = config['ammonia_hazard'] ?? _ammoniaHazardThreshold;
        _tempWarnThreshold = config['temp_warn'] ?? _tempWarnThreshold;
        _tempHazardThreshold = config['temp_hazard'] ?? _tempHazardThreshold;
        _applyAutoFanLogic();
        notifyListeners();
      }
    });
  }

  void _applyAutoFanLogic() {
    if (!_currentActuator.manualOverride) {
      final needFan = _currentTelemetry.ammoniaPpm > _ammoniaWarnThreshold ||
          _currentTelemetry.temperatureC > _tempWarnThreshold;
      final speed = needFan ? 100 : 0;
      _currentActuator = ActuatorState(
        exhaustFan: needFan,
        fanSpeed: speed,
        siren: _currentActuator.siren,
        manualOverride: false,
        mode: 'AUTOMATIC_AI',
        lastUpdated: DateTime.now(),
      );
    }
  }

  Future<void> updateAutomationThresholds({
    required double ammoniaWarn,
    required double ammoniaHazard,
    required double tempWarn,
    required double tempHazard,
  }) async {
    _ammoniaWarnThreshold = ammoniaWarn;
    _ammoniaHazardThreshold = ammoniaHazard;
    _tempWarnThreshold = tempWarn;
    _tempHazardThreshold = tempHazard;
    _applyAutoFanLogic();
    await _firebaseService.updateConfig(coopId, {
      'ammonia_warn': ammoniaWarn,
      'ammonia_hazard': ammoniaHazard,
      'temp_warn': tempWarn,
      'temp_hazard': tempHazard,
      'updated_at': DateTime.now().toIso8601String(),
    });
    notifyListeners();
  }

  Future<void> resetDefaultThresholds() async {
    await updateAutomationThresholds(
      ammoniaWarn: 20.0,
      ammoniaHazard: 25.0,
      tempWarn: 32.0,
      tempHazard: 35.0,
    );
  }

  void _initializeSeedData() {
    final now = DateTime.now();
    for (int i = 20; i >= 0; i--) {
      final t = now.subtract(Duration(minutes: i * 2));
      _telemetryHistory.add(TelemetryData(
        temperatureC: 28.5 + _random.nextDouble() * 3.5,
        humidityRh: 62.0 + _random.nextDouble() * 8.0,
        ammoniaPpm: 12.0 + _random.nextDouble() * 6.0,
        timestamp: t,
        uptimeSec: 1000 - i * 120,
      ));
    }

    _alerts.add(SystemAlert(
      id: 'alert_init_1',
      coopId: coopId,
      type: AlertType.predatorAcoustic,
      severity: AlertSeverity.critical,
      title: 'Edge AI: Acoustic Threat Alert',
      message: 'INMP441 detected canine/monitor lizard acoustic anomaly (Confidence: 89%). Siren actuated.',
      timestamp: DateTime.now().subtract(const Duration(hours: 3)),
      acknowledged: true,
      acknowledgedBy: 'Ustaz Azman',
    ));
  }

  void _startTelemetryLoop() {
    // 5-second dynamic sensor update loop
    _simulationTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      _tickTelemetry();
    });
  }

  void _tickTelemetry() {
    if (_firebaseService.isFirebaseInitialized) return;
    double tempDelta = (_random.nextDouble() - 0.48) * 0.5;
    double newTemp = (_currentTelemetry.temperatureC + tempDelta).clamp(28.0, 37.5);

    double humDelta = (_random.nextDouble() - 0.5) * 1.2;
    double newHum = (_currentTelemetry.humidityRh + humDelta).clamp(50.0, 85.0);

    double nh3Delta = (_random.nextDouble() - 0.48) * 0.7;
    double newNh3 = (_currentTelemetry.ammoniaPpm + nh3Delta).clamp(10.0, 30.0);

    // Random acoustic event
    bool predatorSpike = _random.nextDouble() < 0.05;
    double predConf = predatorSpike ? (0.87 + _random.nextDouble() * 0.1) : (0.02 + _random.nextDouble() * 0.08);

    _currentTelemetry = TelemetryData(
      temperatureC: double.parse(newTemp.toStringAsFixed(1)),
      humidityRh: double.parse(newHum.toStringAsFixed(1)),
      ammoniaPpm: double.parse(newNh3.toStringAsFixed(1)),
      timestamp: DateTime.now(),
      predatorConfidence: double.parse(predConf.toStringAsFixed(2)),
      predatorDetected: predatorSpike,
      uptimeSec: _currentTelemetry.uptimeSec + 5,
    );

    _telemetryHistory.add(_currentTelemetry);
    if (_telemetryHistory.length > 30) {
      _telemetryHistory.removeAt(0);
    }

    // Auto ventilation check if manual override is OFF
    if (!_currentActuator.manualOverride) {
      bool needFan = _currentTelemetry.ammoniaPpm > _ammoniaWarnThreshold ||
          _currentTelemetry.temperatureC > _tempWarnThreshold;
      int speed = needFan ? 100 : 0;
      _currentActuator = ActuatorState(
        exhaustFan: needFan,
        fanSpeed: speed,
        siren: predatorSpike && predConf > 0.85,
        manualOverride: false,
        mode: 'AUTOMATIC_AI',
        lastUpdated: DateTime.now(),
      );
    }

    if (predatorSpike) {
      _alerts.insert(
        0,
        SystemAlert(
          id: 'alert_${DateTime.now().millisecondsSinceEpoch}',
          coopId: coopId,
          type: AlertType.predatorAcoustic,
          severity: AlertSeverity.critical,
          title: 'Edge AI: Predator Threat Detected',
          message: 'INMP441 DMA buffer classifier reported ${(predConf * 100).toStringAsFixed(0)}% predator match.',
          timestamp: DateTime.now(),
        ),
      );
    }

    notifyListeners();
  }

  // Toggle Manual Override
  Future<void> toggleManualOverride(bool overrideActive) async {
    _currentActuator = ActuatorState(
      exhaustFan: _currentActuator.exhaustFan,
      fanSpeed: _currentActuator.fanSpeed,
      siren: _currentActuator.siren,
      manualOverride: overrideActive,
      mode: overrideActive ? 'MANUAL_OVERRIDE' : 'AUTOMATIC_AI',
      lastUpdated: DateTime.now(),
    );
    await _firebaseService.setFanOverride(
      coopId: coopId,
      manualOverride: overrideActive,
      exhaustFan: _currentActuator.exhaustFan,
      fanSpeed: _currentActuator.fanSpeed,
    );
    notifyListeners();
  }

  // Toggle Fan State Manually
  Future<void> setExhaustFanManual(bool isOn, {int speed = 100}) async {
    _currentActuator = ActuatorState(
      exhaustFan: isOn,
      fanSpeed: isOn ? speed : 0,
      siren: _currentActuator.siren,
      manualOverride: true,
      mode: 'MANUAL_OVERRIDE',
      lastUpdated: DateTime.now(),
    );
    await _firebaseService.setFanOverride(
      coopId: coopId,
      manualOverride: true,
      exhaustFan: isOn,
      fanSpeed: isOn ? speed : 0,
    );
    notifyListeners();
  }

  // Manual Trigger for Testing Hazard Spike
  void triggerTestHazard() {
    final testAmmonia = (_ammoniaHazardThreshold + 2.4).clamp(27.4, 40.0);
    final testTemp = (_tempHazardThreshold + 1.8).clamp(36.8, 45.0);
    _currentTelemetry = TelemetryData(
      temperatureC: double.parse(testTemp.toStringAsFixed(1)),
      humidityRh: 79.2,
      ammoniaPpm: double.parse(testAmmonia.toStringAsFixed(1)),
      timestamp: DateTime.now(),
      predatorConfidence: 0.05,
      predatorDetected: false,
      uptimeSec: _currentTelemetry.uptimeSec + 5,
    );
    _telemetryHistory.add(_currentTelemetry);
    if (!_currentActuator.manualOverride) {
      _currentActuator = ActuatorState(
        exhaustFan: true,
        fanSpeed: 100,
        siren: false,
        manualOverride: false,
        mode: 'AUTOMATIC_AI',
        lastUpdated: DateTime.now(),
      );
    }
    _alerts.insert(
      0,
      SystemAlert(
        id: 'hazard_${DateTime.now().millisecondsSinceEpoch}',
        coopId: coopId,
        type: AlertType.ammoniaHazard,
        severity: AlertSeverity.critical,
        title: 'Critical Ammonia & Heat Spike (Simulation)',
        message: 'Ammonia: ${testAmmonia.toStringAsFixed(1)} PPM (>${_ammoniaHazardThreshold.toStringAsFixed(1)} threshold) | Temp: ${testTemp.toStringAsFixed(1)}°C (>${_tempHazardThreshold.toStringAsFixed(1)} threshold). Exhaust fan turned ON.',
        timestamp: DateTime.now(),
      ),
    );
    NotificationService().showNotification(
      title: 'Critical Ammonia & Heat Spike',
      body: 'Ammonia: ${testAmmonia.toStringAsFixed(1)} PPM | Temp: ${testTemp.toStringAsFixed(1)}°C. Automated exhaust fan turned ON.',
    );
    notifyListeners();
  }

  // Manual Trigger for Testing Predator Audio Alert
  void triggerTestPredator() {
    _currentTelemetry = TelemetryData(
      temperatureC: _currentTelemetry.temperatureC,
      humidityRh: _currentTelemetry.humidityRh,
      ammoniaPpm: _currentTelemetry.ammoniaPpm,
      timestamp: DateTime.now(),
      predatorConfidence: 0.94,
      predatorDetected: true,
      uptimeSec: _currentTelemetry.uptimeSec + 5,
    );
    _currentActuator = ActuatorState(
      exhaustFan: _currentActuator.exhaustFan,
      fanSpeed: _currentActuator.fanSpeed,
      siren: true,
      manualOverride: _currentActuator.manualOverride,
      mode: _currentActuator.mode,
      lastUpdated: DateTime.now(),
    );
    _alerts.insert(
      0,
      SystemAlert(
        id: 'predator_${DateTime.now().millisecondsSinceEpoch}',
        coopId: coopId,
        type: AlertType.predatorAcoustic,
        severity: AlertSeverity.critical,
        title: 'Acoustic Predator Alert (Simulation)',
        message: 'TinyML Edge Impulse model matched predator signature with 94.0% confidence. Local siren sounding.',
        timestamp: DateTime.now(),
      ),
    );
    NotificationService().showNotification(
      title: 'Acoustic Predator Threat Detected',
      body: 'TinyML Edge Impulse matched canine/monitor lizard signature (94.0% confidence). Local siren actuated.',
    );
    notifyListeners();
  }

  // Reset Simulation back to Nominal Safe Baseline
  void resetSimulation() {
    _currentTelemetry = TelemetryData(
      temperatureC: 28.4,
      humidityRh: 65.2,
      ammoniaPpm: 14.5,
      timestamp: DateTime.now(),
      predatorConfidence: 0.02,
      predatorDetected: false,
      uptimeSec: _currentTelemetry.uptimeSec + 5,
    );
    _telemetryHistory.add(_currentTelemetry);
    if (_telemetryHistory.length > 30) {
      _telemetryHistory.removeAt(0);
    }
    _currentActuator = ActuatorState(
      exhaustFan: false,
      fanSpeed: 0,
      siren: false,
      manualOverride: false,
      mode: 'AUTOMATIC_AI',
      lastUpdated: DateTime.now(),
    );
    notifyListeners();
  }

  void acknowledgeAlert(String alertId, String userName) {
    final idx = _alerts.indexWhere((a) => a.id == alertId);
    if (idx != -1) {
      final old = _alerts[idx];
      _alerts[idx] = SystemAlert(
        id: old.id,
        coopId: old.coopId,
        type: old.type,
        severity: old.severity,
        title: old.title,
        message: old.message,
        timestamp: old.timestamp,
        acknowledged: true,
        acknowledgedBy: userName,
      );
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _simulationTimer?.cancel();
    super.dispose();
  }
}
