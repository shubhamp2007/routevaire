import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:routevaire/config/app_colors.dart';
import 'package:routevaire/config/routes/routes_name.dart';
import 'package:routevaire/utils/helpers.dart';
import 'package:routevaire/view_models/auth/auth_bloc.dart';
import 'package:routevaire/view_models/auth/auth_event.dart';
import 'package:routevaire/view_models/auth/auth_state.dart';

import '../widgets/gradient_button.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _logout(BuildContext context) {
    context.read<AuthBloc>().add(const AuthLogoutRequested());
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
        } else if (state is AuthLoggedOut) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Logged out successfully')),
          );
          Navigator.pushNamedAndRemoveUntil(
            context,
            RouteName.loginScreen,
            (route) => false,
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          body: Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(1.0, -1.0),
                radius: 1.2,
                colors: [
                  Color(0xFF1D0E25),
                  Color(0xFF1D0E25),
                  Color(0xFF000000),
                ],
                stops: [0.0, 0.45, 1.0],
              ),
            ),
            child: CustomScrollView(
              slivers: [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const SizedBox(height: 200),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(32),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                            child: Container(
                              height: 128,
                              width: 128,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(32),
                                color: const Color(0xFF9849FF).withAlpha(51),
                                border: Border.all(
                                  color: Colors.white.withAlpha(51),
                                ),
                              ),
                              child: SvgPicture.asset(
                                'assets/icons/external/ant-design_home-filled.svg',
                                width: 68,
                                height: 68,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 80),
                        const Text(
                          'Home',
                          style: TextStyle(
                            fontSize: 40,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        SizedBox(
                          width: double.infinity,
                          height: 44,
                          child: GradientButton(
                            onPressed: () => _logout(context),
                            isEnabled: state is! AuthLoading,
                            isLoading: state is AuthLoading,
                            title: 'Log out',
                          ),
                        ),
                        const SizedBox(height: 136),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
