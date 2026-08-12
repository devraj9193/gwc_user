import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../../../../widgets/constants.dart';

class SliderWidget extends StatefulWidget {
  final bool isWeb;

  const SliderWidget({
    Key? key,
    this.isWeb = false,
  }) : super(key: key);

  @override
  State<SliderWidget> createState() => _SliderWidgetState();
}

class _SliderWidgetState extends State<SliderWidget> {
  late PageController pageController;

  int currentIndex = 0;

  final List<String> sliderList = [
    "assets/images/cons1.jpg",
    "assets/images/cons2.jpg",
    "assets/images/cons3.jpg",
  ];

  @override
  void initState() {
    super.initState();

    pageController = PageController(initialPage: 1000, viewportFraction: .92);
  }

  @override
  void dispose() {
    pageController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.isWeb
        ? buildWebView()
        : Column(
            children: [
              SizedBox(height: 2.h),
              SizedBox(
                height: 35.h,
                child: PageView.builder(
                  controller: pageController,
                  onPageChanged: (index) {
                    setState(() {
                      currentIndex = index % sliderList.length;
                    });
                  },
                  itemBuilder: (_, index) {
                    final actualIndex = index % sliderList.length;

                    return buildCard(sliderList[actualIndex])
                        .animate()
                        .fade(duration: 500.ms)
                        .slideY(begin: .08, end: 0)
                        .scale(
                          begin: const Offset(.95, .95),
                        );
                  },
                ),
              ),
              SizedBox(height: 1.5.h),
              AnimatedSmoothIndicator(
                activeIndex: currentIndex,
                count: sliderList.length,
                effect: WormEffect(
                  dotHeight: 6,
                  dotWidth: 6,
                  spacing: 6,
                  radius: 10,
                  dotColor: gsecondaryColor.withOpacity(.2),
                  activeDotColor: gsecondaryColor,
                ),
              ),
            ],
          );
  }

  Widget buildCard(String asset) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
      padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: gWhiteColor,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.12),
            blurRadius: 8,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Hero(
        tag: asset,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Image.asset(
            asset,
            fit: BoxFit.fill,
            filterQuality: FilterQuality.high,
          ),
        ),
      ),
    );
  }

  Widget buildWebView() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const BouncingScrollPhysics(),
      itemCount: sliderList.length,
      itemBuilder: (_, index) {
        return buildCard(sliderList[index])
            .animate(
              delay: Duration(milliseconds: index * 15),
            )
            .fade()
            .slideX(begin: .08, end: 0);
      },
    );
  }
}
