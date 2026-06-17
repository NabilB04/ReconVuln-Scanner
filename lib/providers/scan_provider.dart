// providers/scan_provider.dart
// Provider utama — manage scan state, history, dan async scanning (Phase 3).

import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../models/scan_result.dart';
import '../models/scan_history.dart';
import '../services/api_service.dart';
import '../services/db_service.dart';

enum ScanStatus { idle, scanning, done, error }

// Step label untuk progress UI
const List<String> kScanSteps = [
  'URL Validation',
  'Tech Detection',
  'Header Check',
  'SSL Analysis',
  'Vuln Checks',
  'Risk Scoring',
  'Report Gen',
];

class ScanProvider extends ChangeNotifier {
  // ── Scan state ────────────────────────────────────────────
  ScanStatus status      = ScanStatus.idle;
  ScanResult? result;
  String?    errorMsg;
  int        currentStep = 0;
  double     progress    = 0;
  List<String> logs      = [];

  // ── History state ─────────────────────────────────────────
  List<ScanHistory> history = [];
  bool historyLoaded        = false;

  // ── Settings ──────────────────────────────────────────────
  String backendUrl = ApiService.baseUrl;

  // ── Run Scan (async, dengan progress steps) ───────────────
  Future<void> runScan(String url) async {
    status      = ScanStatus.scanning;
    result      = null;
    errorMsg    = null;
    currentStep = 0;
    progress    = 0;
    logs        = [];
    notifyListeners();

    _log('Initiating scan for $url');
    _setStep(0, 0.08);

    try {
      // Update ApiService baseUrl sesuai setting
      ApiService.baseUrl = backendUrl;

      // Simulasi step progress sambil tunggu backend
      // Backend Python yang handle semua logic — kita hanya update UI
      _setStep(1, 0.15);
      _log('Detecting technology stack...');

      // Kick off actual scan
      final scanFuture = ApiService.runScan(url);

      _setStep(2, 0.30);
      _log('Checking security headers...');
      await Future.delayed(const Duration(milliseconds: 400));

      _setStep(3, 0.50);
      _log('Analyzing SSL/TLS...');
      await Future.delayed(const Duration(milliseconds: 300));

      _setStep(4, 0.65);
      _log('Running vulnerability checks...');
      await Future.delayed(const Duration(milliseconds: 300));

      _setStep(5, 0.80);
      _log('Calculating risk score...');

      // Tunggu hasil scan dari backend
      final scanResult = await scanFuture;

      _setStep(6, 0.95);
      _log('Generating report...');
      await Future.delayed(const Duration(milliseconds: 200));

      // Simpan ke SQLite (Phase 3 — scan history)
      final rawJson = jsonEncode({
        'target':              scanResult.target,
        'input_url':           scanResult.inputUrl,
        'scan_time':           scanResult.scanTime,
        'risk_score':          scanResult.riskScore,
        'risk_level':          scanResult.riskLevel,
        'executive_summary':   scanResult.executiveSummary,
        'vulnerabilities':     scanResult.vulnerabilities.map((v) => {
          'type':           v.type,
          'severity':       v.severity,
          'cvss':           v.cvss,
          'description':    v.description,
          'recommendation': v.recommendation,
          'category':       v.category,
        }).toList(),
        'tech_stack': {
          'server':    scanResult.techStack.server,
          'framework': scanResult.techStack.framework,
          'language':  scanResult.techStack.language,
          'cms':       scanResult.techStack.cms,
          'cdn':       scanResult.techStack.cdn,
          'extras':    scanResult.techStack.extras,
        },
        'ssl': {
          'valid':           scanResult.ssl.valid,
          'https_enforced':  scanResult.ssl.httpsEnforced,
          'protocol':        scanResult.ssl.protocol,
          'issuer':          scanResult.ssl.issuer,
          'expiry_status':   scanResult.ssl.expiryStatus,
          'days_remaining':  scanResult.ssl.daysRemaining,
          'hsts':            scanResult.ssl.hsts,
        },
        'remediation_priority': scanResult.remediationPriority,
        'scan_duration_sec':    scanResult.scanDurationSec,
      });
      await DbService.saveScan(scanResult, rawJson);

      result = scanResult;
      status = ScanStatus.done;

      final critical = scanResult.vulnerabilities.where((v) => v.severity == 'Critical').length;
      final high     = scanResult.vulnerabilities.where((v) => v.severity == 'High').length;
      _log('Found ${scanResult.vulnerabilities.length} issues ($critical critical, $high high)');
      _log('Risk: ${scanResult.riskScore}/10 — ${scanResult.riskLevel}');
      _log('Scan complete.');
      _setStep(7, 1.0);

      // Refresh history
      await loadHistory();

    } catch (e) {
      status   = ScanStatus.error;
      errorMsg = e.toString().replaceFirst('Exception: ', '');
      _log('Scan failed: $errorMsg');
    }

    notifyListeners();
  }

  // ── Load history dari SQLite ──────────────────────────────
  Future<void> loadHistory() async {
    history       = await DbService.getAllHistory();
    historyLoaded = true;
    notifyListeners();
  }

  // ── Delete history item ───────────────────────────────────
  Future<void> deleteHistory(int id) async {
    await DbService.deleteById(id);
    await loadHistory();
  }

  // ── Clear all history ─────────────────────────────────────
  Future<void> clearHistory() async {
    await DbService.clearAll();
    await loadHistory();
  }

  // ── Update backend URL ────────────────────────────────────
  void setBackendUrl(String url) {
    backendUrl     = url;
    ApiService.baseUrl = url;
    notifyListeners();
  }

  // ── Reset state ke idle ───────────────────────────────────
  void reset() {
    status      = ScanStatus.idle;
    result      = null;
    errorMsg    = null;
    currentStep = 0;
    progress    = 0;
    logs        = [];
    notifyListeners();
  }

  // ── Helpers ───────────────────────────────────────────────
  void _setStep(int step, double pct) {
    currentStep = step;
    progress    = pct;
    notifyListeners();
  }

  void _log(String msg) {
    final ts = DateTime.now().toLocal().toString().substring(11, 19);
    logs.add('[$ts] $msg');
    notifyListeners();
  }
}
