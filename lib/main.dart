import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_fonts/google_fonts.dart';

import 'config/app_colors.dart';
import 'config/routes/routes.dart';
import 'config/routes/routes_name.dart';
import 'repositories/auth_repository.dart';
import 'service.dart';
import 'view_models/auth/auth_bloc.dart';

Future<void> main() async {
  await dotenv.load();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthBloc(AuthRepository(DioClient())),
      child: MaterialApp(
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
          snackBarTheme: SnackBarThemeData(
            backgroundColor: AppColors.green.shade800,
            contentTextStyle: TextStyle(color: Colors.white),
          ),
        ),
        initialRoute: RouteName.loginScreen,
        onGenerateRoute: Routes.generateRoute,
      ),
    );
  }
}
