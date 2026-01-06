import "package:flutter/material.dart";
import "package:provider/provider.dart";
import "package:safe_guardian/core/themes/app_theme.dart";
import "package:safe_guardian/presentation/providers/auth_provider.dart";
import "package:safe_guardian/presentation/screens/login_screen.dart";
import "package:safe_guardian/presentation/screens/home_screen.dart";

class SafeGuardianApp extends StatelessWidget {
  const SafeGuardianApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "SafeGuardian",
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: Consumer<AuthProvider>(
        builder: (context, authProvider, _) {
          return authProvider.isAuthenticated ? const HomeScreen() : const LoginScreen();
        },
      ),
    );
  }
}
