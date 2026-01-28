import 'package:app/blocs/auth/auth_bloc.dart';
import 'package:app/blocs/auth/auth_event.dart';
import 'package:app/blocs/auth/auth_state.dart';
import 'package:app/core/constants/app_colors.dart';
import 'package:app/core/constants/app_spacing.dart';
import 'package:app/core/constants/app_text.dart';
import 'package:app/presentation/screens/auth/forgot_password_screen.dart';
import 'package:app/presentation/screens/auth/choose_role_screen.dart';
import 'package:app/presentation/screens/coach/coach_navigation.dart';
import 'package:app/presentation/screens/trainee/trainee_navigation.dart';
import 'package:app/presentation/widgets/social_sign_in_buttons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  bool _obscurePassword = true;

  void _handleLogin() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    context.read<AuthBloc>().add(
      AuthLoginRequested(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      ),
    );
  }

  void _handleGoogleSignIn() async {
    final authBloc = context.read<AuthBloc>();
    final oauthUrl = authBloc.googleOAuthUrl;

    try {
      final uri = Uri.parse(oauthUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('تعذر فتح صفحة تسجيل الدخول'),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ: ${e.toString()}'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  void _handleAppleSignIn() {
    context.read<AuthBloc>().add(const AuthAppleSignInRequested(locale: 'ar'));
  }

  void _showConflictDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حساب موجود'),
        content: const Text(
          'هذا الحساب مرتبط بطريقة تسجيل دخول أخرى. يمكنك تسجيل الدخول باستخدام البريد الإلكتروني وكلمة المرور.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('موافق'),
          ),
        ],
      ),
    );
  }

  void _navigateBasedOnState(AuthState state) {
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
    final authState = context.watch<AuthBloc>().state;

    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state.errorMessage != null) {
          // Handle account conflict specifically
          if (state.errorMessage!.contains('مرتبط بطريقة تسجيل دخول أخرى')) {
            _showConflictDialog();
          } else {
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
        }

        if (state.status == AuthStatus.coachProfile ||
            state.status == AuthStatus.traineeProfile ||
            state.status == AuthStatus.awaitingProfile) {
          _navigateBasedOnState(state);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: true,
          title: const Text('تسجيل الدخول'),
        ),
        body: Center(
          child: SingleChildScrollView(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final screenWidth = MediaQuery.of(context).size.width;
                final isSmallScreen = screenWidth < 360;
                final maxWidth = screenWidth > 600 ? 500.0 : double.infinity;
                final horizontalPadding = isSmallScreen
                    ? AppSpacing.small
                    : AppSpacing.medium;

                return Center(
                  child: Container(
                    constraints: BoxConstraints(maxWidth: maxWidth),
                    padding: EdgeInsets.symmetric(
                      horizontal: horizontalPadding,
                      vertical: AppSpacing.medium,
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Text(
                            'سجل الدخول',
                            style: TextStyle(
                              fontSize: isSmallScreen ? AppText.h2 : AppText.h1,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: AppSpacing.small),
                          Text(
                            'ادخل بيانتك لتسجيل الدخول',
                            style: TextStyle(
                              fontSize: isSmallScreen
                                  ? AppText.small
                                  : AppText.body,
                              fontWeight: FontWeight.w500,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(
                            height: isSmallScreen
                                ? AppSpacing.medium
                                : AppSpacing.large,
                          ),
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: const InputDecoration(
                              labelText: 'البريد الالكتروني',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.email_outlined),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'الرجاء إدخال البريد الإلكتروني';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: AppSpacing.medium),
                          TextFormField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            decoration: InputDecoration(
                              labelText: 'كلمة المرور',
                              border: const OutlineInputBorder(),
                              prefixIcon: const Icon(Icons.lock_outline),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _obscurePassword = !_obscurePassword;
                                  });
                                },
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'الرجاء إدخال كلمة المرور';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: AppSpacing.small),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const ForgotPasswordScreen(),
                                  ),
                                );
                              },
                              child: const Text(
                                'نسيت كلمة المرور؟',
                                style: TextStyle(
                                  fontSize: AppText.small,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(
                            height: isSmallScreen
                                ? AppSpacing.small
                                : AppSpacing.medium,
                          ),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: authState.isLoading
                                  ? null
                                  : _handleLogin,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                padding: EdgeInsets.symmetric(
                                  vertical: isSmallScreen
                                      ? 12
                                      : AppSpacing.medium,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10.0),
                                ),
                              ),
                              child: authState.isLoading
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        color: Colors.black,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(
                                      'تسجيل الدخول',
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
                          SizedBox(
                            height: isSmallScreen
                                ? AppSpacing.medium
                                : AppSpacing.large,
                          ),
                          SocialSignInButtons(
                            onGoogleSignIn: _handleGoogleSignIn,
                            onAppleSignIn: _handleAppleSignIn,
                            isLoading: authState.isLoading,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
