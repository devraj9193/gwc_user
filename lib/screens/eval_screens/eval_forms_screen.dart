import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_customer_web/utils/opacity_to_alpha.dart';
import 'package:provider/provider.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../../providers/evaluation_provider.dart';
import '../../widgets/constants.dart';
import '../../widgets/widgets.dart';
import 'forms/form1_page.dart';
import 'forms/form2_page.dart';
import 'forms/form3_page.dart';
import 'forms/form4_page.dart';
import 'forms/form5_page.dart';
import 'forms/form6_page.dart';

class EvalFormsScreen extends StatefulWidget {
  const EvalFormsScreen({Key? key}) : super(key: key);

  @override
  State<EvalFormsScreen> createState() => _EvalFormsScreenState();
}

class _EvalFormsScreenState extends State<EvalFormsScreen> {
  late PageController _pageController;
  int currentPage = 0;

  List<Widget> getPages() => [
        Form1Page(controller: _pageController),
        Form2Page(controller: _pageController),
        Form3Page(controller: _pageController),
        Form4Page(controller: _pageController),
        Form5Page(controller: _pageController),
        Form6Page(controller: _pageController),
      ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
    _fetchEvaluationDataAndInitialize();
  }

  Future<void> _fetchEvaluationDataAndInitialize() async {
    await context.read<EvaluationProvider>().fetchEvaluationData(context);
    final provider = context.read<EvaluationProvider>();
    final int initialPage = provider.getInitialFormPage();
    debugPrint("Page : $initialPage");

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _pageController.dispose();
      _pageController = PageController(initialPage: initialPage);
      setState(() {
        currentPage = initialPage;
      });
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage("assets/images/eval_bg.png"),
          fit: BoxFit.fitWidth,
          colorFilter: ColorFilter.mode(kPrimaryColor, BlendMode.lighten),
        ),
      ),
      child: SafeArea(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: showUI(context),
        ),
      ),
    );
  }

  Widget showUI(BuildContext context) {
    final pages = getPages();
    return Column(
      children: [
        SizedBox(height: 1.h),
        Padding(
          padding: EdgeInsets.only(left: 4.w, right: 4.w, top: 2.h),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              buildAppBar(() {
                Navigator.pop(context);
              }),
              SmoothPageIndicator(
                controller: _pageController, // Your PageController
                count: 6, // Number of pages
                effect: WormEffect(
                  dotHeight: 10,
                  dotWidth: 10,
                  activeDotColor: gWhiteColor,
                  dotColor: gWhiteColor.withAlpha(AlphaHelper.fromOpacity(0.5)),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 4.h),
        Expanded(
          child: Container(
            width: double.maxFinite,
            padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 2.h),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(blurRadius: 2, color: Colors.grey.withOpacity(0.5)),
              ],
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(30),
                topRight: Radius.circular(30),
              ),
            ),
            child: Consumer<EvaluationProvider>(
                builder: (context, provider, child) {
              return provider.isGetEval
                  ? buildCircularIndicator()
                  : PageView.builder(
                      controller: _pageController,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: pages.length,
                      itemBuilder: (context, index) => pages[index],
                    );
            }),
          ),
        ),
      ],
    );
  }
}
