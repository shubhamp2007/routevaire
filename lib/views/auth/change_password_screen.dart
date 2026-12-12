import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'widgets/auth_layout.dart';
import 'widgets/labeled_field.dart';

import 'package:routevaire/config/app_colors.dart';
import 'package:routevaire/config/routes/routes_name.dart';
import 'package:routevaire/utils/auth_validators.dart';
import 'package:routevaire/view_models/auth/auth_bloc.dart';
import 'package:routevaire/view_models/auth/auth_event.dart';
import 'package:routevaire/view_models/auth/auth_state.dart';
import 'package:routevaire/utils/helpers.dart';

class ChangePasswordScreen extends StatefulWidget {
  final String resetToken;

  const ChangePasswordScreen({super.key, this.resetToken = ''});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  bool _hidePassword = true;
  bool _hideConfirm = true;
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  String? _passwordError;
  String? _confirmError;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _submit() {
    final newPassword = _passwordController.text;
    final confirmPassword = _confirmController.text;
    final passwordError = AuthValidators.strongPassword(newPassword);
    final confirmError = AuthValidators.confirmPassword(
      confirmPassword,
      newPassword,
    );
    setState(() {
      _passwordError = passwordError;
      _confirmError = confirmError;
    });
    if (passwordError != null || confirmError != null) return;
    context.read<AuthBloc>().add(
      AuthResetPasswordRequested(
        resetToken: widget.resetToken,
        newPassword: newPassword,
        confirmPassword: confirmPassword,
      ),
    );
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
        } else if (state is AuthPasswordReset) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(capitalize(state.message))));
          Navigator.pushNamedAndRemoveUntil(
            context,
            RouteName.loginScreen,
            (_) => false,
          );
        }
      },
      builder: (context, state) {
        return AuthLayout(
          title: 'Change Password',
          isLoading: state is AuthLoading,
          isButtonEnabled:
              _passwordError == null &&
              _confirmError == null &&
              _passwordController.text.isNotEmpty &&
              _confirmController.text.isNotEmpty,
          onContinue: _submit,
          children: [
            LabeledField(
              controller: _passwordController,
              label: 'New Password*',
              hint: 'Enter new password',
              errorText: _passwordError,
              obscure: _hidePassword,
              autofillHints: const [AutofillHints.newPassword],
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
            const SizedBox(height: 32),
            LabeledField(
              controller: _confirmController,
              label: 'Confirm Password*',
              hint: 'Re-enter Password',
              errorText: _confirmError,
              obscure: _hideConfirm,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.newPassword],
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
