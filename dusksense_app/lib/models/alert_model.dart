enum AlertSeverity {
  info,
  warning,
  critical,
}

enum AlertType {
  predatorAcoustic,
  ammoniaHazard,
  temperatureHazard,
  fanFailure,
  feedDepletion,
}

class SystemAlert {
  final String id;
  final String coopId;
  final AlertType type;
  final AlertSeverity severity;
  final String title;
  final String message;
  final DateTime timestamp;
  final bool acknowledged;
  final String? acknowledgedBy;

  SystemAlert({
    required this.id,
    required this.coopId,
    required this.type,
    required this.severity,
    required this.title,
    required this.message,
    required this.timestamp,
    this.acknowledged = false,
    this.acknowledgedBy,
  });

  factory SystemAlert.fromMap(Map<dynamic, dynamic> map, String id) {
    final typeStr = map['type'] as String? ?? 'PREDATOR_DETECTED';
    final sevStr = map['severity'] as String? ?? 'CRITICAL';

    AlertType type = AlertType.predatorAcoustic;
    if (typeStr.contains('AMMONIA')) type = AlertType.ammoniaHazard;
    else if (typeStr.contains('TEMPERATURE')) type = AlertType.temperatureHazard;
    else if (typeStr.contains('FAN')) type = AlertType.fanFailure;
    else if (typeStr.contains('FEED')) type = AlertType.feedDepletion;

    AlertSeverity sev = AlertSeverity.critical;
    if (sevStr == 'WARNING') sev = AlertSeverity.warning;
    else if (sevStr == 'INFO') sev = AlertSeverity.info;

    return SystemAlert(
      id: id,
      coopId: map['coop_id'] as String? ?? 'coop_alpha',
      type: type,
      severity: sev,
      title: map['title'] as String? ?? (type == AlertType.predatorAcoustic ? 'Predator Audio Detected' : 'Threshold Hazard'),
      message: map['message'] as String? ?? 'Autonomous trigger activated',
      timestamp: map['timestamp'] != null
          ? DateTime.tryParse(map['timestamp'].toString()) ?? DateTime.now()
          : DateTime.now(),
      acknowledged: map['acknowledged'] as bool? ?? false,
      acknowledgedBy: map['acknowledged_by'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'coop_id': coopId,
      'type': type.name,
      'severity': severity.name.toUpperCase(),
      'title': title,
      'message': message,
      'timestamp': timestamp.toIso8601String(),
      'acknowledged': acknowledged,
      'acknowledged_by': acknowledgedBy,
    };
  }
}
