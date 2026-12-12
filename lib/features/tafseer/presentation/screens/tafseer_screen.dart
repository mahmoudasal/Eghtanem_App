// presentation/screens/tafseer/tafseer_screen.dart
import 'package:eghtanem_app/widgets/error_state_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:eghtanem_app/core/constants/constant.dart';
import 'package:eghtanem_app/core/theme/app_colors.dart';
import 'package:eghtanem_app/core/theme/app_text_styles.dart';
import 'package:eghtanem_app/injection.dart';
import 'package:eghtanem_app/features/tafseer/presentation/cubit/tafseer_cubit.dart';
import 'package:eghtanem_app/features/tafseer/presentation/widgets/surah_card.dart';
import 'package:eghtanem_app/features/tafseer/presentation/widgets/tafseer_bottom_sheet.dart';
import 'package:eghtanem_app/widgets/back_button.dart';

// Updated TafseerScreen
class TafseerScreen extends StatelessWidget {
  const TafseerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<TafseerCubit>(),
      child: Scaffold(
        extendBodyBehindAppBar: false,
        backgroundColor: AppColors.primary1,
        appBar: AppBar(
          scrolledUnderElevation: 0.0,
          toolbarHeight: 100.h,
          centerTitle: true,
          backgroundColor: AppColors.primary1,
          foregroundColor: Colors.white,
          title: Text("التفسير", style: AppTextStyles.headingsH1),
          leading: const CustomBackButton(),
        ),
        body: const TafseerGrid(),
      ),
    );
  }
}

class TafseerGrid extends StatelessWidget {
  const TafseerGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TafseerCubit, TafseerState>(
      builder: (context, state) {
        final cubit = context.read<TafseerCubit>();

        if (state is TafseerLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is TafseerError) {
          return ErrorStateView(
            message: 'تعذّر تحميل التفسير.',
            onRetry: cubit.loadInterpretations,
          );
        }

        return GridView.builder(
          padding: EdgeInsets.all(16.r),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 10.w,
            mainAxisSpacing: 10.h,
            // Fixed row height sized to the card's content (icon + name),
            // instead of an aspect ratio that clipped it on narrow phones.
            mainAxisExtent: 104.h,
          ),
          itemCount: Constants.suraNames.length,
          itemBuilder: (context, index) => SurahCard(
            suraIndex: index,
            onTap: () => cubit.showTafseerBottomSheet(context, index),
          ),
        );
      },
    );
  }
}

// Updated TafseerCubit with bottom sheet logic
extension BottomSheetExtension on TafseerCubit {
  void showTafseerBottomSheet(BuildContext context, int suraIndex) {
    if (state is! TafseerLoaded) return;

    final suraNumber = suraIndex + 1;
    final suraInterpretations = getSuraInterpretations(suraNumber);

    if (suraInterpretations.isEmpty) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.primary1,
      // Let the sheet grow past half the screen as the user scrolls.
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.55,
        minChildSize: 0.35,
        maxChildSize: 0.95,
        snap: true,
        snapSizes: const [0.55],
        builder: (context, scrollController) => TafseerBottomSheet(
          suraName: Constants.suraNames[suraIndex],
          interpretations: suraInterpretations,
          scrollController: scrollController,
        ),
      ),
    );
  }
}
