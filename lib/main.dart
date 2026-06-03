

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:app_links/app_links.dart';
import 'dart:async';
import 'firebase_options.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/auth_callback.dart';
import 'providers/auth_provider.dart';

// Global key to manage navigation without context
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final authProvider = AuthProvider();
  await authProvider.loadAuth();

  runApp(
    ChangeNotifierProvider.value(
      value: authProvider,
      child: const DeepLinkHandler(
        child: MyApp(),
      ),
    ),
  );
}

class DeepLinkHandler extends StatefulWidget {
  final Widget child;
  const DeepLinkHandler({super.key, required this.child});

  @override
  State<DeepLinkHandler> createState() => _DeepLinkHandlerState();
}

class _DeepLinkHandlerState extends State<DeepLinkHandler> {
  late AppLinks _appLinks;
  StreamSubscription<Uri>? _sub;

  @override
  void initState() {
    super.initState();
    _appLinks = AppLinks();
    _handleIncomingLinks();
    _checkInitialLink();
  }

  void _handleRedirect(Uri uri) {
    debugPrint("DEBUG: Full URI received: $uri");

    // Deriv OAuth often returns the token in the fragment (e.g., #token=...)
    // or as a query parameter (e.g., ?token=...)
    String? token = uri.queryParameters['token'] ?? 
                    uri.queryParameters['oauth_token'] ?? 
                    Uri.splitQueryString(uri.fragment)['token'];

    // Fallback: If not found, check path segments
    if (token == null && uri.pathSegments.isNotEmpty) {
      final lastSegment = uri.pathSegments.last;
      if (lastSegment != "auth") {
        token = lastSegment;
      }
    }

    if (token != null) {
      debugPrint("DEBUG: Successfully extracted token: $token");
      
      // Ensure we navigate to the callback screen
      navigatorKey.currentState?.push(
        MaterialPageRoute(builder: (_) => AuthCallbackScreen(token: token!)),
      );
    } else {
      debugPrint("DEBUG: Failed to extract a valid token from URI: $uri");
    }
  }

  void _handleIncomingLinks() {
    _sub = _appLinks.uriLinkStream.listen((Uri? uri) {
      if (uri != null) _handleRedirect(uri);
    });
  }

  Future<void> _checkInitialLink() async {
    final uri = await _appLinks.getInitialLink();
    if (uri != null) {
      // Small delay to ensure the Navigator is ready to receive routes
      Future.delayed(const Duration(milliseconds: 500), () {
        _handleRedirect(uri);
      });
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'DmaPesa',
      theme: ThemeData(
        textTheme: GoogleFonts.notoSansTextTheme(
          Theme.of(context).textTheme,
        ),
        primarySwatch: Colors.green,
        useMaterial3: true,
      ),
      home: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          return auth.isLoggedIn ? const HomeScreen() : const LoginScreen();
        },
      ),
    );
  }
}







