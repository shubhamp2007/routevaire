import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'widgets/labeled_field.dart';

import 'package:routevaire/config/routes/routes_name.dart';
import 'package:routevaire/utils/auth_validators.dart';
import 'package:routevaire/view_models/auth/auth_bloc.dart';
import 'package:routevaire/view_models/auth/auth_event.dart';
import 'package:routevaire/view_models/auth/auth_state.dart';
import 'package:routevaire/views/auth/widgets/auth_layout.dart';
import 'package:routevaire/config/app_colors.dart';
import 'package:routevaire/utils/helpers.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _hidePassword = true;
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String? _emailError;
  String? _passwordError;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final emailError = AuthValidators.email(email);
    final passwordError = AuthValidators.requiredField(password, 'Password');
    setState(() {
      _emailError = emailError;
      _passwordError = passwordError;
    });
    if (emailError != null || passwordError != null) return;
    context.read<AuthBloc>().add(
      AuthLoginRequested(email: email, password: password),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listenWhen: (previous, current) => ModalRoute.of(context)?.isCurrent ?? true,
      listener: (context, state) {
        if (state is AuthFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(capitalize(state.message)),
              backgroundColor: AppColors.red.shade700,
            ),
          );
        } else if (state is AuthAuthenticated) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Logged in successfully')),
          );
          Navigator.pushNamedAndRemoveUntil(
            context,
            RouteName.homeScreen,
            (route) => false,
          );
        }
      },
      builder: (context, state) {
        return AuthLayout(
          title: 'Welcome back',
          subtitle: "Don't have an account?",
          actionText: 'Sign up',
          showBackButton: false,
          isLoading: state is AuthLoading,
          isButtonEnabled:
              _emailError == null &&
              _passwordError == null &&
              _emailController.text.isNotEmpty &&
              _passwordController.text.isNotEmpty,
          onContinue: _submit,
          onActionPressed: () {
            Navigator.pushReplacementNamed(context, RouteName.signupScreen);
          },
          children: [
            LabeledField(
              controller: _emailController,
              label: 'Email*',
              hint: 'Enter email',
              errorText: _emailError,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              onChanged: (value) {
                setState(() {
                  _emailError = AuthValidators.email(value);
                });
              },
              isValid: _emailError == null && _emailController.text.isNotEmpty,
            ),
            const SizedBox(height: 24),
            LabeledField(
              controller: _passwordController,
              label: 'Password*',
              hint: 'Enter Password',
              errorText: _passwordError,
              obscure: _hidePassword,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              onChanged: (value) {
                setState(() {
                  _passwordError = AuthValidators.requiredField(
                    value,
                    'Password',
                  );
                });
              },
              isValid:
                  _passwordError == null && _passwordController.text.isNotEmpty,
              onSubmitted: (_) => _submit(),
              onToggleObscure: () {
                setState(() {
                  _hidePassword = !_hidePassword;
                });
              },
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {
                  Navigator.pushNamed(context, RouteName.forgotPasswordScreen);
                },
                child: const Text(
                  'Forgot password?',
                  style: TextStyle(color: Colors.white, fontSize: 13),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
