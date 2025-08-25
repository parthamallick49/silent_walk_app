import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/walk_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/walk_session_screen.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SilentWalkApp());
}

class SilentWalkApp extends StatelessWidget {
  const SilentWalkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => WalkProvider()),
      ],
      child: MaterialApp(
        title: 'SilentWalk',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        initialRoute: '/',
        routes: {
          '/': (ctx) => const SplashScreen(),
          '/login': (ctx) => const LoginScreen(),
          '/signup': (ctx) => const SignupScreen(),
          '/home': (ctx) => const HomeScreen(),
        },
        onGenerateRoute: (settings) {
          // dynamic route for walk session
          if (settings.name == '/walk_session') {
            final args = settings.arguments as Map<String, dynamic>?;

            final startPoint = args?['startPoint'] as gmaps.LatLng?;
            final endPoint = args?['endPoint'] as gmaps.LatLng?;

            if (startPoint == null || endPoint == null) {
              // fallback if arguments are missing
              return MaterialPageRoute(
                builder: (_) => const Scaffold(
                  body: Center(child: Text('Invalid walk session data')),
                ),
              );
            }

            return MaterialPageRoute(
              builder: (_) => WalkSessionScreen(
                startPoint: startPoint,
                endPoint: endPoint,
              ),
            );
          }
          return null; // fallback
        },

      ),
    );
  }
}
