import 'package:app/core/services/deep_link_service.dart';
import 'package:app/data/services/auth_service.dart';
import 'package:app/data/services/coach_service.dart';
import 'package:app/data/services/coach_purchase_service.dart';
import 'package:app/data/services/plan_service.dart';
import 'package:app/data/services/trainee_service.dart';
import 'package:app/presentation/root_screen.dart';
import 'package:app/blocs/auth/auth_bloc.dart';
import 'package:app/blocs/auth/auth_event.dart';
import 'package:app/blocs/tracking/tracking_cubit.dart';
import 'package:app/blocs/community/community_cubit.dart';
import 'package:app/blocs/onboarding/onboarding_cubit.dart';
import 'package:app/blocs/coach_purchase/coach_purchase_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:app/core/constants/app_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize deep link service for OAuth callbacks
  await DeepLinkService().initialize();

  runApp(ProviderScope(child: const SuniorApp()));
}

class SuniorApp extends StatelessWidget {
  const SuniorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AuthBloc>(
      create: (context) =>
          AuthBloc(authService: AuthService())..add(const AuthCheckRequested()),
      child: BlocProvider<CoachPurchaseCubit>(
        create: (context) => CoachPurchaseCubit(
          purchaseService: CoachPurchaseService(),
          planService: PlanService(),
        ),
        child: BlocProvider<OnboardingCubit>(
          create: (context) => OnboardingCubit(
            traineeService: TraineeService(),
            coachService: CoachService(),
          ),
          child: BlocProvider<TrackingCubit>(
            create: (context) => TrackingCubit(),
            child: BlocProvider<CommunityCubit>(
              create: (context) => CommunityCubit(),
              child: MaterialApp(
                title: 'سونيور فيت',
                locale: Locale('ar'),
                supportedLocales: [const Locale('ar')],
                localeResolutionCallback: (locale, supportedLocales) =>
                    const Locale('ar'),
                localizationsDelegates: const [
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
                theme: ThemeData(
                  colorScheme: ColorScheme.fromSeed(
                    brightness: Brightness.dark,
                    seedColor: AppColors.primary,
                  ),
                ),
                debugShowCheckedModeBanner: false,
                home: RootScreen(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
