class TelemetryData {
  final double temperatureC;
  final double humidityRh;
  final double ammoniaPpm;
  final DateTime timestamp;
  final double predatorConfidence;
  final bool predatorDetected;
  final String sensorStatus;
  final int uptimeSec;

  TelemetryData({
    required this.temperatureC,
    required this.humidityRh,
    required this.ammoniaPpm,
    required this.timestamp,
    this.predatorConfidence = 0.0,
    this.predatorDetected = false,
    this.sensorStatus = 'HEALTHY',
    this.uptimeSec = 0,
  });

  bool get isAmmoniaHazard => ammoniaPpm >= 25.0;
  bool get isAmmoniaWarning => ammoniaPpm >= 20.0 && ammoniaPpm < 25.0;

  bool get isTempHazard => temperatureC >= 35.0;
  bool get isTempWarning => temperatureC >= 32.0 && temperatureC < 35.0;

  bool get hasHazard => isAmmoniaHazard || isTempHazard || predatorDetected;
  bool get hasWarning => isAmmoniaWarning || isTempWarning;

  String get overallStatus {
    if (hasHazard) return 'CRITICAL';
    if (hasWarning) return 'WARNING';
    return 'OPTIMAL';
  }

  factory TelemetryData.fromMap(Map<dynamic, dynamic> map) {
    return TelemetryData(
      temperatureC: (map['temperature_c'] as num?)?.toDouble() ?? 28.5,
      humidityRh: (map['humidity_rh'] as num?)?.toDouble() ?? 65.0,
      ammoniaPpm: (map['ammonia_ppm'] as num?)?.toDouble() ?? 14.0,
      timestamp: map['timestamp'] != null
          ? DateTime.tryParse(map['timestamp'].toString()) ?? DateTime.now()
          : DateTime.now(),
      predatorConfidence: (map['predator_confidence'] as num?)?.toDouble() ?? 0.0,
      predatorDetected: map['predator_detected'] as bool? ?? false,
      sensorStatus: map['sensor_status'] as String? ?? 'HEALTHY',
      uptimeSec: (map['uptime_sec'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'temperature_c': temperatureC,
      'humidity_rh': humidityRh,
      'ammonia_ppm': ammoniaPpm,
      'timestamp': timestamp.toIso8601String(),
      'predator_confidence': predatorConfidence,
      'predator_detected': predatorDetected,
      'sensor_status': sensorStatus,
      'uptime_sec': uptimeSec,
    };
  }
}

class ActuatorState {
  final bool exhaustFan;
  final int fanSpeed;
  final bool siren;
  final bool manualOverride;
  final String mode;
  final DateTime lastUpdated;

  ActuatorState({
    required this.exhaustFan,
    required this.fanSpeed,
    required this.siren,
    required this.manualOverride,
    required this.mode,
    required this.lastUpdated,
  });

  factory ActuatorState.fromMap(Map<dynamic, dynamic> map) {
    return ActuatorState(
      exhaustFan: map['exhaust_fan'] as bool? ?? false,
      fanSpeed: (map['fan_speed'] as num?)?.toInt() ?? 0,
      siren: map['siren'] as bool? ?? false,
      manualOverride: map['manual_override'] as bool? ?? false,
      mode: map['mode'] as String? ?? (map['manual_override'] == true ? 'MANUAL_OVERRIDE' : 'AUTOMATIC_AI'),
      lastUpdated: map['last_updated'] != null
          ? DateTime.tryParse(map['last_updated'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'exhaust_fan': exhaustFan,
      'fan_speed': fanSpeed,
      'siren': siren,
      'manual_override': manualOverride,
      'mode': manualOverride ? 'MANUAL_OVERRIDE' : 'AUTOMATIC_AI',
      'last_updated': lastUpdated.toIso8601String(),
    };
  }
}
