// main.dart — Entry point ReconVuln Flutter app

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'providers/scan_provider.dart';
import 'screens/home_screen.dart';
import 'widgets/common/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Status bar transparan, ikon terang
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor:           Colors.transparent,
    statusBarIconBrightness:  Brightness.light,
    systemNavigationBarColor: AppColors.bg,
  ));

  // Portrait only
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(
    ChangeNotifierProvider(
      create: (_) => ScanProvider(),
      child:  const ReconVulnApp(),
    ),
  );
}

class ReconVulnApp extends StatelessWidget {
  const ReconVulnApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title:        'ReconVuln Scanner',
      debugShowCheckedModeBanner: false,
      theme:        AppTheme.dark,
      home:         const HomeScreen(),
    );
  }
}
