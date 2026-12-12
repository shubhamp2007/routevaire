import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'widgets/auth_layout.dart';
import 'widgets/labeled_field.dart';

import 'package:routevaire/config/app_colors.dart';
import 'package:routevaire/config/routes/routes.dart';
import 'package:routevaire/config/routes/routes_name.dart';
import 'package:routevaire/utils/auth_validators.dart';
import 'package:routevaire/view_models/auth/auth_bloc.dart';
import 'package:routevaire/view_models/auth/auth_event.dart';
import 'package:routevaire/view_models/auth/auth_state.dart';
import 'package:routevaire/utils/helpers.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  String? _emailError;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _submit() {
    final email = _emailController.text.trim();
    final emailError = AuthValidators.email(email);
    setState(() {
      _emailError = emailError;
    });
    if (emailError != null) return;
    context.read<AuthBloc>().add(AuthForgotPasswordRequested(email: email));
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listenWhen: (previous, current) =>
          ModalRoute.of(context)?.isCurrent ?? true,
      listener: (context, state) {
        if (state is AuthFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(capitalize(state.message)),
              backgroundColor: AppColors.red.shade700,
            ),
          );
        } else if (state is AuthForgotPasswordSent) {
          Navigator.pushNamed(
            context,
            RouteName.verifyOtpScreen,
            arguments: VerifyOtpArgs(email: state.email, isPasswordReset: true),
          );
        }
      },
      builder: (context, state) {
        return AuthLayout(
          title: 'Forgot Password?',
          isLoading: state is AuthLoading,
          isButtonEnabled:
              _emailError == null && _emailController.text.isNotEmpty,
          onContinue: _submit,
          children: [
            LabeledField(
              controller: _emailController,
              label: 'Email*',
              hint: 'Enter registered email',
              errorText: _emailError,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.email],
              isValid: _emailError == null && _emailController.text.isNotEmpty,
              onChanged: (value) {
                setState(() {
                  _emailError = AuthValidators.email(value);
                });
              },
              onSubmitted: (_) => _submit(),
            ),
          ],
        );
      },
    );
  }
}
