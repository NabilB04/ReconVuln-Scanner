// screens/result_screen.dart
// Halaman detail hasil scan — score ring, tech stack, headers, SSL, vulns.

import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/scan_result.dart';
import '../widgets/common/app_theme.dart';
import '../widgets/common/severity_badge.dart';
import '../widgets/common/section_card.dart';

class ResultScreen extends StatelessWidget {
  final ScanResult result;
  const ResultScreen({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(result.target,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            Text('${result.scanDurationSec?.toStringAsFixed(1) ?? '—'}s scan',
              style: AppTheme.monoSmall),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined, size: 20),
            color: AppColors.text2,
            onPressed: () => _shareResult(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSummaryCard(),
          _buildScoreCard(),
          _buildTechCard(),
          _buildHeadersCard(),
          _buildSslCard(),
          _buildVulnsCard(),
          if (result.sensitiveFiles.isNotEmpty) _buildSensitiveCard(),
          _buildAuditCard(),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  // ── Executive Summary ──────────────────────────────────
  Widget _buildSummaryCard() {
    return SectionCard(
      title:    'Executive Summary',
      icon:     Icons.description_outlined,
      trailing: SeverityBadge(result.riskLevel),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color:  AppColors.surface2,
          borderRadius: BorderRadius.circular(6),
          border: const Border(left: BorderSide(color: AppColors.accent, width: 2)),
        ),
        child: Text(result.executiveSummary,
          style: const TextStyle(color: AppColors.text2, fontSize: 13, height: 1.7,
              fontStyle: FontStyle.italic)),
      ),
    );
  }

  // ── Risk Score Ring ────────────────────────────────────
  Widget _buildScoreCard() {
    return SectionCard(
      title: 'Risk Score',
      icon:  Icons.speed_outlined,
      child: Center(
        child: Column(
          children: [
            SizedBox(
              width: 160, height: 160,
              child: CustomPaint(
                painter: _RingPainter(
                  score: result.riskScore,
                  color: AppColors.riskColor(result.riskScore),
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        result.riskScore.toStringAsFixed(1),
                        style: TextStyle(
                          fontSize:   42,
                          fontWeight: FontWeight.w700,
                          color:      AppColors.riskColor(result.riskScore),
                          fontFamily: 'JetBrainsMono',
                        ),
                      ),
                      Text('/10', style: AppTheme.monoSmall),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(result.riskLevel.toUpperCase(),
              style: TextStyle(
                color:         AppColors.riskColor(result.riskScore),
                fontFamily:    'JetBrainsMono',
                fontSize:      12,
                letterSpacing: 0.12,
              )),
          ],
        ),
      ),
    );
  }

  // ── Tech Stack ─────────────────────────────────────────
  Widget _buildTechCard() {
    final items = result.techStack.allDetected;
    return SectionCard(
      title: 'Technology Stack',
      icon:  Icons.computer_outlined,
      child: items.isEmpty
          ? Text('Not detected', style: AppTheme.mono.copyWith(color: AppColors.text3))
          : Wrap(
              spacing: 8, runSpacing: 8,
              children: items.map((t) => _TechChip(t)).toList(),
            ),
    );
  }

  // ── Security Headers ───────────────────────────────────
  Widget _buildHeadersCard() {
    return SectionCard(
      title: 'Security Headers',
      icon:  Icons.shield_outlined,
      padding: EdgeInsets.zero,
      child: Column(
        children: result.securityHeaders.map((h) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(h.name,
                    style: AppTheme.mono.copyWith(color: AppColors.text2, fontSize: 12)),
                ),
                if (!h.present)
                  SeverityBadge(h.severityIfMissing, fontSize: 9),
                const SizedBox(width: 8),
                Icon(
                  h.present ? Icons.check_circle : Icons.cancel,
                  size:  18,
                  color: h.present ? AppColors.green : AppColors.red,
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  // ── SSL/TLS ────────────────────────────────────────────
  Widget _buildSslCard() {
    final ssl = result.ssl;
    final rows = [
      ('Certificate',    ssl.valid ? 'Valid' : (ssl.error ?? 'Invalid'), ssl.valid),
      ('HTTPS Enforced', ssl.httpsEnforced ? 'Yes' : 'No',               ssl.httpsEnforced),
      ('Protocol',       ssl.protocol ?? '—',                            true),
      ('Issuer',         ssl.issuer ?? '—',                              true),
      ('HSTS',           ssl.hsts ? 'Enabled' : 'Disabled',             ssl.hsts),
      ('Expiry',         ssl.expiryStatus ?? '—',                       ssl.expiryStatus == 'Valid'),
    ];
    return SectionCard(
      title:   'SSL / TLS',
      icon:    Icons.lock_outlined,
      padding: EdgeInsets.zero,
      child:   Column(
        children: rows.map(((String, String, bool) row) {
          final (label, val, ok) = row;
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(label, style: AppTheme.mono.copyWith(color: AppColors.text2)),
                Text(val, style: AppTheme.mono.copyWith(
                  color: ok ? AppColors.green : AppColors.red, fontSize: 12)),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  // ── Vulnerabilities ────────────────────────────────────
  Widget _buildVulnsCard() {
    final vulns = result.vulnerabilities;
    return SectionCard(
      title:    'Vulnerabilities',
      icon:     Icons.bug_report_outlined,
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: (vulns.isEmpty ? AppColors.green : AppColors.red).withOpacity(0.12),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: (vulns.isEmpty ? AppColors.green : AppColors.red).withOpacity(0.3)),
        ),
        child: Text(
          '${vulns.length} issue${vulns.length != 1 ? 's' : ''}',
          style: AppTheme.mono.copyWith(
            color: vulns.isEmpty ? AppColors.green : AppColors.red, fontSize: 10),
        ),
      ),
      padding: vulns.isEmpty ? null : EdgeInsets.zero,
      child: vulns.isEmpty
          ? Row(children: [
              const Icon(Icons.check_circle, size: 16, color: AppColors.green),
              const SizedBox(width: 8),
              Text('No vulnerabilities detected',
                style: AppTheme.mono.copyWith(color: AppColors.green)),
            ])
          : Column(
              children: vulns.map((v) => _VulnItem(v)).toList(),
            ),
    );
  }

  // ── Sensitive Files ────────────────────────────────────
  Widget _buildSensitiveCard() {
    return SectionCard(
      title:   'Sensitive Files Found',
      icon:    Icons.folder_open_outlined,
      padding: EdgeInsets.zero,
      child:   Column(
        children: result.sensitiveFiles.map((f) => Container(
          padding: const EdgeInsets.all(14),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            children: [
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(f.path, style: AppTheme.mono.copyWith(color: AppColors.text)),
                  const SizedBox(height: 2),
                  Text(f.status, style: AppTheme.monoSmall),
                ],
              )),
              SeverityBadge(f.severity),
            ],
          ),
        )).toList(),
      ),
    );
  }

  // ── Audit Log ──────────────────────────────────────────
  Widget _buildAuditCard() {
    final rows = [
      ('Target',     result.target),
      ('URL',        result.inputUrl),
      ('Scan Time',  result.scanTime.length > 19 ? result.scanTime.substring(0, 19) : result.scanTime),
      ('Duration',   '${result.scanDurationSec?.toStringAsFixed(2) ?? '—'}s'),
      ('Issues',     '${result.vulnerabilities.length}'),
      ('Score',      '${result.riskScore}/10'),
      ('Auth',       'Confirmed'),
    ];
    return SectionCard(
      title:   'Audit Log',
      icon:    Icons.receipt_long_outlined,
      padding: EdgeInsets.zero,
      child:   Column(
        children: rows.map(((String, String) row) {
          final (label, val) = row;
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(label, style: AppTheme.mono.copyWith(color: AppColors.text2)),
                Text(val,   style: AppTheme.mono.copyWith(
                  color: label == 'Auth' ? AppColors.green : AppColors.text,
                  fontSize: 12),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  void _shareResult(BuildContext context) {
    final text = '''
ReconVuln Scan Report
Target: ${result.target}
Risk Score: ${result.riskScore}/10 (${result.riskLevel})
Issues: ${result.vulnerabilities.length}
${result.executiveSummary}
''';
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Report copied to clipboard'),
        backgroundColor: AppColors.surface2,
      ),
    );
  }
}

// ── Vuln Item (expandable) ─────────────────────────────
class _VulnItem extends StatefulWidget {
  final Vulnerability v;
  const _VulnItem(this.v);

  @override
  State<_VulnItem> createState() => _VulnItemState();
}

class _VulnItemState extends State<_VulnItem> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final v = widget.v;
    return GestureDetector(
      onTap: () => setState(() => _expanded = !_expanded),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.border)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(v.type,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500,
                      color: AppColors.text))),
                Text('CVSS ${v.cvss.toStringAsFixed(1)}',
                  style: AppTheme.monoSmall),
                const SizedBox(width: 8),
                SeverityBadge(v.severity),
                const SizedBox(width: 6),
                Icon(_expanded ? Icons.expand_less : Icons.expand_more,
                  size: 16, color: AppColors.text3),
              ],
            ),
            const SizedBox(height: 4),
            Text(v.description,
              style: const TextStyle(fontSize: 12, color: AppColors.text2, height: 1.5)),
            if (_expanded) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color:        AppColors.surface2,
                  borderRadius: BorderRadius.circular(6),
                  border: const Border(
                    left: BorderSide(color: AppColors.accent, width: 2)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('REC: ', style: AppTheme.monoSmall.copyWith(color: AppColors.accent)),
                    Expanded(child: Text(v.recommendation,
                      style: AppTheme.monoSmall.copyWith(height: 1.6))),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ── Tech chip ──────────────────────────────────────────
class _TechChip extends StatelessWidget {
  final String label;
  const _TechChip(this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color:        AppColors.surface2,
        borderRadius: BorderRadius.circular(6),
        border:       Border.all(color: AppColors.border2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 5, height: 5,
            decoration: const BoxDecoration(
              color: AppColors.accent, shape: BoxShape.circle)),
          const SizedBox(width: 6),
          Text(label, style: AppTheme.mono.copyWith(color: AppColors.text2)),
        ],
      ),
    );
  }
}

// ── Score Ring Painter ─────────────────────────────────
class _RingPainter extends CustomPainter {
  final double score;
  final Color  color;
  const _RingPainter({required this.score, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r  = (size.width - 16) / 2;

    // Track
    canvas.drawCircle(
      Offset(cx, cy), r,
      Paint()
        ..color       = AppColors.surface3
        ..style       = PaintingStyle.stroke
        ..strokeWidth = 10,
    );

    // Fill
    final sweep = (score / 10) * 2 * pi;
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: r),
      -pi / 2,
      sweep,
      false,
      Paint()
        ..color       = color
        ..style       = PaintingStyle.stroke
        ..strokeWidth = 10
        ..strokeCap   = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.score != score;
}
