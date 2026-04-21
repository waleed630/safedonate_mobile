import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_colors.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/notifications/notification_provider.dart';
import 'shared/navigation/app_router.dart';

class SafeDonateApp extends StatefulWidget {
  const SafeDonateApp({super.key, required this.auth});

  final AuthProvider auth;

  @override
  State<SafeDonateApp> createState() => _SafeDonateAppState();
}

class _SafeDonateAppState extends State<SafeDonateApp> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotificationProvider>().init();
    });
  }

  @override
  Widget build(BuildContext context) {
    final router = createAppRouter(widget.auth);
    final theme = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary, primary: AppColors.primary, secondary: AppColors.accent),
      scaffoldBackgroundColor: AppColors.background,
      textTheme: GoogleFonts.interTextTheme(),
      appBarTheme: AppBarTheme(
        titleTextStyle: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
      ),
    );
    return MaterialApp.router(
      title: 'SafeDonate',
      theme: theme,
      routerConfig: router,
    );
  }
}
