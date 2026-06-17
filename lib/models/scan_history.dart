// models/scan_history.dart
// Model untuk item di scan history (disimpan ke SQLite)

class ScanHistory {
  final int? id;
  final String target;
  final String inputUrl;
  final String scanTime;
  final double riskScore;
  final String riskLevel;
  final String executiveSummary;
  final int vulnCount;
  final String rawJson; // Full JSON result untuk detail view

  const ScanHistory({
    this.id,
    required this.target,
    required this.inputUrl,
    required this.scanTime,
    required this.riskScore,
    required this.riskLevel,
    required this.executiveSummary,
    required this.vulnCount,
    required this.rawJson,
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'target':            target,
        'input_url':         inputUrl,
        'scan_time':         scanTime,
        'risk_score':        riskScore,
        'risk_level':        riskLevel,
        'executive_summary': executiveSummary,
        'vuln_count':        vulnCount,
        'raw_json':          rawJson,
      };

  factory ScanHistory.fromMap(Map<String, dynamic> map) => ScanHistory(
        id:               map['id'],
        target:           map['target'] ?? '',
        inputUrl:         map['input_url'] ?? '',
        scanTime:         map['scan_time'] ?? '',
        riskScore:        (map['risk_score'] ?? 0).toDouble(),
        riskLevel:        map['risk_level'] ?? 'Unknown',
        executiveSummary: map['executive_summary'] ?? '',
        vulnCount:        map['vuln_count'] ?? 0,
        rawJson:          map['raw_json'] ?? '{}',
      );
}
