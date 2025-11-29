class MonitoringMetricsModel {
  final String? id;
  final String vmId;
  final String source;
  final double? cpuUsage;
  final double? ramUsage;
  final double? diskUsage;
  final double? networkLatency;
  final double? networkThroughput;
  final String? vmStatus;
  final bool? isAvailable;
  final int? uptime;
  final bool hasAlerts;
  final String? alertMessage;
  final Map<String, dynamic>? additionalMetrics;
  final DateTime? timestamp;

  MonitoringMetricsModel({
    this.id,
    required this.vmId,
    required this.source,
    this.cpuUsage,
    this.ramUsage,
    this.diskUsage,
    this.networkLatency,
    this.networkThroughput,
    this.vmStatus,
    this.isAvailable,
    this.uptime,
    this.hasAlerts = false,
    this.alertMessage,
    this.additionalMetrics,
    this.timestamp,
  });

  factory MonitoringMetricsModel.fromJson(Map<String, dynamic> json) {
    return MonitoringMetricsModel(
      id: json['id'],
      vmId: json['vmId'] ?? '',
      source: json['source'] ?? '',
      cpuUsage: json['cpuUsage']?.toDouble(),
      ramUsage: json['ramUsage']?.toDouble(),
      diskUsage: json['diskUsage']?.toDouble(),
      networkLatency: json['networkLatency']?.toDouble(),
      networkThroughput: json['networkThroughput']?.toDouble(),
      vmStatus: json['vmStatus'],
      isAvailable: json['isAvailable'],
      uptime: json['uptime'],
      hasAlerts: json['hasAlerts'] ?? false,
      alertMessage: json['alertMessage'],
      additionalMetrics: json['additionalMetrics'],
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'])
          : null,
    );
  }

  bool get hasCriticalAlert {
    return hasAlerts &&
        ((cpuUsage ?? 0) > 90 ||
            (ramUsage ?? 0) > 90 ||
            (diskUsage ?? 0) > 90);
  }
}