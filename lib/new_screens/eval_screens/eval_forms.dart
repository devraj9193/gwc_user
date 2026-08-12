import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_customer_web/utils/navigation_helper.dart';
import 'package:gwc_customer_web/widgets/loading_indicator.dart';
import 'package:provider/provider.dart';

import '../../controllers/providers/eval_provider.dart';
import '../../utils/responsive_helper.dart';
import '../../widgets/app_bar_widgets/common_app_bar_widget.dart';
import '../../widgets/constants.dart';

import 'forms/eval_form1.dart';
import 'forms/eval_form2.dart';
import 'forms/eval_form3.dart';

/// ------------------------------------------------------
/// STEP MODEL
/// ------------------------------------------------------
class EvalModels {
  final int id;
  final String title;
  final IconData icon;
  bool isCompleted;
  bool isCurrent;

  EvalModels({
    required this.id,
    required this.title,
    required this.icon,
    this.isCompleted = false,
    this.isCurrent = false,
  });
}

/// ------------------------------------------------------
/// MAIN SCREEN
/// ------------------------------------------------------
class EvalForms extends StatefulWidget {
  const EvalForms({Key? key}) : super(key: key);

  @override
  State<EvalForms> createState() => _EvalFormsState();
}

class _EvalFormsState extends State<EvalForms> with TickerProviderStateMixin {
  int selectedDetails = 1;
  bool userSelectedStep = false;

  late AnimationController _pageAnimationController;

  final List<EvalModels> details = [
    EvalModels(
      id: 1,
      icon: Icons.health_and_safety_outlined,
      title: "Personal & Health",
    ),
    EvalModels(
      id: 2,
      icon: Icons.restaurant_menu_outlined,
      title: "Food & Lifestyle",
    ),
    EvalModels(
      id: 3,
      icon: Icons.insert_chart_outlined,
      title: "Reports",
    ),
  ];

  @override
  void initState() {
    super.initState();

    _pageAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();

    Future.microtask(() {
      context.read<EvalProvider>().fetchEvaluationData(context);
    });
  }

  @override
  void dispose() {
    _pageAnimationController.dispose();
    super.dispose();
  }

  /// ------------------------------------------------------
  /// STEP STATE
  /// ------------------------------------------------------
  void applyStepStatus(EvalProvider provider) {
    for (var e in details) {
      e.isCompleted = false;
      e.isCurrent = false;
    }

    if (provider.getEvalDetails == null) {
      details[0].isCurrent = true;

      if (!userSelectedStep) {
        selectedDetails = 1;
      }

      return;
    }

    if (provider.professionController.text.isEmpty) {
      details[0].isCurrent = true;

      if (!userSelectedStep) {
        selectedDetails = 1;
      }
    } else if (provider.bowelPatternSelected.isEmpty) {
      details[0].isCompleted = true;
      details[1].isCurrent = true;

      if (!userSelectedStep) {
        selectedDetails = 2;
      }
    } else if (provider.showMedicalReport.isEmpty) {
      details[0].isCompleted = true;
      details[1].isCompleted = true;
      details[2].isCurrent = true;

      if (!userSelectedStep) {
        selectedDetails = 3;
      }
    } else {
      for (var e in details) {
        e.isCompleted = true;
      }

      if (!userSelectedStep) {
        selectedDetails = 1;
      }
    }
  }

  /// ------------------------------------------------------
  /// STEP ITEM
  /// ------------------------------------------------------
  Widget buildTab(EvalModels model) {
    final bool isSelected = selectedDetails == model.id;

    late Color mainColor;

    if (isSelected) {
      mainColor = gsecondaryColor;
    } else if (model.isCurrent) {
      mainColor = Colors.orange;
    } else if (model.isCompleted) {
      mainColor = gPrimaryColor;
    } else {
      mainColor = gGreyColor;
    }

    return GestureDetector(
      onTap: () {
        setState(() {
          userSelectedStep = true;
          selectedDetails = model.id;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: EdgeInsets.only(right: 2.w),
        padding: EdgeInsets.symmetric(
          horizontal: 3.w,
          vertical: 1.2.h,
        ),
        decoration: BoxDecoration(
          color: isSelected ? mainColor : mainColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: mainColor.withOpacity(0.25),
          ),
          boxShadow: [
            if (isSelected)
              BoxShadow(
                color: mainColor.withOpacity(0.20),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              model.icon,
              size: 2.3.h,
              color: isSelected ? gWhiteColor : mainColor,
            ),
            SizedBox(width: 1.w),
            Text(
              model.title,
              style: TextStyle(
                fontSize: 10.sp,
                fontFamily: kFontMedium,
                color: isSelected ? gWhiteColor : gBlackColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// ------------------------------------------------------
  /// BUILD
  /// ------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return PopScope(
      canPop: false,
      child: DefaultTabController(
        length: details.length,
        initialIndex: selectedDetails - 1,
        child: Scaffold(
          backgroundColor: responsive.isDesktop ? gTapColor : gWhiteColor,
          appBar: CommonAppBarWidget(
            showBack: true,
            onBackTap: () {
              NavigationHelper.pop(context);
            },
            showLogo: true,
          ),
          body: SafeArea(
            child: Consumer<EvalProvider>(
              builder: (_, provider, __) {
                if (provider.isLoading(LoadingType.evalAnswers) &&
                    provider.getEvalDetails == null) {
                  return const Center(child: LoadingIndicator());
                }

                applyStepStatus(provider);

                return FadeTransition(
                  opacity: _pageAnimationController,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: responsive.isDesktop ? 18.w : 3.w,
                      vertical: 1.h,
                    ),
                    child: Column(
                      children: [
                        /// ------------------------------------------------
                        /// TOP TAB BAR
                        /// ------------------------------------------------
                        /// ------------------------------------------------
                        /// TOP STEP TABS
                        /// ------------------------------------------------
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(0.8.h),
                          decoration: BoxDecoration(
                            color: gWhiteColor,
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.04),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Row(
                            children: List.generate(
                              details.length,
                              (index) {
                                final model = details[index];

                                final bool isSelected =
                                    selectedDetails == model.id;

                                late Color mainColor;

                                if (isSelected) {
                                  mainColor = gsecondaryColor;
                                } else if (model.isCurrent) {
                                  mainColor = Colors.orange;
                                } else if (model.isCompleted) {
                                  mainColor = gPrimaryColor;
                                } else {
                                  mainColor = gGreyColor;
                                }

                                return Expanded(
                                  child: GestureDetector(
                                    onTap: () {
                                      /// Current tab clickable
                                      if (model.isCurrent || model.isCompleted) {
                                        setState(() {
                                          userSelectedStep = true;
                                          selectedDetails = model.id;
                                        });
                                      } else {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: const Text(
                                              "Please complete this tab first",
                                            ),
                                            behavior: SnackBarBehavior.floating,
                                            backgroundColor: Colors.red,
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                          ),
                                        );
                                      }
                                    },
                                    child: AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 220),
                                      curve: Curves.easeInOut,
                                      margin: EdgeInsets.symmetric(
                                          horizontal: 0.4.w),
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 1.w,
                                        vertical: 1.5.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? gsecondaryColor
                                            : Colors.transparent,
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: isSelected
                                              ? gsecondaryColor
                                              : mainColor.withOpacity(0.6),
                                        ),
                                        boxShadow: [
                                          if (isSelected)
                                            BoxShadow(
                                              color: gsecondaryColor
                                                  .withOpacity(0.18),
                                              blurRadius: 10,
                                              offset: const Offset(0, 4),
                                            ),
                                        ],
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          AnimatedSwitcher(
                                            duration: const Duration(
                                                milliseconds: 250),
                                            child: Icon(
                                              model.icon,
                                              key: ValueKey(
                                                model.isCompleted,
                                              ),
                                              size: 3.h,
                                              color: isSelected
                                                  ? gWhiteColor
                                                  : mainColor,
                                            ),
                                          ),
                                          SizedBox(width: 0.8.w),
                                          Flexible(
                                            child: Text(
                                              model.title,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: isSelected
                                                    ? fontSize12
                                                    : fontSize10,
                                                fontFamily: kFontMedium,
                                                color: isSelected
                                                    ? gWhiteColor
                                                    : mainColor,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),

                        /// ------------------------------------------------
                        /// FORMS SECTION
                        /// ------------------------------------------------
                        Expanded(
                          child: SizedBox(
                            width: double.infinity,
                            // padding: EdgeInsets.all(2.w),
                            // decoration: BoxDecoration(
                            //   color: gWhiteColor,
                            //   borderRadius: BorderRadius.circular(20),
                            //   boxShadow: [
                            //     BoxShadow(
                            //       color: Colors.black.withOpacity(0.05),
                            //       blurRadius: 14,
                            //       offset: const Offset(0, 5),
                            //     ),
                            //   ],
                            // ),
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 250),
                              switchInCurve: Curves.easeOut,
                              switchOutCurve: Curves.easeIn,
                              transitionBuilder: (child, animation) {
                                return FadeTransition(
                                  opacity: animation,
                                  child: child,
                                );
                              },
                              child: Container(
                                key: ValueKey(selectedDetails),
                                child: selectedDetails == 1
                                    ? EvalForm1(
                                        onSuccess: () {
                                          setState(() {
                                            selectedDetails = 2;
                                            userSelectedStep = true;
                                          });
                                        },
                                      )
                                    : selectedDetails == 2
                                        ? EvalForm2(
                                            onSuccess: () {
                                              setState(() {
                                                selectedDetails = 3;
                                                userSelectedStep = true;
                                              });
                                            },
                                          )
                                        : EvalForm3(
                                            onBackToHabits: () {
                                              setState(() {
                                                selectedDetails = 2;
                                                userSelectedStep = true;
                                              });
                                            },
                                          ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
