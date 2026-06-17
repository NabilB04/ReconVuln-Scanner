// screens/history_screen.dart
// Phase 3 — Daftar semua scan history yang tersimpan di SQLite.

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/scan_provider.dart';
import '../models/scan_history.dart';
import '../models/scan_result.dart';
import '../widgets/common/app_theme.dart';
import '../widgets/common/severity_badge.dart';
import 'result_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ScanProvider>().loadHistory();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('Scan History'),
        actions: [
          Consumer<ScanProvider>(
            builder: (_, provider, __) => provider.history.isEmpty
                ? const SizedBox.shrink()
                : IconButton(
                    icon: const Icon(Icons.delete_sweep_outlined, size: 20),
                    color: AppColors.text2,
                    tooltip: 'Clear all',
                    onPressed: () => _confirmClear(context, provider),
                  ),
          ),
        ],
      ),
      body: Consumer<ScanProvider>(
        builder: (context, provider, _) {
          if (!provider.historyLoaded) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.accent));
          }

          if (provider.history.isEmpty) {
            return _buildEmpty();
          }

          return ListView.builder(
            padding:     const EdgeInsets.all(16),
            itemCount:   provider.history.length,
            itemBuilder: (_, i) => _HistoryCard(
              item:     provider.history[i],
              onDelete: () => provider.deleteHistory(provider.history[i].id!),
              onTap:    () => _openDetail(context, provider.history[i]),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              border:       Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.history, size: 32, color: AppColors.text3),
          ),
          const SizedBox(height: 16),
          Text('No scan history yet',
            style: AppTheme.mono.copyWith(color: AppColors.text2, fontSize: 13)),
          const SizedBox(height: 6),
          Text('Run a scan to see results here',
            style: AppTheme.monoSmall),
        ],
      ),
    );
  }

  void _openDetail(BuildContext context, ScanHistory item) {
    try {
      final json   = jsonDecode(item.rawJson) as Map<String, dynamic>;
      final result = ScanResult.fromJson(json);
      Navigator.push(context,
        MaterialPageRoute(builder: (_) => ResultScreen(result: result)));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load detail: $e'),
          backgroundColor: AppColors.surface2));
    }
  }

  void _confirmClear(BuildContext context, ScanProvider provider) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Clear History'),
        content: const Text('Delete all scan history? This cannot be undone.',
          style: TextStyle(color: AppColors.text2)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: AppColors.text2))),
          TextButton(
            onPressed: () {
              provider.clearHistory();
              Navigator.pop(context);
            },
            child: const Text('Clear All', style: TextStyle(color: AppColors.red))),
        ],
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final ScanHistory item;
  final VoidCallback onDelete;
  final VoidCallback onTap;

  const _HistoryCard({
    required this.item,
    required this.onDelete,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = AppColors.riskColor(item.riskScore);
    final dt    = DateTime.tryParse(item.scanTime)?.toLocal();
    final timeStr = dt != null
        ? '${dt.day}/${dt.month}/${dt.year} ${dt.hour.toString().padLeft(2,'0')}:${dt.minute.toString().padLeft(2,'0')}'
        : item.scanTime;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color:        AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border:       Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            // Score indicator
            Container(
              width: 48, height: 48,
              decoration: BoxDecoration(
                color:        color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border:       Border.all(color: color.withOpacity(0.3)),
              ),
              child: Center(
                child: Text(
                  item.riskScore.toStringAsFixed(1),
                  style: TextStyle(
                    color:      color,
                    fontSize:   14,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'JetBrainsMono',
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.target,
                    style: const TextStyle(
                      fontSize:   14,
                      fontWeight: FontWeight.w500,
                      color:      AppColors.text,
                    )),
                  const SizedBox(height: 3),
                  Row(children: [
                    Text('${item.vulnCount} issues',
                      style: AppTheme.monoSmall),
                    const SizedBox(width: 8),
                    Text('·', style: AppTheme.monoSmall),
                    const SizedBox(width: 8),
                    Text(timeStr, style: AppTheme.monoSmall),
                  ]),
                ],
              ),
            ),

            // Badge + delete
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                RiskScoreBadge(score: item.riskScore, level: item.riskLevel),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: onDelete,
                  child: const Icon(Icons.delete_outline,
                    size: 16, color: AppColors.text3),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
