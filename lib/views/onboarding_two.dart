import 'package:eghtanem_app/core/constants/routes.dart';
import 'package:eghtanem_app/features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:eghtanem_app/features/onboarding/presentation/cubit/onboarding_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:eghtanem_app/core/theme/app_colors.dart';
import 'package:eghtanem_app/core/theme/app_text_styles.dart';

class SecondPage extends StatelessWidget {
  const SecondPage({super.key});

  @override
  Widget build(BuildContext context) {
    ScreenUtil.init(context, designSize: const Size(360, 690));

    return BlocListener<OnboardingCubit, OnboardingState>(
      listener: _onStateChanged,
      child: Scaffold(
        body: Stack(
          children: [
            Container(
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage("assets/onboarding/onboarding_two.webp"),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Positioned.fill(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.center,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color.fromARGB(120, 0, 0, 0),
                      Colors.black,
                    ],
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text('زكاة الوقت تأديته في مرضاة الله',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.headingsH1),
                    SizedBox(height: 25.h),
                    Text(
                      'استمتع بمشاهدة و سماع ما ينفعك في دنياك و اخرتك',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.headingsH2,
                    ),
                    SizedBox(height: 120.h),
                    // Button
                    SizedBox(
                      width: double.infinity,
                      height: 50.h,
                      child: ElevatedButton(
                        onPressed: () =>
                            context.read<OnboardingCubit>().complete(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary0,
                        ),
                        child: Text(
                          'ابدأ المشاهدة',
                          style: AppTextStyles.headingsH2,
                        ),
                      ),
                    ),
                    SizedBox(height: 16.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onStateChanged(BuildContext context, OnboardingState state) {
    switch (state) {
      case OnboardingError(:final message):
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
        _goHome(context);
      case OnboardingCompleted():
        _goHome(context);
      case OnboardingInitial() || OnboardingSaving():
        break;
    }
  }

  /// Replaces the whole stack: Back from home must not return to onboarding.
  void _goHome(BuildContext context) =>
      Navigator.of(context).pushNamedAndRemoveUntil(Routes.home, (_) => false);
}
