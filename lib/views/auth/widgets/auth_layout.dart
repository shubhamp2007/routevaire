import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../widgets/gradient_button.dart';

import 'package:routevaire/config/app_colors.dart';
import 'package:routevaire/config/routes/routes_name.dart';

class AuthLayout extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? actionText;
  final VoidCallback? onActionPressed;
  final VoidCallback? onContinue;
  final bool isLoading;
  final bool isButtonEnabled;
  final String buttonTitle;
  final bool showBackButton;
  final VoidCallback? onBack;
  final List<Widget> children;

  const AuthLayout({
    super.key,
    required this.title,
    required this.children,
    this.subtitle,
    this.actionText,
    this.onActionPressed,
    this.onContinue,
    this.isLoading = false,
    this.isButtonEnabled = true,
    this.buttonTitle = 'Continue',
    this.showBackButton = true,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(1.0, -1.0),
            radius: 1.2,
            colors: [Color(0xFF1D0E25), Color(0xFF1D0E25), Color(0xFF000000)],
            stops: [0.0, 0.45, 1.0],
          ),
        ),
        child: Stack(
          children: [
            CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 100, bottom: 50),
                    child: Center(
                      child: SvgPicture.asset(
                        'assets/icons/routevaire.svg',
                        width: 100,
                        height: 100,
                      ),
                    ),
                  ),
                ),
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: Color(0xFF0F0023),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(64),
                        topRight: Radius.circular(64),
                      ),
                    ),
                    padding: const EdgeInsets.only(
                      top: 32,
                      left: 20,
                      right: 20,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (subtitle != null || actionText != null)
                          Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 6,
                            children: [
                              if (subtitle != null)
                                Text(
                                  subtitle!,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 15),
                                ),
                              if (actionText != null)
                                TextButton(
                                  style: TextButton.styleFrom(
                                    padding: EdgeInsets.zero,
                                    minimumSize: Size.zero,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  onPressed: onActionPressed,
                                  child: Text(
                                    actionText!,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      color: AppColors.lavender,
                                      decoration: TextDecoration.underline,
                                      decorationColor: AppColors.lavender,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        const SizedBox(height: 32),
                        ...children,
                        const SizedBox(height: 32),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              SizedBox(
                                width: double.infinity,
                                height: 44,
                                child: GradientButton(
                                  onPressed: onContinue,
                                  isEnabled: isButtonEnabled,
                                  isLoading: isLoading,
                                  title: buttonTitle,
                                ),
                              ),
                              Flexible(
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(maxHeight: 68),
                                  child: Align(),
                                ),
                              ),
                              const SizedBox(height: 32),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            if (showBackButton)
              Positioned(
                top: 0,
                left: 0,
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 8, top: 8),
                    child: IconButton(
                      onPressed:
                          onBack ??
                          () {
                            if (Navigator.canPop(context)) {
                              Navigator.pop(context);
                            } else {
                              Navigator.pushReplacementNamed(
                                context,
                                RouteName.loginScreen,
                              );
                            }
                          },
                      icon: SvgPicture.asset(
                        'assets/icons/external/famicons_chevron-back.svg',
                        width: 24,
                        height: 24,
                      ),
                      tooltip: 'Back',
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
