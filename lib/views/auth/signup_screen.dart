import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'widgets/auth_layout.dart';
import 'widgets/labeled_field.dart';

import 'package:routevaire/config/routes/routes.dart';
import 'package:routevaire/config/routes/routes_name.dart';
import 'package:routevaire/utils/auth_validators.dart';
import 'package:routevaire/view_models/auth/auth_bloc.dart';
import 'package:routevaire/view_models/auth/auth_event.dart';
import 'package:routevaire/view_models/auth/auth_state.dart';
import 'package:routevaire/config/app_colors.dart';
import 'package:routevaire/utils/helpers.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  bool _hidePassword = true;
  bool _hideConfirm = true;
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  String? _emailError;
  String? _passwordError;
  String? _confirmError;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _submit() {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirm = _confirmController.text;
    final emailError = AuthValidators.email(email);
    final passwordError = AuthValidators.strongPassword(password);
    final confirmError = AuthValidators.confirmPassword(confirm, password);
    setState(() {
      _emailError = emailError;
      _passwordError = passwordError;
      _confirmError = confirmError;
    });
    if (emailError != null || passwordError != null || confirmError != null) {
      return;
    }
    context.read<AuthBloc>().add(
      AuthRegisterRequested(email: email, password: password),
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
        } else if (state is AuthRegistered) {
          Navigator.pushNamed(
            context,
            RouteName.verifyOtpScreen,
            arguments: VerifyOtpArgs(email: state.email),
          );
        }
      },
      builder: (context, state) {
        return AuthLayout(
          title: 'Create your account',
          subtitle: 'Already have an account?',
          actionText: 'Log in',
          isLoading: state is AuthLoading,
          isButtonEnabled:
              _emailError == null &&
              _passwordError == null &&
              _confirmError == null &&
              _emailController.text.isNotEmpty &&
              _passwordController.text.isNotEmpty &&
              _confirmController.text.isNotEmpty,
          onContinue: _submit,
          onActionPressed: () {
            Navigator.pushReplacementNamed(context, RouteName.loginScreen);
          },
          children: [
            LabeledField(
              controller: _emailController,
              label: 'Email*',
              hint: 'Enter email',
              errorText: _emailError,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              isValid: _emailError == null && _emailController.text.isNotEmpty,
              onChanged: (value) {
                setState(() {
                  _emailError = AuthValidators.email(value);
                });
              },
            ),
            const SizedBox(height: 24),
            LabeledField(
              controller: _passwordController,
              label: 'Password*',
              hint: 'Enter Password',
              errorText: _passwordError,
              obscure: _hidePassword,
              autofillHints: const [AutofillHints.newPassword],
              isValid:
                  _passwordError == null && _passwordController.text.isNotEmpty,
              onChanged: (value) {
                setState(() {
                  _passwordError = AuthValidators.strongPassword(value);
                  if (_confirmController.text.isNotEmpty) {
                    _confirmError = AuthValidators.confirmPassword(
                      _confirmController.text,
                      value,
                    );
                  }
                });
              },
              onToggleObscure: () {
                setState(() {
                  _hidePassword = !_hidePassword;
                });
              },
            ),
            const SizedBox(height: 24),
            LabeledField(
              controller: _confirmController,
              label: 'Confirm Password*',
              hint: 'Re-enter Password',
              errorText: _confirmError,
              obscure: _hideConfirm,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.newPassword],
              isValid:
                  _confirmError == null && _confirmController.text.isNotEmpty,
              onChanged: (value) {
                setState(() {
                  _confirmError = AuthValidators.confirmPassword(
                    value,
                    _passwordController.text,
                  );
                });
              },
              onSubmitted: (_) => _submit(),
              onToggleObscure: () {
                setState(() {
                  _hideConfirm = !_hideConfirm;
                });
              },
            ),
          ],
        );
      },
    );
  }
}
