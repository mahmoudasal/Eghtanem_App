import 'package:eghtanem_app/core/theme/app_text_styles.dart';
import 'package:eghtanem_app/features/hadith/data/models/hadith_model.dart';
import 'package:eghtanem_app/features/hadith/presentation/widgets/toggle_hadith_like.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// A hadith with its explanation and a like button in the bottom-left
/// corner. Shared by the hadith list and the favourites screen.
class HadithCard extends StatelessWidget {
  const HadithCard({super.key, required this.hadith, required this.isLiked});

  final Hadith hadith;
  final bool isLiked;

  @override
  Widget build(BuildContext context) {
    final description = hadith.description.trim();
    return Card(
      color: const Color(0XFF171715),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      margin: EdgeInsets.only(bottom: 12.h),
      child: Padding(
        // Tighter at the bottom: the like button brings its own touch padding.
        padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 4.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(hadith.hadith, style: AppTextStyles.headingsH4HigherHeight),
            if (description.isNotEmpty) ...[
              SizedBox(height: 12.h),
              Text(description, style: AppTextStyles.headingsH5HigherHeight),
            ],
            SizedBox(height: 4.h),
            Align(
              alignment: Alignment.bottomLeft,
              child: IconButton(
                // Icon sits on the content edge (same 20dp inset as the
                // text) while keeping the full 48dp touch target.
                padding: EdgeInsets.zero,
                alignment: Alignment.centerLeft,
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                tooltip: isLiked ? 'إزالة من المفضلة' : 'إضافة إلى المفضلة',
                icon: Icon(
                  isLiked ? Icons.favorite : Icons.favorite_border,
                  color: isLiked ? Colors.red : Colors.grey,
                ),
                onPressed: () =>
                    toggleHadithLikeWithFeedback(context, hadith.number),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
