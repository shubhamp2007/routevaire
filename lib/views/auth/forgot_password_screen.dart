import 'package:flutter/material.dart';

import 'widgets/labeled_field.dart';
import 'widgets/auth_layout.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      title: 'Forgot Password?',
      children: [
        Form(
          key: _formKey,
          child: Column(
            children: [
              LabeledField(
                label: 'Email*',
                hint: 'Enter registered email',
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
