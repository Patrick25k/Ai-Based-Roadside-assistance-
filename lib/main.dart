import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'config/app_theme.dart';
import 'config/app_routes.dart';
import 'services/auth_service.dart';
import 'services/demo_data_service.dart';

/// AI-Based Roadside Assistance Mobile Application
///
/// ✅ Firebase Integration Ready
/// For Firebase: Ensure firebase_options.dart is configured with your project credentials
/// For Demo Mode: Remove Firebase initialization code below
const bool useFirebase = false; // Set to true when Firebase is configured

/// AI-Based Roadside Assistance Mobile Application
///
/// Supports both Firebase production mode and offline demo mode.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock orientation to portrait
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  // Set status bar style
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

  // ── Firebase or Demo Initialization ──
  if (useFirebase) {
    // Initialize Firebase with platform-specific options
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    debugPrint('🔥 Firebase initialized - PRODUCTION MODE');
  } else {
    // Demo mode initialization
    DemoDataService().enableDemoMode();
    DemoDataService().initializeDemoData();
    debugPrint('🚗 RoadAssist AI — Running in DEMO MODE');
  }

  runApp(const RoadAssistApp());
}

/// Root application widget.
class RoadAssistApp extends StatelessWidget {
  const RoadAssistApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthService()),
      ],
      child: MaterialApp(
        title: 'RoadAssist AI',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        initialRoute: AppRoutes.splash,
        onGenerateRoute: AppRoutes.generateRoute,
      ),
    );
  }
}
