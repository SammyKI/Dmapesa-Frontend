

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import 'home_screen.dart';

class AuthCallbackScreen extends StatefulWidget {
  final String token;
  const AuthCallbackScreen({super.key, required this.token});

  @override
  AuthCallbackScreenState createState() => AuthCallbackScreenState();
}

class AuthCallbackScreenState extends State<AuthCallbackScreen> {
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _handleAuth();
  }

  void _handleAuth() async {
    try {
      // 1. Fetch the CR Number from your backend using the token
      final String crNumber = await ApiService.fetchCrNumber(widget.token);
      
      if (!mounted) return;

      // 2. Update Auth Provider State
      Provider.of<AuthProvider>(context, listen: false).login(crNumber);
      
      // 3. Redirect to Home and clear the navigation stack
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: _isLoading
            ? const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 20),
                  Text("Authenticating..."),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 60),
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      "Auth Failed: $_errorMessage", 
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.redAccent),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context), 
                    child: const Text("Return to Login"),
                  ),
                ],
              ),
      ),
    );
  }
}