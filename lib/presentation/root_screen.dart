import 'dart:async';
import 'package:app/core/services/deep_link_service.dart';
import 'package:app/presentation/screens/auth/choose_role_screen.dart';
import 'package:app/presentation/screens/auth/welcome_screen.dart';
import 'package:app/presentation/screens/coach/coach_navigation.dart';
import 'package:app/presentation/screens/trainee/trainee_navigation.dart';
import 'package:app/blocs/auth/auth_bloc.dart';
import 'package:app/blocs/auth/auth_event.dart';
import 'package:app/blocs/auth/auth_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class RootScreen extends StatefulWidget {
  const RootScreen({super.key});

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  StreamSubscription<OAuthCallbackResult>? _oauthSubscription;

  @override
  void initState() {
    super.initState();
    _listenForOAuthCallback();
  }

  void _listenForOAuthCallback() {
    _oauthSubscription = DeepLinkService().oauthCallbackStream.listen((result) {
      if (!mounted) return;

      if (result.isSuccess) {
        // Token received from OAuth redirect
        context.read<AuthBloc>().add(
          AuthOAuthTokenReceived(token: result.token!),
        );
      } else {
        // OAuth failed
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.message ?? 'فشل تسجيل الدخول'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _oauthSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        switch (state.status) {
          case AuthStatus.uninitialized:
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          case AuthStatus.unauthenticated:
            return const WelcomeScreen();
          case AuthStatus.awaitingProfile:
            return const ChooseRoleScreen();
          case AuthStatus.authenticated:
          case AuthStatus.traineeProfile:
            return const TraineeNavigation();
          case AuthStatus.coachProfile:
            return const CoachNavigation();
        }
      },
    );
  }
}
