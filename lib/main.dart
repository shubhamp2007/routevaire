import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'config/routes/routes.dart';
import 'config/routes/routes_name.dart';
import 'config/app_colors.dart';

Future<void> main() async {
  await dotenv.load();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Routeviare',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.dark,
          primary: AppColors.primary.shade100,
          onPrimary: AppColors.primary.shade500,
          surface: AppColors.neutral.shade900,
          onSurface: AppColors.neutral.shade50,
        ),
        textTheme: GoogleFonts.googleSansFlexTextTheme(
          ThemeData(brightness: .dark).textTheme,
        ),
      ),
      initialRoute: RouteName.loginScreen,
      onGenerateRoute: Routes.generateRoute,
    );
  }
}
