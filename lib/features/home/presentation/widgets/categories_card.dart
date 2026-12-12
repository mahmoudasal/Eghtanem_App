import 'package:eghtanem_app/core/theme/app_colors.dart';
import 'package:eghtanem_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../widgets/custom_page_transition.dart';

class CustomCard extends StatelessWidget {
  final String imagePath;
  final String cardName;
  final Widget Function() pageBuilder;

  const CustomCard({
    super.key,
    required this.imagePath,
    required this.cardName,
    required this.pageBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      splashColor: Colors.transparent,
      onTap: () {
        Navigator.of(context).push(createRoute(pageBuilder()));
      },
      child: Card(
        elevation: 0.0,
        clipBehavior: Clip.antiAliasWithSaveLayer,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(
            Radius.circular(10.0),
          ),
        ),
        child: Stack(
          children: [
            // Decoded at the size it is shown (not the full source
            // resolution), with the card colour as placeholder.
            Positioned.fill(
              child: LayoutBuilder(
                builder: (context, constraints) => Image.asset(
                  imagePath,
                  fit: BoxFit.cover,
                  cacheWidth: (constraints.maxWidth *
                          MediaQuery.devicePixelRatioOf(context))
                      .round(),
                  frameBuilder: (context, child, frame, wasSync) =>
                      wasSync || frame != null
                          ? child
                          : const ColoredBox(color: AppColors.surfaceRaised),
                  errorBuilder: (context, error, stack) =>
                      const ColoredBox(color: AppColors.surfaceRaised),
                ),
              ),
            ),
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.center,
                    end: Alignment.bottomCenter,
                    colors: [
                      const Color.fromARGB(100, 121, 88, 50),
                      const Color.fromARGB(255, 121, 88, 50)
                          .withValues(alpha: 0.8),
                    ],
                  ),
                ),
              ),
            ),
            // Anchored to the bottom so the label grows upward with the
            // system text size instead of overflowing a fixed offset.
            PositionedDirectional(
              start: 8.w,
              end: 8.w,
              bottom: 16.h,
              child: Text(
                cardName,
                style: AppTextStyles.headingsH3,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
