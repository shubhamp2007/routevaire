import 'package:flutter/material.dart';

import 'widgets/labeled_field.dart';

import 'package:routevaire/views/auth/widgets/auth_layout.dart';
import 'package:routevaire/config/routes/routes_name.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _hidePassword = true;
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      title: 'Welcome back',
      subtitle: "Don't have an account?",
      actionText: 'Sign up',
      onActionPressed: () {
        Navigator.pushReplacementNamed(context, RouteName.verifyOtpScreen);
      },
      children: [
        Form(
          key: _formKey,
          child: Column(
            children: [
              LabeledField(
                label: 'Email*',
                hint: 'Enter email',
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
              ),
              const SizedBox(height: 32),
              LabeledField(
                label: 'Password*',
                hint: 'Enter Password',
                obscure: _hidePassword,
                autofillHints: const [AutofillHints.password],
                onToggleObscure: () {
                  setState(() {
                    _hidePassword = !_hidePassword;
                  });
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
