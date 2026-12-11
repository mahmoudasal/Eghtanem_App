import 'package:eghtanem_app/widgets/back_button.dart';
import 'package:eghtanem_app/core/theme/app_colors.dart';
import 'package:eghtanem_app/core/constants/constant.dart';
import 'package:eghtanem_app/core/utilities/string_utils.dart';

import 'package:eghtanem_app/features/quran/data/models/surah_model.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SurahPage extends StatefulWidget {
  final Surah surah;

  const SurahPage({super.key, required this.surah});

  @override
  SurahPageState createState() => SurahPageState();
}

class SurahPageState extends State<SurahPage>
    with SingleTickerProviderStateMixin {
  bool _showPageStyle = true;
  List<List<_VerseSlice>> _screenPages = [];
  (double, double, TextScaler)? _paginatedFor;

  static const double _maxReadingWidth = 720;
  late PageController _pageController;
  int _currentPageIndex = 0;
  late AnimationController _animationController;
  bool _isDraggingSlider = false;
  double _sliderValue = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  /// Splits the surah into screen pages by measuring the real rendered text
  /// (same spans, width and system text scale as the page itself).
  ///
  /// Like a printed mushaf, every page is filled to the bottom: when the next
  /// verse does not fit whole, as many of its words as fit end this page and
  /// the rest continues on the next one. The verse marker appears only where
  /// the verse actually ends.
  void _paginate({
    required double maxWidth,
    required double maxHeight,
    required TextScaler textScaler,
    required TextStyle baseStyle,
  }) {
    final painter = TextPainter(
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.justify,
      textScaler: textScaler,
    );
    double heightOf(List<_VerseSlice> slices) {
      // Same inherited base style the rendered Text.rich merges in.
      painter.text =
          TextSpan(style: baseStyle, children: _buildPageTextSpans(slices));
      painter.layout(maxWidth: maxWidth);
      return painter.height;
    }

    // The first page also carries the Basmala header.
    var basmalaHeight = 0.0;
    if (widget.surah.showsBasmalaHeader) {
      painter.text = TextSpan(
          text: Constants.basmala, style: baseStyle.merge(_basmalaStyle));
      painter.layout(maxWidth: maxWidth);
      basmalaHeight = painter.height + _basmalaGap;
    }

    final pages = <List<_VerseSlice>>[];
    var current = <_VerseSlice>[];
    double pageLimit() => pages.isEmpty ? maxHeight - basmalaHeight : maxHeight;

    for (final verse in widget.surah.verses) {
      var words = verse.text.ar.split(' ');
      while (words.isNotEmpty) {
        final whole = _VerseSlice(verse, words.join(' '), isEnd: true);
        if (heightOf([...current, whole]) <= pageLimit()) {
          current.add(whole);
          break;
        }
        // Largest prefix of the verse that still fits on this page.
        var lo = 0, hi = words.length - 1;
        while (lo < hi) {
          final mid = (lo + hi + 1) ~/ 2;
          final part = _VerseSlice(verse, words.take(mid).join(' '));
          if (heightOf([...current, part]) <= pageLimit()) {
            lo = mid;
          } else {
            hi = mid - 1;
          }
        }
        if (lo >= _minWordsPerSlice) {
          current.add(_VerseSlice(verse, words.take(lo).join(' ')));
          words = words.skip(lo).toList();
        } else if (current.isEmpty) {
          // Not even a few words fit an empty page (extreme text size):
          // keep the verse whole; the page scrolls instead of clipping.
          current.add(whole);
          break;
        }
        pages.add(current);
        current = [];
      }
    }
    if (current.isNotEmpty) pages.add(current);
    painter.dispose();

    _screenPages = pages;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(70.h),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.primary1,
                AppColors.primary1.withValues(alpha: 0.9),
                AppColors.primary0.withValues(alpha: 0.3),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary0.withValues(alpha: 0.2),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: AppBar(
            scrolledUnderElevation: 0.0,
            toolbarHeight: 70.h,
            centerTitle: true,
            backgroundColor: Colors.transparent,
            elevation: 0,
            // Room for the 48dp back button plus the same 8dp margin the
            // view-toggle uses on the opposite side.
            leadingWidth: 48 + 16.w + 8,
            leading: Padding(
              padding: EdgeInsets.all(8.w),
              child: const CustomBackButton(),
            ),
            title: Column(
              children: [
                Text(
                  widget.surah.name.ar,
                  style: TextStyle(
                    fontSize: 32.sp,
                    fontFamily: 'hafs',
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    shadows: [
                      Shadow(
                        color: Colors.black.withValues(alpha: 0.3),
                        offset: const Offset(0, 1),
                        blurRadius: 3,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  '${widget.surah.verses.length} آيات',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: Colors.white.withValues(alpha: 0.8),
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
            actions: [
              Container(
                margin: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  color: AppColors.primary0.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: IconButton(
                  tooltip: _showPageStyle
                      ? 'عرض الآيات كقائمة'
                      : 'عرض كصفحات المصحف',
                  icon: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    transitionBuilder: (child, animation) {
                      return RotationTransition(
                        turns: animation,
                        child: FadeTransition(opacity: animation, child: child),
                      );
                    },
                    child: Icon(
                      _showPageStyle
                          ? Icons.view_list_rounded
                          : Icons.menu_book_rounded,
                      key: ValueKey(_showPageStyle),
                      color: Colors.white,
                      size: 24.sp,
                    ),
                  ),
                  onPressed: () {
                    setState(() {
                      _showPageStyle = !_showPageStyle;
                      _screenPages = []; // Reset pages when toggling
                      _animationController.reset();
                      _animationController.forward();
                    });
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      body: _buildContent(),
    );
  }

  Widget _buildContent() {
    return FadeTransition(
      opacity: _animationController,
      child: _showPageStyle ? _buildPageView() : _buildVerseList(),
    );
  }

  Widget _buildPageView() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final textScaler = MediaQuery.textScalerOf(context);
        // Text area = viewport minus the page padding (22w x 15h) and the
        // bottom slider (~80h).
        // On tablets keep a comfortable reading measure instead of
        // stretching lines across the whole screen.
        final pageWidth = math.min(constraints.maxWidth, _maxReadingWidth);
        final textWidth = pageWidth - 44.w;
        // Viewport minus the page's vertical padding (2 x 15h) and the
        // slider that floats over the bottom (10 offset + its touch area).
        final textHeight = constraints.maxHeight - 30.h - _sliderReserve;
        final layoutKey = (textWidth, textHeight, textScaler);
        if (_screenPages.isEmpty || layoutKey != _paginatedFor) {
          _paginate(
            maxWidth: textWidth,
            maxHeight: textHeight,
            textScaler: textScaler,
            baseStyle: DefaultTextStyle.of(context).style,
          );
          _paginatedFor = layoutKey;
          // Re-pagination can shrink the page count; keep the slider valid.
          _sliderValue = _sliderValue.clamp(
            0,
            (_screenPages.length - 1).clamp(0, double.infinity).toDouble(),
          );
        }

        return Stack(
          children: [
            // Decorative background
            Positioned.fill(
              child: CustomPaint(
                painter: IslamicPatternPainter(),
              ),
            ),
            // Main content
            PageView.builder(
              // No `reverse`: the app-wide RTL locale already orders pages like a mushaf.
              controller: _pageController,
              itemCount: _screenPages.length,
              onPageChanged: (index) {
                setState(() {
                  _currentPageIndex = index;
                  _sliderValue = index.toDouble();
                });
              },
              itemBuilder: (context, pageIndex) {
                final slices = _screenPages[pageIndex];
                return Container(
                  alignment: Alignment.topCenter,
                  padding: EdgeInsets.symmetric(
                    horizontal: 22.w + (constraints.maxWidth - pageWidth) / 2,
                    vertical: 15.h,
                  ),
                  child: Column(
                    children: [
                      Expanded(
                        // Pages are measured to fit, so this only scrolls
                        // when a single verse is taller than the screen
                        // (e.g. 2:282 at large text sizes).
                        child: SingleChildScrollView(
                          physics: const ClampingScrollPhysics(),
                          // Text.rich (unlike RichText) honours the system
                          // text size, matching _paginate's measurement.
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (pageIndex == 0 &&
                                  widget.surah.showsBasmalaHeader)
                                _buildBasmala(),
                              Text.rich(
                                TextSpan(
                                  children: _buildPageTextSpans(slices),
                                ),
                                textDirection: TextDirection.rtl,
                                textAlign: TextAlign.justify,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            // Interactive Slider with Popup
            if (_screenPages.length > 1)
              Positioned(
                bottom: 10,
                left: 0,
                right: 0,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Popup overlay when dragging
                    if (_isDraggingSlider)
                      Container(
                        margin: EdgeInsets.only(bottom: 8.h),
                        padding: EdgeInsets.symmetric(
                            horizontal: 24.w, vertical: 16.h),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceRaised,
                          borderRadius: BorderRadius.circular(16.r),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.3),
                              blurRadius: 15,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'صفحة ${convertToArabicNumeral(_getPageNumberForIndex(_sliderValue.round()))}',
                              style: TextStyle(
                                fontSize: 18.sp,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              widget.surah.name.ar,
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: Colors.white.withValues(alpha: 0.8),
                                fontFamily: 'hafs',
                              ),
                            ),
                          ],
                        ),
                      ),
                    // Slider
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Directionality(
                        textDirection: TextDirection.rtl,
                        child: SliderTheme(
                          data: SliderThemeData(
                            trackHeight: 4.h,
                            thumbShape: RoundSliderThumbShape(
                              enabledThumbRadius: 12.r,
                            ),
                            overlayShape: RoundSliderOverlayShape(
                              overlayRadius: 20.r,
                            ),
                            activeTrackColor: AppColors.primary0,
                            inactiveTrackColor:
                                Colors.grey.withValues(alpha: 0.3),
                            thumbColor: AppColors.primary0,
                            overlayColor:
                                AppColors.primary0.withValues(alpha: 0.3),
                          ),
                          child: Slider(
                            value: _sliderValue,
                            min: 0,
                            max: (_screenPages.length - 1).toDouble(),
                            onChanged: (value) {
                              setState(() {
                                _sliderValue = value;
                                _isDraggingSlider = true;
                              });
                            },
                            onChangeEnd: (value) {
                              setState(() {
                                _isDraggingSlider = false;
                                final pageIndex = value.round();
                                _currentPageIndex = pageIndex;
                                _pageController.animateToPage(
                                  pageIndex,
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                );
                              });
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  // Helper method to get the actual Quran page number for a given screen page index
  int _getPageNumberForIndex(int index) {
    if (index >= 0 && index < _screenPages.length) {
      final slices = _screenPages[index];
      if (slices.isNotEmpty) {
        return slices.first.verse.page;
      }
    }
    return 1;
  }

  bool get _hasBasmala => widget.surah.showsBasmalaHeader;

  /// A page never ends (or starts) with a lone stranded word.
  static const int _minWordsPerSlice = 2;

  /// Space the floating page slider covers at the bottom of the page.
  double get _sliderReserve => 10 + 2 * 20.r;

  double get _basmalaGap => 12.h;

  TextStyle get _basmalaStyle => TextStyle(
        fontSize: 24.sp,
        fontFamily: 'hafs',
        color: AppColors.textPrimary,
        height: 1.8,
      );

  Widget _buildBasmala() => Padding(
        padding: EdgeInsets.only(bottom: _basmalaGap),
        child: Text(
          Constants.basmala,
          textAlign: TextAlign.center,
          style: _basmalaStyle,
        ),
      );

  List<TextSpan> _buildPageTextSpans(List<_VerseSlice> slices) {
    List<TextSpan> spans = [];
    for (final slice in slices) {
      spans.addAll([
        TextSpan(
          text: '${slice.text} ',
          style: TextStyle(
            fontSize: 22.sp,
            fontFamily: 'hafs',
            fontWeight: FontWeight.w400,
            color: AppColors.textPrimary,
            height: 1.8,
            letterSpacing: 0.3,
          ),
        ),
        if (slice.isEnd)
          TextSpan(
            text: ' ﴿${convertToArabicNumeral(slice.verse.number)}﴾ ',
            style: TextStyle(
              fontSize: 16.sp,
              color: AppColors.goldOnPaper,
              fontWeight: FontWeight.w600,
            ),
          ),
      ]);
    }
    return spans;
  }

  Widget _buildVerseList() {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.paper,
      ),
      child: ListView.separated(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        itemCount: widget.surah.verses.length + (_hasBasmala ? 1 : 0),
        separatorBuilder: (context, index) => SizedBox(height: 16.h),
        itemBuilder: (context, index) {
          if (_hasBasmala) {
            if (index == 0) return _buildBasmala();
            index -= 1;
          }
          final verse = widget.surah.verses[index];
          return TweenAnimationBuilder<double>(
            // Stagger only the first screenful; later verses fade in at once.
            duration: Duration(milliseconds: 300 + (index.clamp(0, 6) * 50)),
            tween: Tween(begin: 0.0, end: 1.0),
            builder: (context, value, child) {
              return Opacity(
                opacity: value,
                child: Transform.translate(
                  offset: Offset(0, 20 * (1 - value)),
                  child: child,
                ),
              );
            },
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16.r),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary0.withValues(alpha: 0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
                border: Border.all(
                  color: AppColors.primary0.withValues(alpha: 0.05),
                  width: 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // Verse header with number
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerRight,
                        end: Alignment.centerLeft,
                        colors: [
                          AppColors.primary0.withValues(alpha: 0.1),
                          AppColors.primary0.withValues(alpha: 0.02),
                        ],
                      ),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(16.r),
                        topRight: Radius.circular(16.r),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Decorative element
                        Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 10.w, vertical: 4.h),
                          decoration: BoxDecoration(
                            color: AppColors.primary0.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Text(
                            'صفحة ${convertToArabicNumeral(verse.page)}',
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: AppColors.goldOnPaper,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        // Verse number with decorative design
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            Icon(
                              Icons.star,
                              size: 48.sp,
                              color: AppColors.primary0.withValues(alpha: 0.15),
                            ),
                            Container(
                              width: 36.w,
                              height: 36.w,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    AppColors.primary0.withValues(alpha: 0.9),
                                    AppColors.primary0.withValues(alpha: 0.7),
                                  ],
                                ),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary0
                                        .withValues(alpha: 0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                convertToArabicNumeral(verse.number),
                                style: TextStyle(
                                  fontSize: 18.sp,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Verse text
                  Directionality(
                    textDirection: TextDirection.rtl,
                    child: Padding(
                      padding: EdgeInsets.all(20.w),
                      child: Text(
                        verse.text.ar,
                        textAlign: TextAlign.justify,
                        style: TextStyle(
                          fontSize: 26.sp,
                          fontFamily: 'hafs',
                          color: AppColors.textPrimary,
                          height: 2.0,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  ),
                  // Bottom decorative line
                  Container(
                    height: 3.h,
                    margin: EdgeInsets.symmetric(horizontal: 20.w),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerRight,
                        end: Alignment.centerLeft,
                        colors: [
                          AppColors.primary0.withValues(alpha: 0.3),
                          AppColors.primary0.withValues(alpha: 0.0),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                  ),
                  SizedBox(height: 8.h),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// Custom painter for decorative Islamic pattern background
class IslamicPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primary0.withValues(alpha: 0.03)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    const spacing = 60.0;

    // Draw geometric pattern
    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        // Draw star pattern
        final path = Path();
        final center = Offset(x, y);
        final radius = 20.0;

        for (int i = 0; i < 8; i++) {
          final angle = (i * 45) * 3.14159 / 180;
          final point = Offset(
            center.dx + radius * cos(angle),
            center.dy + radius * sin(angle),
          );
          if (i == 0) {
            path.moveTo(point.dx, point.dy);
          } else {
            path.lineTo(point.dx, point.dy);
          }
        }
        path.close();
        canvas.drawPath(path, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Helper function for cosine
double cos(double radians) {
  return radians.isNaN ? 0 : (radians == 0 ? 1 : _cos(radians));
}

double _cos(double x) {
  // Simple cosine approximation
  x = x % (2 * 3.14159);
  if (x < 0) x = -x;
  if (x > 3.14159) x = 2 * 3.14159 - x;

  final x2 = x * x;
  return 1 - x2 / 2 + x2 * x2 / 24 - x2 * x2 * x2 / 720;
}

// Helper function for sine
double sin(double radians) {
  return cos(radians - 3.14159 / 2);
}

/// A verse, or the part of it that falls on one page.
class _VerseSlice {
  const _VerseSlice(this.verse, this.text, {this.isEnd = false});

  final Verse verse;
  final String text;

  /// Whether the verse ends on this page (only then is its marker drawn).
  final bool isEnd;
}
