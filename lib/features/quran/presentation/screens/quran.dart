import 'dart:convert';

import 'package:eghtanem_app/features/quran/data/models/surah_model.dart'
    as surah_data;
import 'package:eghtanem_app/features/quran/presentation/screens/sura_page.dart';
import 'package:eghtanem_app/features/quran/data/models/qra2at_model.dart';
import 'package:eghtanem_app/widgets/back_button.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';
import '../../data/repositories/quran_repo.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import 'package:eghtanem_app/core/utilities/logger.dart';
import 'package:eghtanem_app/widgets/error_state_view.dart';
import '../widgets/reciter_audio.dart';

class QuranSubCat extends StatefulWidget {
  final String title;

  const QuranSubCat({super.key, required this.title});

  @override
  State<QuranSubCat> createState() => _QuranSubCatState();
}

class _QuranSubCatState extends State<QuranSubCat> {
  // Created once (not in build) so rebuilds don't re-read or re-download;
  // reassigned only on retry.
  late Future<List<surah_data.Surah>> _surahs = fetchSurahs();
  Future<List<Reciter>>? _reciters;

  Future<List<surah_data.Surah>> fetchSurahs() async {
    try {
      final String response =
          await rootBundle.loadString('assets/quran_metadata/quran.json');
      final data = json.decode(response) as List;
      return data.map((json) => surah_data.Surah.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to load surahs: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        extendBodyBehindAppBar: false,
        backgroundColor: AppColors.primary1,
        appBar: AppBar(
          scrolledUnderElevation: 0.0,
          toolbarHeight: 55.h,
          centerTitle: true,
          backgroundColor: AppColors.primary1,
          shadowColor: AppColors.primary1,
          foregroundColor: AppColors.primary1,
          title: Text(widget.title, style: AppTextStyles.headingsH1),
          leading: const CustomBackButton(),
          bottom: TabBar(
            dividerColor: Colors.transparent,
            indicatorColor: AppColors.primary0,
            labelColor: Colors.white,
            unselectedLabelColor: Color(0xFF888888),
            splashFactory: NoSplash.splashFactory,
            labelStyle: AppTextStyles.headingsH4,
            tabs: [
              Tab(text: 'القراءة'),
              Tab(text: 'الاستماع'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            buildReadingTab(context),
            buildListeningTab(),
          ],
        ),
      ),
    );
  }

  Widget buildReadingTab(BuildContext context) {
    return FutureBuilder<List<surah_data.Surah>>(
      future: _surahs,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildShimmerLoading();
        } else if (snapshot.hasError) {
          AppLogger.e('Failed to load surahs', snapshot.error);
          return ErrorStateView(
            message: 'تعذّر فتح المصحف.',
            onRetry: () => setState(() => _surahs = fetchSurahs()),
          );
        } else {
          return _buildSurahList(snapshot.data!);
        }
      },
    );
  }

  Widget buildListeningTab() {
    return FutureBuilder<List<Reciter>>(
      future: _reciters ??= fetchReciters(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildShimmerLoadingListening();
        } else if (snapshot.hasError) {
          AppLogger.e('Failed to load reciters', snapshot.error);
          return ErrorStateView(
            message:
                'تعذّر تحميل قائمة القرّاء. تحقّق من اتصالك بالإنترنت.',
            onRetry: () => setState(() => _reciters = fetchReciters()),
          );
        } else {
          List<Reciter> reciters = snapshot.data ?? [];
          return ListView(
            padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
            children: [
              SizedBox(height: 0.02.sh),
              buildQuranCardList(reciters),
            ],
          );
        }
      },
    );
  }

  Widget _buildShimmerLoadingListening() {
    return ListView.builder(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
      itemCount: 15,
      itemBuilder: (_, index) => Shimmer.fromColors(
          baseColor: Colors.grey[800]!,
          highlightColor: Colors.grey[700]!,
          child: Card(
            color: AppColors.primary2,
            margin: EdgeInsets.symmetric(vertical: 8.h),
            child: ListTile(
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 25.w, vertical: 0.005.sh),
            ),
          )),
    );
  }

  Widget _buildSurahList(List<surah_data.Surah> surahs) {
    return Padding(
      padding: EdgeInsets.only(top: 20.h, bottom: 30.h),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: ListView.separated(
          physics: BouncingScrollPhysics(),
          itemCount: surahs.length,
          separatorBuilder: (context, index) => Divider(
            color: Colors.white.withValues(alpha: 0.1),
            height: 1.h,
          ),
          itemBuilder: (context, index) {
            final surah = surahs[index];
            return ListTile(
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 24.w, vertical: 8.h),
              leading: Container(
                width: 40.w,
                height: 40.w,
                decoration: BoxDecoration(
                  color: AppColors.primary0.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  surah.number.toString(),
                  style: AppTextStyles.quranH4Primary,
                ),
              ),
              title: Text(
                surah.name.ar,
                style: AppTextStyles.quranH2,
              ),
              trailing: Icon(
                Icons.arrow_forward_ios,
                color: Colors.white.withValues(alpha: 0.5),
                size: 16.w,
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SurahPage(surah: surah),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildShimmerLoading() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[800]!,
      highlightColor: Colors.grey[700]!,
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: EdgeInsets.only(top: 20.h, bottom: 30.h),
          child: ListView.separated(
            itemCount: 10,
            separatorBuilder: (context, index) => Divider(
              color: Colors.white.withValues(alpha: 0.1),
              height: 1.h,
            ),
            itemBuilder: (context, index) => ListTile(
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 24.w, vertical: 8.h),
              leading: CircleAvatar(radius: 20.w),
              title: ClipRRect(
                borderRadius: const BorderRadius.all(Radius.circular(16.0)),
                child: Container(
                  width: 40.w,
                  height: 40.h,
                  color: Colors.white,
                ),
              ),
              trailing: Container(
                width: 16.w,
                height: 16.w,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildQuranCardList(List<Reciter> reciters) {
    return Column(
      children: List.generate(
        reciters.length,
        (index) => Padding(
          padding: EdgeInsets.symmetric(vertical: 0.01.sh),
          child: ReciterSurahs(
            title: reciters[index].name,
            reciterId: reciters[index].id,
            serverUrl: reciters[index]
                .moshaf[0]
                .server, // Use the server from the desired moshaf
          ),
        ),
      ),
    );
  }
}
