import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'screens/splash_screen.dart';
import 'features/auth/screens/otp_login_screen.dart';
import 'features/auth/screens/password_login.dart';
import 'screens/home_screen.dart';
import 'features/auth/screens/personal_info.dart';
import 'app/app_shell.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Charged Bird',
      theme: AppTheme.lightTheme,
      initialRoute: '/',
      debugShowCheckedModeBanner: false,
      routes: {
        '/': (_) => const SplashScreen(),
        '/login': (_) => const PhoneAuthScreen(),
        '/password-login': (_) => const PasswordLoginScreen(),
        '/home': (_) => const AppShell(),
        '/personal-info': (_) => const PersonalInfoScreen(),
      },
    );
  }
}
