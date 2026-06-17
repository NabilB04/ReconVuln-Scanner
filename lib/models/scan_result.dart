// models/scan_result.dart
// Data models untuk hasil scan — mirror dari Python backend response

class TechStack {
  final String? server;
  final String? framework;
  final String? language;
  final String? cms;
  final String? cdn;
  final List<String> extras;

  const TechStack({
    this.server,
    this.framework,
    this.language,
    this.cms,
    this.cdn,
    this.extras = const [],
  });

  factory TechStack.fromJson(Map<String, dynamic> json) => TechStack(
        server:    json['server'],
        framework: json['framework'],
        language:  json['language'],
        cms:       json['cms'],
        cdn:       json['cdn'],
        extras:    List<String>.from(json['extras'] ?? []),
      );

  List<String> get allDetected => [
        if (server != null)    server!,
        if (framework != null) framework!,
        if (language != null)  language!,
        if (cms != null)       cms!,
        if (cdn != null)       cdn!,
        ...extras,
      ];
}

class SecurityHeader {
  final String name;
  final bool present;
  final String? value;
  final String severityIfMissing;
  final String description;
  final String recommendation;
  final String? warning;

  const SecurityHeader({
    required this.name,
    required this.present,
    this.value,
    required this.severityIfMissing,
    required this.description,
    required this.recommendation,
    this.warning,
  });

  factory SecurityHeader.fromJson(Map<String, dynamic> json) => SecurityHeader(
        name:               json['name'] ?? '',
        present:            json['present'] ?? false,
        value:              json['value'],
        severityIfMissing:  json['severity_if_missing'] ?? 'Low',
        description:        json['description'] ?? '',
        recommendation:     json['recommendation'] ?? '',
        warning:            json['warning'],
      );
}

class SslInfo {
  final bool valid;
  final bool httpsEnforced;
  final String? protocol;
  final String? cipher;
  final String? issuer;
  final String? subject;
  final String? expiryDate;
  final String? expiryStatus;
  final int? daysRemaining;
  final bool hsts;
  final String? error;

  const SslInfo({
    required this.valid,
    required this.httpsEnforced,
    this.protocol,
    this.cipher,
    this.issuer,
    this.subject,
    this.expiryDate,
    this.expiryStatus,
    this.daysRemaining,
    required this.hsts,
    this.error,
  });

  factory SslInfo.fromJson(Map<String, dynamic> json) => SslInfo(
        valid:          json['valid'] ?? false,
        httpsEnforced:  json['https_enforced'] ?? false,
        protocol:       json['protocol'],
        cipher:         json['cipher'],
        issuer:         json['issuer'],
        subject:        json['subject'],
        expiryDate:     json['expiry_date'],
        expiryStatus:   json['expiry_status'],
        daysRemaining:  json['days_remaining'],
        hsts:           json['hsts'] ?? false,
        error:          json['error'],
      );
}

class Vulnerability {
  final String type;
  final String severity;
  final double cvss;
  final String description;
  final String recommendation;
  final String category;
  final String? url;

  const Vulnerability({
    required this.type,
    required this.severity,
    required this.cvss,
    required this.description,
    required this.recommendation,
    required this.category,
    this.url,
  });

  factory Vulnerability.fromJson(Map<String, dynamic> json) => Vulnerability(
        type:           json['type'] ?? '',
        severity:       json['severity'] ?? 'Info',
        cvss:           (json['cvss'] ?? 0).toDouble(),
        description:    json['description'] ?? '',
        recommendation: json['recommendation'] ?? '',
        category:       json['category'] ?? 'Other',
        url:            json['url'],
      );
}

class SensitiveFile {
  final String path;
  final String url;
  final int statusCode;
  final String status;
  final String severity;
  final String description;
  final String recommendation;

  const SensitiveFile({
    required this.path,
    required this.url,
    required this.statusCode,
    required this.status,
    required this.severity,
    required this.description,
    required this.recommendation,
  });

  factory SensitiveFile.fromJson(Map<String, dynamic> json) => SensitiveFile(
        path:           json['path'] ?? '',
        url:            json['url'] ?? '',
        statusCode:     json['status_code'] ?? 0,
        status:         json['status'] ?? '',
        severity:       json['severity'] ?? 'Low',
        description:    json['description'] ?? '',
        recommendation: json['recommendation'] ?? '',
      );
}

class ScanResult {
  final String target;
  final String inputUrl;
  final String scanTime;
  final int? statusCode;
  final TechStack techStack;
  final List<SecurityHeader> securityHeaders;
  final SslInfo ssl;
  final List<Vulnerability> vulnerabilities;
  final List<SensitiveFile> sensitiveFiles;
  final double riskScore;
  final String riskLevel;
  final String executiveSummary;
  final List<String> remediationPriority;
  final double? scanDurationSec;

  const ScanResult({
    required this.target,
    required this.inputUrl,
    required this.scanTime,
    this.statusCode,
    required this.techStack,
    required this.securityHeaders,
    required this.ssl,
    required this.vulnerabilities,
    required this.sensitiveFiles,
    required this.riskScore,
    required this.riskLevel,
    required this.executiveSummary,
    required this.remediationPriority,
    this.scanDurationSec,
  });

  factory ScanResult.fromJson(Map<String, dynamic> json) {
    // Security headers bisa nested {security:[...]} atau array langsung
    List<dynamic> rawHeaders = [];
    final sh = json['security_headers'];
    if (sh is List) {
      rawHeaders = sh;
    } else if (sh is Map) {
      rawHeaders = sh['security'] ?? [];
    }

    // Sensitive files
    final sfData = json['sensitive_files'] ?? {};
    final sfList = sfData['found'] ?? [];

    return ScanResult(
      target:              json['target'] ?? '',
      inputUrl:            json['input_url'] ?? json['url'] ?? '',
      scanTime:            json['scan_time'] ?? DateTime.now().toIso8601String(),
      statusCode:          json['status_code'],
      techStack:           TechStack.fromJson(json['tech_stack'] ?? {}),
      securityHeaders:     rawHeaders.map((h) => SecurityHeader.fromJson(h)).toList(),
      ssl:                 SslInfo.fromJson(json['ssl'] ?? {}),
      vulnerabilities:     (json['vulnerabilities'] as List? ?? [])
                            .map((v) => Vulnerability.fromJson(v)).toList(),
      sensitiveFiles:      (sfList as List)
                            .map((f) => SensitiveFile.fromJson(f)).toList(),
      riskScore:           (json['risk_score'] ?? 0).toDouble(),
      riskLevel:           json['risk_level'] ?? 'Unknown',
      executiveSummary:    json['executive_summary'] ?? '',
      remediationPriority: List<String>.from(json['remediation_priority'] ?? []),
      scanDurationSec:     (json['scan_duration_sec'] ?? 0).toDouble(),
    );
  }

  // Untuk disimpan ke SQLite sebagai JSON string
  Map<String, dynamic> toJson() => {
        'target':     target,
        'input_url':  inputUrl,
        'scan_time':  scanTime,
        'risk_score': riskScore,
        'risk_level': riskLevel,
        'executive_summary': executiveSummary,
        'vuln_count': vulnerabilities.length,
      };
}
