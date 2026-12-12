import 'package:cookie_jar/cookie_jar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'config/app_colors.dart';
import 'config/routes/routes.dart';
import 'repositories/auth_repository.dart';
import 'services/dio.dart';
import 'services/storage.dart';
import 'view_models/auth/auth_bloc.dart';
import 'view_models/auth/auth_event.dart';
import 'view_models/auth/auth_state.dart';
import 'views/view.dart';

Future<void> main() async {
  await dotenv.load();
  DioClient.cookieJar = PersistCookieJar(storage: CookieStorage());
  const tokenStorage = TokenStorage();
  final dioClient = DioClient(tokenStorage);
  final authRepository = AuthRepository(dioClient, tokenStorage);

  runApp(MyApp(authRepository: authRepository));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.authRepository});

  final AuthRepository authRepository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthBloc(authRepository)..add(const AuthCheckRequested()),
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
          fontFamily: 'GoogleSansFlex',
          snackBarTheme: SnackBarThemeData(
            backgroundColor: AppColors.green.shade800,
            contentTextStyle: TextStyle(color: Colors.white),
          ),
        ),
        home: BlocBuilder<AuthBloc, AuthState>(
          buildWhen: (previous, current) =>
              (previous is AuthInitial || previous is AuthLoading) &&
              (current is AuthAuthenticated || current is AuthUnauthenticated),
          builder: (context, state) {
            if (state is AuthAuthenticated) {
              return const HomeScreen();
            }
            if (state is AuthUnauthenticated) {
              return const LoginScreen();
            }
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          },
        ),
        onGenerateRoute: Routes.generateRoute,
      ),
    );
  }
}
