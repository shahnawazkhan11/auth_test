import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'login.dart';
import 'register.dart';
import 'home.dart';

class AuthHelper {
  static final _authBox = Hive.box('auth');

  static bool isLoggedIn() {
    final isLoggedIn = _authBox.get('isLoggedIn');
    return isLoggedIn == true;
  }

  static String? getCurrentUsername() {
    return _authBox.get('username');
  }

  static bool validateCredentials(String username, String password) {
    final storedUsername = _authBox.get('username');
    final storedPassword = _authBox.get('password');
    return storedUsername == username && storedPassword == password;
  }

  static bool registerUser(String username, String password) {
    try {
      _authBox.put('username', username);
      _authBox.put('password', password);
      _authBox.put('isLoggedIn', false);
      return true;
    } catch (e) {
      return false;
    }
  }

  static void logout() {
    _authBox.put('isLoggedIn', false);
  }

  static void loginUser() {
    _authBox.put('isLoggedIn', true);
  }

  static bool userExists() {
    return _authBox.get('username') != null;
  }

  static void clearAllAuthData() {
    _authBox.clear();
  }
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  @override
  void initState() {
    super.initState();
    _checkExistingUser();
  }

  void _checkExistingUser() {
    if (AuthHelper.isLoggedIn()) {
      final username = AuthHelper.getCurrentUsername();
      if (username != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => HomeScreen(username: username),
            ),
          );
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (AuthHelper.userExists()) {
      return const LoginScreen();
    } else {
      return const RegisterScreen();
    }
  }
}
