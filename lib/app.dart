import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_strings.dart';
import 'core/theme/app_theme.dart';
import 'presentation/providers/session_provider.dart';
import 'presentation/screens/home_dashboard_screen.dart';
import 'presentation/screens/role_login_screen.dart';

class BitePlateApp extends StatelessWidget {
  const BitePlateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppStrings.appName,
      theme: AppTheme.light,
      home: Consumer<SessionProvider>(
        builder: (context, session, _) => session.isSignedIn
            ? const HomeDashboardScreen()
            : const RoleLoginScreen(),
      ),
    );
  }
}
