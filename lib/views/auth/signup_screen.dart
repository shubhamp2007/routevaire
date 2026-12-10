import 'package:flutter/material.dart';

import 'widgets/labeled_field.dart';
import 'widgets/auth_layout.dart';

import 'package:routevaire/config/routes/routes_name.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  bool _hidePassword = true;
  bool _hideConfirm = true;
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      title: 'Create your account',
      subtitle: 'Already have an account?',
      actionText: 'Log in',
      onActionPressed: () {
        Navigator.pushReplacementNamed(context, RouteName.loginScreen);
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
                autofillHints: const [AutofillHints.newPassword],
                onToggleObscure: () {
                  setState(() {
                    _hidePassword = !_hidePassword;
                  });
                },
              ),
              const SizedBox(height: 32),
              LabeledField(
                label: 'Confirm Password*',
                hint: 'Re-enter Password',
                obscure: _hideConfirm,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.newPassword],
                onToggleObscure: () {
                  setState(() {
                    _hideConfirm = !_hideConfirm;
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
