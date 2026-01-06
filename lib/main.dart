import "package:flutter/material.dart";
import "package:provider/provider.dart";
import "package:safe_guardian/core/app.dart";
import "package:safe_guardian/presentation/providers/auth_provider.dart";

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => AuthProvider(),
      child: const SafeGuardianApp(),
    ),
  );
}
