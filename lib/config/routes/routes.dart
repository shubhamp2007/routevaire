import 'package:flutter/material.dart';

import '../../views/view.dart';
import 'routes_name.dart';

class VerifyOtpArgs {
  final String email;
  final bool isPasswordReset;

  const VerifyOtpArgs({required this.email, this.isPasswordReset = false});
}

class Routes {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case RouteName.loginScreen:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case RouteName.signupScreen:
        return MaterialPageRoute(builder: (_) => const SignupScreen());
      case RouteName.verifyOtpScreen:
        final args =
            settings.arguments as VerifyOtpArgs? ??
            const VerifyOtpArgs(email: '');
        return MaterialPageRoute(
          builder: (_) => VerifyOtpScreen(
            email: args.email,
            isPasswordReset: args.isPasswordReset,
          ),
        );
      case RouteName.forgotPasswordScreen:
        return MaterialPageRoute(builder: (_) => const ForgotPasswordScreen());
      case RouteName.changePasswordScreen:
        final resetToken = settings.arguments as String? ?? '';
        return MaterialPageRoute(
          builder: (_) => ChangePasswordScreen(resetToken: resetToken),
        );
      case RouteName.homeScreen:
        return MaterialPageRoute(builder: (_) => HomeScreen());
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text('No route defined for ${settings.name}')),
          ),
        );
    }
  }
}
