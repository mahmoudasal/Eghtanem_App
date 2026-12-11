// presentation/widgets/tafseer_bottom_sheet.dart
import 'package:eghtanem_app/core/theme/app_colors.dart';
import 'package:eghtanem_app/core/theme/app_text_styles.dart';
import 'package:eghtanem_app/core/utilities/string_utils.dart';
import 'package:eghtanem_app/features/tafseer/data/models/tafseer_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Tafseer for one surah, shown in a draggable sheet. Handle, title and
/// list share the sheet's [scrollController], so scrolling anywhere first
/// grows the sheet towards full height, then scrolls the tafseer.
class TafseerBottomSheet extends StatelessWidget {
  final String suraName;
  final List<Interpretation> interpretations;
  final ScrollController scrollController;

  const TafseerBottomSheet({
    super.key,
    required this.suraName,
    required this.interpretations,
    required this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      controller: scrollController,
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            children: [_buildHandle(), _buildHeader(context)],
          ),
        ),
        _buildInterpretationsList(),
      ],
    );
  }

  Widget _buildHandle() {
    return Container(
      width: 40.w,
      height: 5.h,
      margin: EdgeInsets.symmetric(vertical: 10.h),
      decoration: BoxDecoration(
        color: AppColors.primary0,
        borderRadius: BorderRadius.circular(10.r),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(16.r),
      child: Text(
        suraName,
        style: AppTextStyles.headingsH3,
      ),
    );
  }

  Widget _buildInterpretationsList() {
    return SliverPadding(
      padding: EdgeInsets.only(bottom: 20.h),
      sliver: SliverList.separated(
        itemCount: interpretations.length,
        separatorBuilder: (_, __) => Divider(
          color: AppColors.primary0,
          height: 24.h,
        ),
        itemBuilder: (context, index) {
          final interpretation = interpretations[index];
          return ListTile(
            contentPadding: EdgeInsets.symmetric(horizontal: 16.w),
            title: Text(
              'الآية ${convertToArabicNumeral(interpretation.aya)}',
              style: AppTextStyles.headingsH4,
            ),
            subtitle: Text(
              interpretation.text,
              style: AppTextStyles.headingsH3,
            ),
          );
        },
      ),
    );
  }
}
