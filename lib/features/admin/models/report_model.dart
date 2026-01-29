class ReportModel {
  final String id;
  final String contentId;
  final String contentType; // 'post' or 'help_request'
  final String reason;
  final String reporterId;
  final String reporterName;
  final int timestamp;
  final String status; // 'pending', 'ignored', 'resolved'

  ReportModel({
    required this.id,
    required this.contentId,
    required this.contentType,
    required this.reason,
    required this.reporterId,
    required this.reporterName,
    required this.timestamp,
    this.status = 'pending',
  });

  factory ReportModel.fromMap(String id, Map<dynamic, dynamic> map) {
    return ReportModel(
      id: id,
      contentId: map['contentId'] ?? '',
      contentType: map['contentType'] ?? '',
      reason: map['reason'] ?? '',
      reporterId: map['reporterId'] ?? '',
      reporterName: map['reporterName'] ?? 'Anonymous',
      timestamp: map['timestamp'] ?? 0,
      status: map['status'] ?? 'pending',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'contentId': contentId,
      'contentType': contentType,
      'reason': reason,
      'reporterId': reporterId,
      'reporterName': reporterName,
      'timestamp': timestamp,
      'status': status,
    };
  }
}
