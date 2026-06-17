// widgets/common/severity_badge.dart
import 'package:flutter/material.dart';
import 'app_theme.dart';

class SeverityBadge extends StatelessWidget {
  final String severity;
  final double fontSize;

  const SeverityBadge(this.severity, {super.key, this.fontSize = 10});

  @override
  Widget build(BuildContext context) {
    final color = AppColors.severityColor(severity);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color:        color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(4),
        border:       Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        severity.toUpperCase(),
        style: AppTheme.mono.copyWith(
          color:      color,
          fontSize:   fontSize,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class RiskScoreBadge extends StatelessWidget {
  final double score;
  final String level;

  const RiskScoreBadge({super.key, required this.score, required this.level});

  @override
  Widget build(BuildContext context) {
    final color = AppColors.riskColor(score);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color:        color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(6),
        border:       Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            score.toStringAsFixed(1),
            style: TextStyle(
              color:      color,
              fontSize:   14,
              fontWeight: FontWeight.w700,
              fontFamily: 'JetBrainsMono',
            ),
          ),
          Text(
            '/10  $level',
            style: TextStyle(
              color:    color.withOpacity(0.7),
              fontSize: 11,
              fontFamily: 'JetBrainsMono',
            ),
          ),
        ],
      ),
    );
  }
}
