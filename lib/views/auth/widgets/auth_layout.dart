import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'gradient_button.dart';

class AuthLayout extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? actionText;
  final VoidCallback? onActionPressed;
  final List<Widget> children;

  const AuthLayout({
    super.key,
    required this.title,
    required this.children,
    this.subtitle,
    this.actionText,
    this.onActionPressed,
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
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 100, bottom: 50),
                child: Center(
                  child: SvgPicture.asset(
                    'assets/icons/routeviare.svg',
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
                  bottom: 100,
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
                              style: const TextStyle(fontSize: 15),
                            ),
                          if (actionText != null)
                            TextButton(
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              onPressed: onActionPressed,
                              child: Text(
                                actionText!,
                                style: const TextStyle(
                                  fontSize: 15,
                                  color: Color(0xFFC293FF),
                                  decoration: TextDecoration.underline,
                                  decorationColor: Color(0xFFC293FF),
                                ),
                              ),
                            ),
                        ],
                      ),
                    const SizedBox(height: 32),
                    ...children,
                    const Spacer(),
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: GradientButton(
                        onPressed: () {},
                        title: 'Continue',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
