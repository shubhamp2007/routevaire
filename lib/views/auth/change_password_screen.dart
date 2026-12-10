import 'package:flutter/material.dart';

import 'widgets/labeled_field.dart';
import 'widgets/auth_layout.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  bool _hidePassword = true;
  bool _hideConfirm = true;
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      title: 'Change Password',
      children: [
        Form(
          key: _formKey,
          child: Column(
            children: [
              LabeledField(
                label: 'New Password*',
                hint: 'Enter new password',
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
