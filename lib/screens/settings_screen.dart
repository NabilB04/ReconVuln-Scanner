// screens/settings_screen.dart
// Konfigurasi backend URL (ngrok / local network / VPS).

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/scan_provider.dart';
import '../services/api_service.dart';
import '../widgets/common/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _urlCtrl;
  bool _checking = false;
  String? _healthStatus;

  @override
  void initState() {
    super.initState();
    _urlCtrl = TextEditingController(
      text: context.read<ScanProvider>().backendUrl,
    );
  }

  @override
  void dispose() {
    _urlCtrl.dispose();
    super.dispose();
  }

  Future<void> _checkHealth() async {
    setState(() { _checking = true; _healthStatus = null; });
    ApiService.baseUrl = _urlCtrl.text.trim();
    final ok = await ApiService.checkHealth();
    setState(() {
      _checking     = false;
      _healthStatus = ok ? 'Backend reachable ✓' : 'Cannot reach backend ✗';
    });
  }

  void _save() {
    final url = _urlCtrl.text.trim();
    context.read<ScanProvider>().setBackendUrl(url);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content:         Text('Backend URL saved'),
        backgroundColor: AppColors.surface2,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Backend URL section
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color:        AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border:       Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('BACKEND URL',
                  style: AppTheme.label.copyWith(letterSpacing: 0.1)),
                const SizedBox(height: 12),

                TextField(
                  controller: _urlCtrl,
                  style:      AppTheme.mono.copyWith(color: AppColors.text, fontSize: 13),
                  decoration: const InputDecoration(
                    hintText:    'https://abc123.ngrok.io',
                    prefixIcon:  Icon(Icons.cloud_outlined, size: 18, color: AppColors.text3),
                    contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  ),
                  autocorrect: false,
                ),
                const SizedBox(height: 8),

                // Health status
                if (_healthStatus != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: (_healthStatus!.contains('✓') ? AppColors.green : AppColors.red)
                          .withOpacity(0.08),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(_healthStatus!,
                      style: AppTheme.monoSmall.copyWith(
                        color: _healthStatus!.contains('✓')
                            ? AppColors.green : AppColors.red,
                      )),
                  ),

                const SizedBox(height: 12),

                Row(children: [
                  // Test connection
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _checking ? null : _checkHealth,
                      style: OutlinedButton.styleFrom(
                        side:  const BorderSide(color: AppColors.border2),
                        foregroundColor: AppColors.text2,
                      ),
                      icon: _checking
                          ? const SizedBox(width: 14, height: 14,
                              child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.accent))
                          : const Icon(Icons.wifi_tethering, size: 16),
                      label: Text('Test',
                        style: AppTheme.mono.copyWith(color: AppColors.text2)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Save
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _save,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        foregroundColor: AppColors.bg,
                      ),
                      icon:  const Icon(Icons.save_outlined, size: 16),
                      label: Text('Save',
                        style: AppTheme.mono.copyWith(color: AppColors.bg, fontWeight: FontWeight.w600)),
                    ),
                  ),
                ]),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Ngrok guide
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color:        AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border:       Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('HOW TO CONNECT',
                  style: AppTheme.label.copyWith(letterSpacing: 0.1)),
                const SizedBox(height: 12),
                const _Step('1', 'Start Python backend',
                    'python main.py --serve --port 5000'),
                const _Step('2', 'Start ngrok tunnel',
                    'ngrok http 5000'),
                const _Step('3', 'Copy the HTTPS URL',
                    'e.g. https://abc123.ngrok.io'),
                const _Step('4', 'Paste URL above and save', ''),
                const SizedBox(height: 8),
                Text(
                  'For local network: use http://192.168.x.x:5000\n'
                  'For emulator: use http://10.0.2.2:5000',
                  style: AppTheme.monoSmall.copyWith(color: AppColors.text3, height: 1.7),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // App info
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color:        AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border:       Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ABOUT', style: AppTheme.label.copyWith(letterSpacing: 0.1)),
                const SizedBox(height: 12),
                const _InfoRow('App',     'ReconVuln Scanner'),
                const _InfoRow('Version', '1.0.0'),
                const _InfoRow('Stack',   'Flutter + Python'),
                const _InfoRow('Purpose', 'Portfolio · Authorized Testing Only'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  final String num, title, code;
  const _Step(this.num, this.title, this.code);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 20, height: 20,
            decoration: BoxDecoration(
              color:        AppColors.accent.withOpacity(0.12),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Center(child: Text(num,
              style: AppTheme.monoSmall.copyWith(color: AppColors.accent, fontSize: 10))),
          ),
          const SizedBox(width: 10),
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                style: const TextStyle(fontSize: 13, color: AppColors.text)),
              if (code.isNotEmpty) ...[
                const SizedBox(height: 3),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color:        AppColors.surface2,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(code,
                    style: AppTheme.monoSmall.copyWith(color: AppColors.accent)),
                ),
              ],
            ],
          )),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label, value;
  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTheme.mono.copyWith(color: AppColors.text2)),
        Text(value,  style: AppTheme.mono.copyWith(color: AppColors.text, fontSize: 12)),
      ],
    ),
  );
}
