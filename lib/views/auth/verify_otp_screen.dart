import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'widgets/auth_layout.dart';

import 'package:routevaire/config/app_colors.dart';
import 'package:routevaire/config/routes/routes_name.dart';
import 'package:routevaire/utils/auth_validators.dart';
import 'package:routevaire/view_models/auth/auth_bloc.dart';
import 'package:routevaire/view_models/auth/auth_event.dart';
import 'package:routevaire/view_models/auth/auth_state.dart';
import 'package:routevaire/utils/helpers.dart';

class VerifyOtpScreen extends StatefulWidget {
  final String email;
  final bool isPasswordReset;

  const VerifyOtpScreen({
    super.key,
    this.email = '',
    this.isPasswordReset = false,
  });

  @override
  State<VerifyOtpScreen> createState() => _VerifyOtpScreenState();
}

class _VerifyOtpScreenState extends State<VerifyOtpScreen> {
  static const int _otpLength = 6;
  static const int _resendCooldownSeconds = 60;

  final List<TextEditingController> _controllers = List.generate(
    _otpLength,
    (_) => TextEditingController(),
  );
  late final List<FocusNode> _focusNodes = List.generate(
    _otpLength,
    (index) =>
        FocusNode(onKeyEvent: (node, event) => _onOtpKeyEvent(event, index)),
  );
  String? _otpError;
  Timer? _resendTimer;
  int _secondsRemaining = _resendCooldownSeconds;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  String get _otp => _controllers.map((c) => c.text).join();

  KeyEventResult _onOtpKeyEvent(KeyEvent event, int index) {
    if ((event is KeyDownEvent || event is KeyRepeatEvent) &&
        event.logicalKey == LogicalKeyboardKey.backspace &&
        index > 0) {
      final controller = _controllers[index];
      final selection = controller.selection;
      final isAtStart =
          controller.text.isEmpty ||
          (selection.isCollapsed && selection.baseOffset == 0);
      if (isAtStart) {
        _controllers[index - 1].clear();
        _focusNodes[index - 1].requestFocus();
        setState(() {
          _otpError = _otp.isEmpty ? null : AuthValidators.otp(_otp);
        });
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  void _onOtpChanged(String value, int index) {
    if (value.length > 1) {
      for (int i = 0; i < value.length && index + i < _otpLength; i++) {
        _controllers[index + i].text = value[i];
        _controllers[index + i].selection = const TextSelection.collapsed(
          offset: 1,
        );
      }
      final nextIndex = (index + value.length).clamp(0, _otpLength - 1);
      _focusNodes[nextIndex].requestFocus();
    } else if (value.length == 1 && index < _otpLength - 1) {
      _focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }
    setState(() {
      _otpError = _otp.isEmpty ? null : AuthValidators.otp(_otp);
    });
  }

  void _submit() {
    final otpError = AuthValidators.otp(_otp);
    setState(() {
      _otpError = otpError;
    });
    if (otpError != null) return;
    final bloc = context.read<AuthBloc>();
    if (widget.isPasswordReset) {
      bloc.add(AuthVerifyResetOtpRequested(email: widget.email, otp: _otp));
    } else {
      bloc.add(AuthVerifyEmailRequested(email: widget.email, otp: _otp));
    }
  }

  void _startResendTimer() {
    _resendTimer?.cancel();
    _secondsRemaining = _resendCooldownSeconds;
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsRemaining <= 1) {
        timer.cancel();
        setState(() {
          _secondsRemaining = 0;
        });
      } else {
        setState(() {
          _secondsRemaining--;
        });
      }
    });
  }

  String get _formattedTimer {
    final minutes = (_secondsRemaining ~/ 60).toString().padLeft(2, '0');
    final seconds = (_secondsRemaining % 60).toString().padLeft(2, '0');
    return '($minutes:$seconds)';
  }

  void _resend() {
    if (_secondsRemaining > 0 || widget.email.isEmpty) return;
    final bloc = context.read<AuthBloc>();
    if (widget.isPasswordReset) {
      bloc.add(AuthForgotPasswordRequested(email: widget.email));
    } else {
      bloc.add(AuthResendOtpRequested(email: widget.email));
    }
    setState(() {
      _startResendTimer();
    });
  }

  OutlineInputBorder _border(Color color, {double width = 1}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: color, width: width),
      );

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
        } else if (state is AuthOtpSent) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(capitalize(state.message))));
        } else if (state is AuthForgotPasswordSent) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(capitalize(state.message))));
        } else if (state is AuthResetOtpVerified) {
          Navigator.pushReplacementNamed(
            context,
            RouteName.changePasswordScreen,
            arguments: state.resetToken,
          );
        } else if (state is AuthAuthenticated) {
          debugPrint('Authenticated with tokens: ${state.tokens}');
          ScaffoldMessenger.of(context)
              .showSnackBar(const SnackBar(content: Text('Email verified')));
          Navigator.pushReplacementNamed(context, RouteName.loginScreen);
        }
      },
      builder: (context, state) {
        return AuthLayout(
          title: 'Verify your account',
          subtitle: 'Enter code sent to ${widget.email}',
          isLoading: state is AuthLoading,
          isButtonEnabled: _otp.length == _otpLength,
          onContinue: _submit,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(_otpLength, (index) {
                return SizedBox(
                  width: 50,
                  height: 60,
                  child: TextFormField(
                    controller: _controllers[index],
                    focusNode: _focusNodes[index],
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(
                      counterText: '',
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 16),
                      enabledBorder: _border(
                        _otpError != null
                            ? AppColors.coalErrorRed
                            : AppColors.silver,
                      ),
                      focusedBorder: _border(
                        _otpError != null
                            ? AppColors.coalErrorRed
                            : AppColors.silver,
                        width: 2,
                      ),
                      errorBorder: _border(AppColors.coalErrorRed),
                      focusedErrorBorder: _border(
                        AppColors.coalErrorRed,
                        width: 2,
                      ),
                    ),
                    onChanged: (v) => _onOtpChanged(v, index),
                  ),
                );
              }),
            ),
            if (_otpError != null) ...[
              const SizedBox(height: 8),
              Text(
                _otpError!,
                style: const TextStyle(color: AppColors.errorRed, fontSize: 12),
              ),
            ],
            const SizedBox(height: 72),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Didn\'t receive the code ?',
                    style: TextStyle(fontSize: 15),
                  ),
                  TextButton(
                    onPressed: _secondsRemaining == 0 && state is! AuthLoading
                        ? _resend
                        : null,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      'Resend',
                      style: TextStyle(
                        fontSize: 15,
                        color: _secondsRemaining == 0 && state is! AuthLoading
                            ? AppColors.lavender
                            : Colors.white,
                        decoration:
                            _secondsRemaining == 0 && state is! AuthLoading
                            ? TextDecoration.underline
                            : TextDecoration.none,
                        decorationColor:
                            _secondsRemaining == 0 && state is! AuthLoading
                            ? AppColors.lavender
                            : Colors.white,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 64,
                    child: Text(
                      _formattedTimer,
                      textAlign: TextAlign.left,
                      style: const TextStyle(fontSize: 15),
                    ),
                  ),
                ],
              ),
          ],
        );
      },
    );
  }
}
