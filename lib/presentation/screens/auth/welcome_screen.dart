import 'package:app/blocs/auth/auth_bloc.dart';
import 'package:app/blocs/auth/auth_state.dart';
import 'package:app/presentation/screens/auth/login_screen.dart';
import 'package:app/presentation/screens/auth/signup_screen.dart';
import 'package:app/presentation/screens/auth/choose_role_screen.dart';
import 'package:app/presentation/screens/coach/coach_navigation.dart';
import 'package:app/presentation/screens/trainee/trainee_navigation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:app/core/constants/app_colors.dart';
import 'package:app/core/constants/app_spacing.dart';
import 'package:app/core/constants/app_text.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  void _navigateBasedOnState(BuildContext context, AuthState state) {
    if (state.status == AuthStatus.coachProfile) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const CoachNavigation()),
        (route) => false,
      );
    } else if (state.status == AuthStatus.traineeProfile) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const TraineeNavigation()),
        (route) => false,
      );
    } else if (state.status == AuthStatus.awaitingProfile) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const ChooseRoleScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        // Handle errors
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                state.errorMessage!,
                style: const TextStyle(color: Colors.white),
              ),
              backgroundColor: Colors.redAccent,
            ),
          );
        }

        // Navigate based on auth state
        _navigateBasedOnState(context, state);
      },
      builder: (context, state) {
        return Scaffold(
          body: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              // Cover Image
              const Image(
                image: AssetImage('assets/images/welcome_background.png'),
                fit: BoxFit.cover,
              ),
              // Overlay contrast
              Container(color: Colors.black38),
              SafeArea(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final screenWidth = MediaQuery.of(context).size.width;
                    final isSmallScreen = screenWidth < 360;
                    final maxWidth = screenWidth > 600
                        ? 500.0
                        : double.infinity;

                    return Column(
                      children: [
                        const Spacer(),
                        SingleChildScrollView(
                          child: Container(
                            constraints: BoxConstraints(maxWidth: maxWidth),
                            padding: EdgeInsets.symmetric(
                              horizontal: isSmallScreen
                                  ? AppSpacing.medium
                                  : AppSpacing.large,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                const SizedBox(height: 40),
                                Image(
                                  image: const AssetImage(
                                    'assets/images/logo.png',
                                  ),
                                  width: isSmallScreen ? 80 : 100,
                                  height: isSmallScreen ? 80 : 100,
                                ),
                                SizedBox(
                                  height: isSmallScreen
                                      ? AppSpacing.small
                                      : AppSpacing.medium,
                                ),
                                Text(
                                  'مرحباً بكم في سونيور فيت',
                                  style: TextStyle(
                                    fontSize: isSmallScreen ? 24.0 : 32.0,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: AppSpacing.small),
                                Text(
                                  'من هنا تبدأ رحلتك نحو صحة أفضل. تابع تقدمك، وحدد أهدافك، وحقق طموحاتك في اللياقة البدنية.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: isSmallScreen ? 14.0 : 16.0,
                                  ),
                                ),
                                SizedBox(
                                  height: isSmallScreen
                                      ? AppSpacing.medium
                                      : AppSpacing.large,
                                ),

                                // Primary buttons
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: state.isLoading
                                        ? null
                                        : () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    const SignupScreen(),
                                              ),
                                            );
                                          },
                                    style: ElevatedButton.styleFrom(
                                      padding: EdgeInsets.symmetric(
                                        vertical: isSmallScreen
                                            ? 12
                                            : AppSpacing.medium,
                                      ),
                                      backgroundColor: AppColors.primary,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          10.0,
                                        ),
                                      ),
                                    ),
                                    child: Text(
                                      'ابداء الان',
                                      style: TextStyle(
                                        fontSize: isSmallScreen
                                            ? AppText.small
                                            : AppText.body,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.medium),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: state.isLoading
                                        ? null
                                        : () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    const LoginScreen(),
                                              ),
                                            );
                                          },
                                    style: ElevatedButton.styleFrom(
                                      padding: EdgeInsets.symmetric(
                                        vertical: isSmallScreen
                                            ? 12
                                            : AppSpacing.medium,
                                      ),
                                      backgroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          10.0,
                                        ),
                                      ),
                                    ),
                                    child: Text(
                                      'سجل الان',
                                      style: TextStyle(
                                        fontSize: isSmallScreen
                                            ? AppText.small
                                            : AppText.body,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ),
                                ),

                                // Loading indicator
                                if (state.isLoading) ...[
                                  const SizedBox(height: AppSpacing.medium),
                                  const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      ),
                                      SizedBox(width: 12),
                                      Text(
                                        'جاري تسجيل الدخول...',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],

                                const SizedBox(height: 64.0),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
