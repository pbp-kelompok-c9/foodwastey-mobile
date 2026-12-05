import 'package:flutter/material.dart';
import 'package:foodwastey_mobile/modules/food_waste_reporting/services/report_service.dart';
import 'package:provider/provider.dart';

import 'core/theme.dart';
import 'modules/auth/services/auth_service.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const FoodWasteyApp());
}

class FoodWasteyApp extends StatelessWidget {
  const FoodWasteyApp({super.key, this.authService});

  /// Dapat diganti saat testing.
  final AuthService? authService;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // provider untuk masing-masing modul
        ChangeNotifierProvider(create: (_) => (authService ?? AuthService())..restore()),
        ChangeNotifierProvider(create: (context) => ReportService(api: context.read<AuthService>().api)),
      ],
      child: MaterialApp(
        title: 'FoodWastey',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: const HomeScreen(),
      ),
    );
  }
}
