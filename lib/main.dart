import 'package:flutter/material.dart';
import 'package:qboardfrontend/home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'routes.dart';

// Import all your screens
import 'profile_screen.dart';
import 'login_screen.dart';
import 'connection_screen.dart';
import 'settings_screen.dart';
import 'send_layout_bluetooth.dart';

void main() {
  runApp(const QboardApp());
}

class QboardApp extends StatefulWidget {
  const QboardApp({super.key});

  @override
  State<QboardApp> createState() => _QboardAppState();
}

class _QboardAppState extends State<QboardApp> {
  late Future<bool> _loginCheckFuture;
  bool _isInitialized = false;
  late Map<String, WidgetBuilder> _routes;

  @override
  void initState() {
    super.initState();
    _routes = _buildRoutes();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    try {
      _loginCheckFuture = _checkLoginStatus();
      await _loginCheckFuture;
      if (mounted) {
        setState(() => _isInitialized = true);
      }
    } catch (e) {
      debugPrint('Initialization error: $e');
      if (mounted) {
        setState(
          () => _isInitialized = true,
        ); // Still show UI even if init failed
      }
    }
  }

  Future<bool> _checkLoginStatus() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('token')?.isNotEmpty ?? false;
    } catch (e) {
      debugPrint('Error checking login status: $e');
      return false;
    }
  }

  Map<String, WidgetBuilder> _buildRoutes() {
    return {
      AppRoutes.home: (_) => const QboardHomeScreen(),
      AppRoutes.login: (_) => const LoginScreen(),
      AppRoutes.profile: (_) => const ProfileScreen(),
      AppRoutes.settings: (_) => const SettingsScreen(),
      AppRoutes.connect: (_) => const ConnectionScreen(),
      AppRoutes.sendBluetooth: (_) => const SendLayoutBluetoothScreen(),
    };
  }

  Route<dynamic> _generateRoute(RouteSettings settings) {
    debugPrint('Generating route for: ${settings.name}');

    // Handle null or empty route names
    if (settings.name == null || settings.name!.isEmpty) {
      return _errorRoute('Invalid route');
    }

    // Check if route exists
    final routeName = settings.name!;
    final builder = _routes[routeName];

    if (builder != null) {
      return MaterialPageRoute(builder: builder, settings: settings);
    }

    // Handle unknown routes
    return _errorRoute('Route not found');
  }

  MaterialPageRoute _errorRoute(String message) {
    return MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: Center(
          child: Text(
            message,
            style: const TextStyle(color: Colors.red, fontSize: 18),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return const MaterialApp(
        home: Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }

    return FutureBuilder<bool>(
      future: _loginCheckFuture,
      builder: (context, snapshot) {
        // Show loading while waiting for auth check
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const MaterialApp(
            home: Scaffold(body: Center(child: CircularProgressIndicator())),
          );
        }

        // Handle errors in auth check
        if (snapshot.hasError) {
          debugPrint('Auth check error: ${snapshot.error}');
          return MaterialApp(
            home: Scaffold(
              body: Center(child: Text('Error: ${snapshot.error}')),
            ),
          );
        }

        // Determine initial route based on auth status
        final isLoggedIn = snapshot.data ?? false;
        final initialRoute = isLoggedIn ? AppRoutes.home : AppRoutes.login;

        return MaterialApp(
          title: 'Qboard',
          debugShowCheckedModeBanner: false,
          theme: ThemeData.dark().copyWith(
            scaffoldBackgroundColor: Colors.black,
          ),
          initialRoute: initialRoute,
          routes: _routes,
          onGenerateRoute: _generateRoute,
          onUnknownRoute: (settings) => _errorRoute('Unknown route'),
        );
      },
    );
  }
}
