import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:roadside_assist/config/app_theme.dart';
import 'package:roadside_assist/screens/splash_screen.dart';
import 'package:roadside_assist/services/auth_service.dart';

void main() {
  testWidgets('Splash screen renders title and subtitle', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AuthService(),
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          home: const SplashScreen(),
          // Intercept all routes so navigation doesn't hit Firebase-dependent screens
          onGenerateRoute: (settings) {
            return MaterialPageRoute(
              builder: (_) => const Scaffold(body: Text('Mock Route')),
            );
          },
        ),
      ),
    );

    // Verify splash screen content
    expect(find.text('RoadAssist AI'), findsOneWidget);
    expect(find.text('Smart Roadside Assistance'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Advance past the 3-second Future.delayed timer
    await tester.pump(const Duration(seconds: 4));
    // Let remaining animations settle
    await tester.pumpAndSettle();
  });
}
