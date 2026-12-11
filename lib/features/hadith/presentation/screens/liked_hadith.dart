import 'package:eghtanem_app/widgets/back_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:eghtanem_app/core/theme/app_colors.dart';
import 'package:eghtanem_app/core/theme/app_text_styles.dart';
import 'package:eghtanem_app/features/hadith/presentation/cubit/hadith_cubit.dart';
import 'package:eghtanem_app/features/hadith/presentation/cubit/hadith_state.dart';
import 'package:eghtanem_app/features/hadith/presentation/widgets/toggle_hadith_like.dart';

/// Liked hadiths, read from the same [HadithCubit] as the hadith list so the
/// two screens can never disagree about what is liked.
class LikedHadiths extends StatelessWidget {
  const LikedHadiths({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: false,
      backgroundColor: AppColors.primary1,
      appBar: AppBar(
        scrolledUnderElevation: 0.0,
        toolbarHeight: 100.h,
        centerTitle: true,
        backgroundColor: AppColors.primary1,
        shadowColor: AppColors.primary1,
        foregroundColor: AppColors.primary1,
        title: Text("الأحاديث المفضلة", style: AppTextStyles.headingsH1),
        leading: const CustomBackButton(),
      ),
      body: BlocBuilder<HadithCubit, HadithState>(
        builder: (context, state) {
          final hadiths = switch (state) {
            HadithLoaded(:final favourites) => favourites,
            _ => const [],
          };

          if (hadiths.isEmpty) {
            return Center(
              child:
                  Text('لا يوجد أحاديث مفضلة', style: AppTextStyles.headingsH2),
            );
          }

          return ListView.builder(
            padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
            itemCount: hadiths.length,
            itemBuilder: (context, index) {
              final hadith = hadiths[index];
              return Card(
                color: const Color(0XFF171715),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                margin: EdgeInsets.symmetric(vertical: 8.h),
                child: Padding(
                  padding: EdgeInsets.all(16.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            // Every hadith listed here is liked.
                            tooltip: 'إزالة من المفضلة',
                            icon: const Icon(Icons.favorite, color: Colors.red),
                            onPressed: () => toggleHadithLikeWithFeedback(
                                context, hadith.number),
                          ),
                        ],
                      ),
                      SizedBox(height: 10.h),
                      Text(
                        hadith.hadith,
                        textDirection: TextDirection.rtl,
                        style: AppTextStyles.headingsH4HigherHeight,
                      ),
                      SizedBox(height: 10.h),
                      Text(
                        hadith.description,
                        textDirection: TextDirection.rtl,
                        style: AppTextStyles.headingsH5HigherHeight,
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
