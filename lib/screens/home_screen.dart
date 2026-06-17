// screens/home_screen.dart
// Halaman utama — input URL, scan button, progress, log output.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/scan_provider.dart';
import '../widgets/common/app_theme.dart';
import 'result_screen.dart';
import 'history_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _urlController   = TextEditingController();
  final _scrollController = ScrollController();
  bool _authorized       = false;

  @override
  void dispose() {
    _urlController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _startScan() {
    final url = _urlController.text.trim();
    if (url.isEmpty) return;
    FocusScope.of(context).unfocus();
    context.read<ScanProvider>().runScan(url);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Row(
          children: [
            Container(
              width: 28, height: 28,
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.accent),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Icon(Icons.radar, size: 14, color: AppColors.accent),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('ReconVuln', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                Text('Scanner v1.0', style: AppTheme.monoSmall.copyWith(color: AppColors.accent)),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.history, size: 20),
            color: AppColors.text2,
            tooltip: 'Scan History',
            onPressed: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const HistoryScreen())),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined, size: 20),
            color: AppColors.text2,
            tooltip: 'Settings',
            onPressed: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const SettingsScreen())),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Consumer<ScanProvider>(
        builder: (context, provider, _) {
          // Auto-navigate ke result screen setelah scan done
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (provider.status == ScanStatus.done && provider.result != null) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ResultScreen(result: provider.result!),
                ),
              ).then((_) => provider.reset());
            }
          });

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Disclaimer
                _buildDisclaimer(),
                const SizedBox(height: 16),

                // Scan input card
                _buildScanCard(provider),
                const SizedBox(height: 16),

                // Progress (visible saat scanning)
                if (provider.status == ScanStatus.scanning)
                  _buildProgress(provider),

                // Error
                if (provider.status == ScanStatus.error)
                  _buildError(provider.errorMsg ?? 'Unknown error'),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDisclaimer() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color:        AppColors.yellow.withOpacity(0.07),
        borderRadius: BorderRadius.circular(8),
        border:       Border.all(color: AppColors.yellow.withOpacity(0.18)),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, size: 14, color: Color(0xFFFBBF24)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Authorized testing only. Only scan targets you own or have explicit permission to test.',
              style: AppTheme.monoSmall.copyWith(color: const Color(0xFFFBBF24)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScanCard(ScanProvider provider) {
    final scanning = provider.status == ScanStatus.scanning;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color:        AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border:       Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // URL input
          TextField(
            controller:  _urlController,
            enabled:     !scanning,
            style:       AppTheme.mono.copyWith(color: AppColors.text, fontSize: 14),
            decoration: const InputDecoration(
              hintText:    'https://example.com',
              prefixIcon:  Icon(Icons.link, size: 18, color: AppColors.text3),
              contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            ),
            onSubmitted: (_) => _canScan ? _startScan() : null,
            textInputAction: TextInputAction.go,
            autocorrect: false,
          ),
          const SizedBox(height: 12),

          // Consent checkbox
          GestureDetector(
            onTap: scanning ? null : () => setState(() => _authorized = !_authorized),
            child: Row(
              children: [
                SizedBox(
                  width: 20, height: 20,
                  child: Checkbox(
                    value:          _authorized,
                    onChanged:      scanning ? null : (v) => setState(() => _authorized = v!),
                    activeColor:    AppColors.accent,
                    side:           const BorderSide(color: AppColors.border2),
                    shape:          RoundedRectangleBorder(borderRadius: BorderRadius.circular(3)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'I confirm I have authorization to scan this target',
                    style: AppTheme.monoSmall.copyWith(color: AppColors.text2),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Scan button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _canScan && !scanning ? _startScan : null,
              style: ElevatedButton.styleFrom(
                backgroundColor:          AppColors.accent,
                disabledBackgroundColor:  AppColors.accent.withOpacity(0.3),
                foregroundColor:          AppColors.bg,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              icon: scanning
                ? const SizedBox(
                    width: 14, height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.bg),
                  )
                : const Icon(Icons.radar, size: 16),
              label: Text(
                scanning ? 'SCANNING...' : 'SCAN',
                style: AppTheme.mono.copyWith(
                  color:      scanning ? AppColors.bg.withOpacity(0.5) : AppColors.bg,
                  fontWeight: FontWeight.w600,
                  fontSize:   13,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool get _canScan =>
      _authorized && _urlController.text.trim().isNotEmpty;

  Widget _buildProgress(ScanProvider provider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color:        AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border:       Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value:            provider.progress,
              backgroundColor:  AppColors.surface3,
              valueColor: const AlwaysStoppedAnimation(AppColors.accent),
              minHeight: 3,
            ),
          ),
          const SizedBox(height: 12),

          // Step pills
          Wrap(
            spacing: 6, runSpacing: 6,
            children: List.generate(kScanSteps.length, (i) {
              final isDone    = i < provider.currentStep;
              final isRunning = i == provider.currentStep;
              return _StepPill(
                label:     kScanSteps[i],
                isDone:    isDone,
                isRunning: isRunning,
              );
            }),
          ),
          const SizedBox(height: 12),

          // Log output
          Container(
            height: 110,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color:        const Color(0xFF060810),
              borderRadius: BorderRadius.circular(6),
              border:       Border.all(color: AppColors.border),
            ),
            child: ListView.builder(
              controller: _scrollController,
              itemCount:  provider.logs.length,
              itemBuilder: (_, i) {
                final log   = provider.logs[i];
                final color = log.contains('failed') || log.contains('error')
                    ? AppColors.red
                    : log.contains('complete') || log.contains('OK')
                        ? AppColors.green
                        : log.contains('warn') ? AppColors.yellow
                        : AppColors.text3;
                return Text(log,
                  style: AppTheme.monoSmall.copyWith(color: color, height: 1.6));
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError(String msg) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color:        AppColors.red.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
        border:       Border.all(color: AppColors.red.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, size: 16, color: AppColors.red),
          const SizedBox(width: 10),
          Expanded(child: Text(msg,
            style: AppTheme.monoSmall.copyWith(color: AppColors.red))),
        ],
      ),
    );
  }
}

class _StepPill extends StatelessWidget {
  final String label;
  final bool isDone, isRunning;
  const _StepPill({required this.label, required this.isDone, required this.isRunning});

  @override
  Widget build(BuildContext context) {
    final color = isDone    ? AppColors.green
                : isRunning ? AppColors.accent
                : AppColors.text3;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color:        color.withOpacity(isRunning || isDone ? 0.1 : 0),
        borderRadius: BorderRadius.circular(4),
        border:       Border.all(color: color.withOpacity(isDone || isRunning ? 0.4 : 0.15)),
      ),
      child: Text(label, style: AppTheme.monoSmall.copyWith(color: color, fontSize: 10)),
    );
  }
}
