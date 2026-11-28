import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_customer_web/utils/navigation_helper.dart';
import 'package:gwc_customer_web/utils/responsive_helper.dart';
import 'package:gwc_customer_web/widgets/common_divider.dart';
import 'package:gwc_customer_web/widgets/loading_indicator.dart';
import 'package:gwc_customer_web/widgets/text_field_widgets/text_field_title.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;

import '../../controllers/providers/meal_plan_providers.dart';
import '../../model/combined_meal_model/meal_plan_tracker_modl/send_meal_plan_tracker_model.dart';
import '../../model/error_model.dart';
import '../../model/program_model/proceed_model/get_proceed_model.dart';
import '../../utils/app_config.dart';
import '../../utils/opacity_to_alpha.dart';
import '../../widgets/app_bar_widgets/common_app_bar_widget.dart';
import '../../widgets/constants.dart';
import '../../widgets/text_field_widgets/custom_date_text_field.dart';
import '../../widgets/widgets.dart';
import '../dashboard_screen.dart';
import '../evalution_form/check_box_settings.dart';
import 'combined_meal_screen.dart';
import 'meal_plan_portrait_video.dart';
import 'tracker_widgets/chief_question_page.dart';
import 'tracker_widgets/crop_image_widget.dart';
import 'tracker_widgets/option_selection_widget.dart';

class MealTrackerScreen extends StatefulWidget {
  final String? trackerVideoLink;

  /// this parameter is used to go back to dashboard
  /// if its true we r navigating back 2 times
  final bool isPreviousDaySheet;

  final SubmitMealPlanTrackerModel? proceedProgramDayModel;

  /// from is used for maintaining api url for meal and transition
  final String? phases;
  const MealTrackerScreen({
    Key? key,
    this.proceedProgramDayModel,
    this.trackerVideoLink,
    this.isPreviousDaySheet = false,
    this.phases,
  }) : super(key: key);

  @override
  State<MealTrackerScreen> createState() => _MealTrackerScreenState();
}

class _MealTrackerScreenState extends State<MealTrackerScreen>
    with WidgetsBindingObserver {
  final _pageController = PageController(initialPage: 0);

  late List<Widget> currentQuestionList;
  bool isPageLoaded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = Provider.of<MealPlanProvider>(
        context,
        listen: false,
      );

      try {
        await provider.getQAList();
        await provider.loadFormData();

        currentQuestionList = getQuestionList(
          ResponsiveHelper(context),
          widget.phases.toString(),
          provider,
        );

        if (!mounted) return;

        setState(() {
          isPageLoaded = true;
        });

        /// Restore last opened page AFTER PageView is built
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;

          if (_pageController.hasClients) {
            _pageController.jumpToPage(provider.currentIndex);
          }
        });
      } catch (e, s) {
        debugPrint("MealTracker Init Error");
        debugPrint(e.toString());
        debugPrint(s.toString());

        if (!mounted) return;

        AppConfig().showSnackbar(
          context,
          "Something went wrong. Please try again.",
          isError: true,
        );
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      Provider.of<MealPlanProvider>(context, listen: false).saveFormData();
    }
  }

  void goToNextPageIfValid(bool condition, String errorMessage) {
    if (!condition) {
      AppConfig().showSnackbar(context, errorMessage, isError: true);
    } else {
      Provider.of<MealPlanProvider>(context, listen: false).saveFormData();

      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.linear,
      );
    }
  }

  List<Widget> getQuestionList(
      ResponsiveHelper responsive, String phase, MealPlanProvider provider) {
    final showChief = provider.chiefQAList.isNotEmpty;
    final commonPages = [
      page1(responsive, provider),
      page2(responsive, provider),
      page3(responsive, provider, isPrep: phase == "1"),
      page4(responsive, provider),
    ];

    List<Widget> questionList = [];

    if (showChief && (phase == "1" || phase == "3" || phase == "4")) {
      questionList.add(ChiefQuestionPage(
        phases: phase,
        proceedProgramDayModel: widget.proceedProgramDayModel,
        controller: _pageController,
      ));
    }

    switch (phase) {
      case "1":
        questionList.addAll(commonPages);
        break;
      case "2":
        questionList.addAll([
          ...commonPages,
          page5(responsive, provider),
          page6(responsive, provider),
          page7(responsive, provider)
        ]);
        break;
      case "3":
        questionList.addAll([
          ...commonPages,
          page5(responsive, provider),
          page6(responsive, provider),
          page7(responsive, provider)
        ]);
        break;
      case "4":
        questionList.addAll([
          ...commonPages,
          page7(responsive, provider),
        ]);
        break;
    }

    questionList.add(finalPage(responsive, provider));
    return questionList;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    final mealProvider = Provider.of<MealPlanProvider>(context);

    if (!isPageLoaded) {
      return const Scaffold(body: Center(child: LoadingIndicator()));
    }

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: CommonAppBarWidget(
        showLogo: true,
        onBackTap: () => Navigator.pop(context),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const CommonDivider(verticalMargin: 0, opacity: 0.2),
            SizedBox(height: 2.h),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(
                    horizontal: responsive.isDesktop ? 15.w : 3.w),
                child: Column(
                  children: [
                    buildHeader(mealProvider, currentQuestionList.length),
                    buildExpandableVideoCard(),
                    SizedBox(height: 2.h),
                    Expanded(
                      child: Card(
                        color: gWhiteColor,
                        elevation: 3,
                        shadowColor:
                            gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.5)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(
                            color: gGreyColor
                                .withAlpha(AlphaHelper.fromOpacity(0.1)),
                            width: 1,
                          ),
                        ),
                        child: Column(
                          children: [
                            SizedBox(height: 2.h),
                            Expanded(
                              child: mealProvider.isLoading(MealLoading.getQA)
                                  ? Center(child: buildCircularIndicator())
                                  : PageView(
                                      controller: _pageController,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      onPageChanged: (page) async {
                                        mealProvider.setCurrentIndex(page);
                                        await mealProvider.saveFormData();
                                      },
                                      children: currentQuestionList,
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool showVideoCard = false;

  Widget buildHeader(MealPlanProvider provider, int totalPages) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// TITLE + ICON ROW
              Row(
                children: [
                  /// LEFT TEXT
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Daily Symptom Tracker",
                          style: TextStyle(
                            fontSize: fontSize18,
                            fontFamily: fontMedium,
                            color: gBlackColor,
                          ),
                        ),
                        SizedBox(height: 0.5.h),
                        Text(
                          "Page ${provider.currentIndex + 1} of $totalPages",
                          style: TextStyle(
                            fontSize: fontSize12,
                            color: gGreyColor,
                            fontFamily: fontBook,
                          ),
                        ),
                      ],
                    ),
                  ),

                  /// RIGHT ICON BUTTON
                  Card(
                    color: Colors.red.withOpacity(0.1),
                    elevation: 2,
                    shadowColor: Colors.black.withOpacity(0.15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                      side: BorderSide(
                        color: Colors.red.withOpacity(0.2),
                        width: 1,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Icon(
                        Icons.check_box_outlined,
                        color: Colors.red.shade600,
                        size: 2.5.h,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 0.8.h),
              Stack(
                children: [
                  Container(
                    height: 4,
                    decoration: BoxDecoration(
                      color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.1)),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  Container(
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: FractionallySizedBox(
                      widthFactor: (provider.currentIndex + 1) / totalPages,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                  // Container(
                  //   height: 4,
                  //   width: 100,
                  //   decoration: BoxDecoration(
                  //     color: gsecondaryColor,
                  //     borderRadius: BorderRadius.circular(10),
                  //   ),
                  // ),
                ],
              ),
            ],
          ),
        ),
        SizedBox(width: 1.w),
        InkWell(
          onTap: () {
            setState(() {
              showVideoCard = !showVideoCard;
            });
          },
          child: Card(
            color: gWhiteColor,
            elevation: 1,
            shadowColor: gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.8)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.1)),
                width: 1,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Icon(
                Icons.play_arrow_outlined,
                color: Colors.red,
                size: 3.h,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget buildExpandableVideoCard() {
    return AnimatedCrossFade(
      duration: const Duration(milliseconds: 300),
      crossFadeState:
          showVideoCard ? CrossFadeState.showFirst : CrossFadeState.showSecond,
      firstChild: GestureDetector(
        onTap: () {
          debugPrint("Tracker Video Link : ${widget.trackerVideoLink ?? ''}");
          NavigationHelper.push(
            context,
            MealPlanPortraitVideo(
              videoUrl: widget.trackerVideoLink ?? '',
              heading: 'Symptom Tracker',
              videoType: "tracker",
            ),
          );
        },
        child: Container(
          margin: const EdgeInsets.only(top: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.grey.shade200),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 10,
              )
            ],
          ),
          child: Row(
            children: [
              /// ICON
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xfffdecec),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.play_circle_fill,
                  color: Colors.red,
                  size: 20,
                ),
              ),

              const SizedBox(width: 12),

              /// TEXT
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Symptom Tracker Guide.mp4",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      "Watch this to understand tracking",
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),

              /// CLOSE ICON
              Image.asset(
                "assets/images/arrow_for_video.png",
                height: 35,
              ),
            ],
          ),
        ),
      ),
      secondChild: const SizedBox(),
    );
  }

  void goToPreviousPage() {
    if (_pageController.page != null && _pageController.page! > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.linear,
      );
    }
  }

  buildMainPage({
    Widget? child,
    String? btnTitle,
    VoidCallback? func,
    bool isSubmitLoading = false,
  }) {
    final bool isKeyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 2.h),
                child: child,
              ),
            ),
          ),
        ),
        if (!isKeyboardOpen)
          Container(
            padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 2.w),
            decoration: BoxDecoration(
              color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.06)),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                /// 🔙 PREV BUTTON
                // if (provider.currentIndex > 0)
                //   InkWell(
                //     onTap: goToPreviousPage,
                //     child: Row(
                //       children: [
                //         const Icon(Icons.arrow_back,
                //             size: 16, color: Colors.grey),
                //         SizedBox(width: 1.w),
                //         const Text(
                //           "Prev",
                //           style: TextStyle(
                //             color: Colors.grey,
                //             fontWeight: FontWeight.w500,
                //           ),
                //         ),
                //       ],
                //     ),
                //   )
                // else
                //   const SizedBox(),

                /// ➡ NEXT BUTTON

                IgnorePointer(
                  ignoring: isSubmitLoading,
                  child: GestureDetector(
                    onTap: isSubmitLoading ? null : func ?? () {},
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: EdgeInsets.symmetric(
                        horizontal: 2.w,
                        vertical: 1.5.h,
                      ),
                      decoration: BoxDecoration(
                        color: isSubmitLoading
                            ? Colors.red.withOpacity(0.6)
                            : Colors.red,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.red.withOpacity(0.4),
                            blurRadius: 5,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isSubmitLoading)
                            const LoadingIndicator()
                          else ...[
                            Text(
                              btnTitle ?? "Next",
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(width: 1.w),
                            Icon(
                              btnTitle == "Submit"
                                  ? Icons.check
                                  : Icons.arrow_forward,
                              color: Colors.white,
                              size: 16,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        // if (!isKeyboardOpen)
        //   Positioned(
        //     left: 0,
        //     right: 0,
        //     bottom: 0,
        //     child: Padding(
        //       padding: EdgeInsets.only(bottom: 2.h, left: 3.w, right: 3.w),
        //       child: Row(
        //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
        //         children: [
        //           /// 🔙 PREVIOUS BUTTON (hide on first page)
        //           if (provider.currentIndex > 0)
        //             ButtonWidget(
        //               onPressed: goToPreviousPage,
        //               text: "Prev",
        //               isLoading: false,
        //             )
        //           else
        //             const SizedBox(), // empty space
        //
        //           /// ➡ NEXT BUTTON
        //           ButtonWidget(
        //             onPressed: func ?? () {},
        //             text: btnTitle ?? '',
        //             isLoading: false,
        //           ),
        //         ],
        //       ),
        //     ),
        //   ),
      ],
    );
  }

  Widget buildOptions({
    required List<String> list,
    required String selected,
    required Function(String) onSelect,
    bool isSymptoms = false,
  }) {
    return Wrap(
      alignment: WrapAlignment.center,
      children: list.map((e) {
        final isSelected = selected == e;
        final isNo = e.toLowerCase().contains("no");

        final selectedColor = isSymptoms
            ? (isNo ? newDashboardGreenButtonColor : gsecondaryColor)
            : (isNo ? gsecondaryColor : newDashboardGreenButtonColor);

        return OptionSelectionWidget(
          title: e,
          isSelected: isSelected,
          func: () {
            onSelect(e);
            if (mounted) {
              setState(() {});
            }
          },
          buttonColor:
              isSelected ? selectedColor.withOpacity(0.7) : gWhiteColor,
        );
      }).toList(),
    );
  }

  Widget page1(ResponsiveHelper responsive, MealPlanProvider provider) {
    return buildMainPage(
      child: Column(
        children: [
          qusPage1(responsive, provider),
          qusPage2(responsive, provider),
        ],
      ),
      btnTitle: "Next",
      func: () {
        goToNextPageIfValid(
          provider.followYourMealPlan.isNotEmpty &&
              provider.yogaModules.isNotEmpty &&
              provider.sleep.isNotEmpty,
          provider.followYourMealPlan.isEmpty
              ? "Please Select Follow your Meal Plan"
              : provider.yogaModules.isEmpty
                  ? "Please Select your Yoga modules"
                  : "Please Select Sleep",
        );
      },
    );
  }

  Widget page2(ResponsiveHelper responsive, MealPlanProvider provider) {
    return buildMainPage(
      child: StatefulBuilder(builder: (_, setstate) {
        return LabelWidget(
          text: "Stool formation",
          isRequired: true,
          isAlignCenter: true,
          clr: gBlackColor,
          child: Padding(
            padding: EdgeInsets.only(top: 0.h, bottom: 3.h),
            child: Column(
              children: [
                Text(
                  "Note: Refer below given Bristol Stool chart",
                  textAlign: TextAlign.start,
                  style: TextStyle(
                    fontFamily: kFontBook,
                    color: gHintTextColor,
                    fontSize: fontSize11,
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 2.h),
                  child: Image(
                    image: const AssetImage("assets/images/stool_image.png"),
                    fit: BoxFit.fill,
                    height: 35.h,
                  ),
                ),
                Wrap(
                  spacing: 0.5.w,
                  runSpacing: 1.h,
                  alignment: WrapAlignment.center,
                  children: provider.stoolInfoList.map((e) {
                    final isSelected = provider.stoolInfo == e;

                    return OptionSelectionWidget(
                      title: e,
                      isSelected: isSelected,
                      func: () {
                        setstate(() {
                          provider.stoolInfo = e;
                        });
                        provider.saveFormData();
                      },
                      buttonColor: isSelected
                          ? ((e == "Watery, entirely liquid" ||
                                  e == "Did not have motions today")
                              ? gsecondaryColor.withOpacity(0.6)
                              : newDashboardGreenButtonColor.withOpacity(0.6))
                          : gWhiteColor,
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        );
      }),
      btnTitle: "Next",
      func: () {
        goToNextPageIfValid(
          provider.stoolInfo.isNotEmpty,
          "Please Select Stool formation",
        );
      },
    );
  }

  Widget page3(ResponsiveHelper responsive, MealPlanProvider provider,
      {bool isPrep = false}) {
    return buildMainPage(
      child: Column(
        children: [
          isPrep
              ? prepQusPage(responsive, provider)
              : qusPage4(responsive, provider),
          qusPage9(responsive, provider),
        ],
      ),
      btnTitle: "Next",
      func: () {
        // CASE 1: If chiefQAList is present → validate prepQusPage + qusPage9
        if (isPrep) {
          if (provider.symptomsStopping.isEmpty) {
            return goToNextPageIfValid(false, "Please Select Symptom Stopping");
          }
        }

        // CASE 2: If chiefQAList is empty → validate qusPage4 + qusPage9
        if (!isPrep) {
          if (provider.generalHealth.isEmpty) {
            return goToNextPageIfValid(
                false, "Please Select your General Health");
          }
          if (provider.compareToYesterday.isEmpty) {
            return goToNextPageIfValid(
                false, "Please Select Comparison with Yesterday");
          }
        }
        if (provider.additionalConcernsController.text.trim().isEmpty) {
          return goToNextPageIfValid(false, "Please enter Additional Concerns");
        }
        // COMMON: Validate qusPage9
        if (provider.selectedAnyMedicines.isEmpty) {
          return goToNextPageIfValid(
              false, "Please select if you had any medication");
        }
        if (provider.selectedAnyMedicines == "Yes" &&
            provider.anyMedicinesController.text.trim().isEmpty) {
          return goToNextPageIfValid(false, "Please enter medication details");
        }

        // If all valid
        goToNextPageIfValid(true, ""); // Will just move to next page
      },
    );
  }

  Widget page4(ResponsiveHelper responsive, MealPlanProvider provider) {
    return buildMainPage(
      child: StatefulBuilder(builder: (_, setState) {
        return Column(
          children: [
            buildLabelTextFields("PART 1: SYMPTOMS", fontSize: headingFont),
            SizedBox(height: 1.5.h),
            LabelWidget(
              text: "Dizziness",
              isRequired: true,
              isAlignCenter: true,
              clr: gBlackColor,
              child: Padding(
                padding: EdgeInsets.only(top: 1.h, bottom: 3.h),
                child: buildOptions(
                  list: provider.symptomsBelowList,
                  selected: provider.dizziness,
                  onSelect: (val) {
                    setState(() {
                      provider.dizziness = val;
                    });
                    provider.saveFormData();
                  },
                  isSymptoms: true,
                ),
              ),
            ),
            LabelWidget(
              text: "Vomiting",
              isRequired: true,
              isAlignCenter: true,
              clr: gBlackColor,
              child: Padding(
                padding: EdgeInsets.only(top: 1.h, bottom: 3.h),
                child: buildOptions(
                  list: provider.vomitingLooseMotionList,
                  selected: provider.vomiting,
                  onSelect: (val) {
                    setState(() {
                      provider.vomiting = val;
                    });
                    provider.saveFormData();
                  },
                  isSymptoms: true,
                ),
              ),
            ),
            LabelWidget(
              text: "Loose Motion",
              isRequired: true,
              isAlignCenter: true,
              clr: gBlackColor,
              child: Padding(
                padding: EdgeInsets.only(top: 1.h, bottom: 3.h),
                child: buildOptions(
                  list: provider.vomitingLooseMotionList,
                  selected: provider.looseMotion,
                  onSelect: (val) {
                    setState(() {
                      provider.looseMotion = val;
                    });
                    provider.saveFormData();
                  },
                  isSymptoms: true,
                ),
              ),
            ),
            LabelWidget(
              text: "Headache",
              isRequired: true,
              isAlignCenter: true,
              clr: gBlackColor,
              child: Padding(
                padding: EdgeInsets.only(top: 1.h, bottom: 3.h),
                child: buildOptions(
                  list: provider.symptomsBelowList,
                  selected: provider.headache,
                  onSelect: (val) {
                    setState(() {
                      provider.headache = val;
                    });
                    provider.saveFormData();
                  },
                  isSymptoms: true,
                ),
              ),
            ),
            LabelWidget(
              text: "Anxiety/Panic Attacks",
              isRequired: true,
              isAlignCenter: true,
              clr: gBlackColor,
              child: Padding(
                padding: EdgeInsets.only(top: 1.h, bottom: 3.h),
                child: buildOptions(
                  list: provider.symptomsBelowList,
                  selected: provider.anxiety,
                  onSelect: (val) {
                    setState(() {
                      provider.anxiety = val;
                    });
                    provider.saveFormData();
                  },
                  isSymptoms: true,
                ),
              ),
            ),
          ],
        );
      }),
      btnTitle: "Next",
      func: () {
        if (provider.dizziness.isEmpty) {
          return goToNextPageIfValid(false, "Please Select Dizziness");
        }
        if (provider.vomiting.isEmpty) {
          return goToNextPageIfValid(false, "Please Select Vomiting");
        }
        if (provider.looseMotion.isEmpty) {
          return goToNextPageIfValid(false, "Please Select Loose Motion");
        }
        if (provider.headache.isEmpty) {
          return goToNextPageIfValid(false, "Please Select Headache");
        }
        if (provider.anxiety.isEmpty) {
          return goToNextPageIfValid(
              false, "Please Select Anxiety/Panic attacks");
        }
        goToNextPageIfValid(true, "");
      },
    );
  }

  /// detox and healing questions
  Widget page5(ResponsiveHelper responsive, MealPlanProvider provider) {
    return buildMainPage(
      child: StatefulBuilder(builder: (_, setstate) {
        return LabelWidget(
          text: "PART 2: SYMPTOMS",
          isRequired: true,
          isAlignCenter: true,
          clr: gBlackColor,
          child: Padding(
            padding: EdgeInsets.only(top: 1.h, bottom: 3.h),
            child: Column(
              children: provider.symptomsPart2CheckBox
                  .map((e) => buildHealthCheckBox(e, "2", setstate, provider))
                  .toList(),
            ),
          ),
        );
      }),
      btnTitle: "Next",
      func: () {
        final isAnySelected = provider.symptomsPart2CheckBox
            .any((e) => provider.selectedSymptomsPart2.contains(e.title));
        goToNextPageIfValid(
          isAnySelected,
          "Please select at least one Part 2 symptom",
        );
      },
    );
  }

  /// detox and healing questions
  Widget page6(ResponsiveHelper responsive, MealPlanProvider provider) {
    return buildMainPage(
      child: StatefulBuilder(builder: (_, setstate) {
        return LabelWidget(
          text: "PART 3: SYMPTOMS",
          isRequired: true,
          isAlignCenter: true,
          clr: gBlackColor,
          child: Padding(
            padding: EdgeInsets.only(top: 1.h, bottom: 3.h),
            child: Column(
              children: provider.symptomsPart3CheckBox
                  .map((e) => buildHealthCheckBox(e, "3", setstate, provider))
                  .toList(),
            ),
          ),
        );
      }),
      btnTitle: "Next",
      func: () {
        final isAnySelected = provider.symptomsPart3CheckBox
            .any((e) => provider.selectedSymptomsPart3.contains(e.title));
        goToNextPageIfValid(
          isAnySelected,
          "Please select at least one Part 3 symptom",
        );
      },
    );
  }

  /// detox, healing and nourish questions
  Widget page7(ResponsiveHelper responsive, MealPlanProvider provider) {
    return buildMainPage(
      child: StatefulBuilder(builder: (_, setstate) {
        return LabelWidget(
          text: widget.phases == "2"
              ? "Detox Signs"
              : widget.phases == "3"
                  ? "Healing Signs"
                  : "Nourish Signs",
          isRequired: true,
          isAlignCenter: true,
          clr: gBlackColor,
          child: Padding(
            padding: EdgeInsets.only(top: 1.h, bottom: 3.h),
            child: Column(
              children: provider.nourishSignsCheckBox
                  .map((e) => buildHealthCheckBox(e, "1", setstate, provider))
                  .toList(),
            ),
          ),
        );
      }),
      btnTitle: "Next",
      func: () {
        final isAnySelected = provider.nourishSignsCheckBox
            .any((e) => provider.selectedNourishSigns.contains(e.title));
        goToNextPageIfValid(
          isAnySelected,
          "Please select at least one sign",
        );
      },
    );
  }

  Widget finalPage(ResponsiveHelper responsive, MealPlanProvider provider) {
    return Consumer<MealPlanProvider>(builder: (_, provider, __) {
      return buildMainPage(
        child: StatefulBuilder(builder: (_, setstate) {
          return LabelWidget(
            text: "Tongue Picture -",
            isRequired: true,
            isAlignCenter: true,
            clr: gBlackColor,
            child: Padding(
              padding: EdgeInsets.only(top: 1.h, bottom: 3.h),
              child: imagePath == null
                  ? GestureDetector(
                      onTap: () async {
                        // pickFromFile(setState, isMandatory: true);
                        showChooserSheet(setstate, isMandatory: true);
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(5),
                          border: Border.all(
                              color: gHintTextColor.withOpacity(0.3), width: 1),
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.file_upload_outlined,
                              color: gsecondaryColor,
                              size: 2.5.h,
                            ),
                            const SizedBox(
                              width: 4,
                            ),
                            Text(
                              'Upload Tongue Picture',
                              style: TextStyle(
                                fontSize: 10.dp,
                                color: gsecondaryColor,
                                fontFamily: "GothamMedium",
                              ),
                            )
                          ],
                        ),
                      ),
                    )
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.memory(
                        croppedImage!,
                        height: 250,
                        fit: BoxFit.contain,
                      ),
                    ),
              // ThumbnailView(
              //         context: context,
              //         imageUrl: imagePath,
              //         fileName: imagePath,
              //         height: 50.h,
              //         width: responsive.isDesktop ? 30.w : 50.w,
              //       ),
            ),
          );
        }),
        btnTitle: "Submit",
        isSubmitLoading: provider.isLoading(MealLoading.submitTracker),
        func: provider.isLoading(MealLoading.submitTracker)
            ? () {}
            : () {
                final m = buildDataMap(widget.phases.toString(), provider);
                print("Map: $m");

                proceed(buildSubmitModel(widget.phases.toString(), provider));
              },
      );
    });
  }

  /// page1 questions
  qusPage1(ResponsiveHelper responsive, MealPlanProvider provider) {
    return StatefulBuilder(builder: (_, setState) {
      return Column(
        children: [
          /// 🔹 Meal Plan
          LabelWidget(
            text: "Did you follow your Meal plan?",
            isRequired: true,
            isAlignCenter: true,
            clr: gBlackColor,
            child: Padding(
              padding: EdgeInsets.only(top: 1.h, bottom: 3.h),
              child: buildOptions(
                list: provider.mealPlanList,
                selected: provider.followYourMealPlan,
                onSelect: (val) {
                  setState(() {
                    provider.followYourMealPlan = val;
                  });
                  provider.saveFormData();
                },
              ),
            ),
          ),
          if (provider.followYourMealPlan == "No I missed")
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 3.w),
              child: LabelWidget(
                text:
                    "If you missed anything in the Meal plan, Please let us know what it is?",
                isRequired: true,
                isAlignCenter: true,
                clr: gBlackColor,
                child: Padding(
                  padding: EdgeInsets.only(
                      top: 1.h,
                      left: responsive.isDesktop ? 10.w : 3.w,
                      right: responsive.isDesktop ? 10.w : 3.w,
                      bottom: 3.h),
                  child: CustomTextField(
                    controller: provider.missedAnythingMealPlanController,
                    hintText: "Enter Answer",
                    onChanged: (_) {
                      provider.saveFormData();
                    },
                    borderType: TextFieldBorderType.full,
                    maxLength: 3,
                    validator: (val) =>
                        val!.isEmpty ? "Please Enter Meal Plan" : null,
                  ),
                ),
              ),
            ),

          /// 🔹 Yoga
          LabelWidget(
            text: "Did you follow your yoga modules (move, calm and DRT)",
            isRequired: true,
            isAlignCenter: true,
            clr: gBlackColor,
            child: Padding(
              padding: EdgeInsets.only(top: 1.h, bottom: 3.h),
              child: buildOptions(
                list: provider.yogaList,
                selected: provider.yogaModules,
                onSelect: (val) {
                  setState(() {
                    provider.yogaModules = val;
                  });
                  provider.saveFormData();
                },
              ),
            ),
          ),
          if (provider.yogaModules == "No")
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 3.w),
              child: LabelWidget(
                text:
                    "If you missed anything in the yoga plan, Please let us know what it is?",
                isRequired: true,
                isAlignCenter: true,
                clr: gBlackColor,
                child: Padding(
                  padding: EdgeInsets.only(
                      top: 1.h,
                      left: responsive.isDesktop ? 10.w : 3.w,
                      right: responsive.isDesktop ? 10.w : 3.w,
                      bottom: 3.h),
                  child: CustomTextField(
                    controller: provider.missedAnythingYogaPlanController,
                    onChanged: (_) {
                      provider.saveFormData();
                    },
                    hintText: "Enter Answer",
                    borderType: TextFieldBorderType.full,
                    maxLength: 3,
                    validator: (val) =>
                        val!.isEmpty ? "Please Enter Yoga Plan" : null,
                  ),
                ),
              ),
            ),
        ],
      );
    });
  }

  qusPage2(ResponsiveHelper responsive, MealPlanProvider provider) {
    return StatefulBuilder(builder: (_, setState) {
      return Column(
        children: [
          LabelWidget(
            text: "How was your sleep?",
            isRequired: true,
            isAlignCenter: true,
            clr: gBlackColor,
            child: Padding(
              padding: EdgeInsets.only(top: 1.h, bottom: 3.h),
              child: Wrap(
                spacing: 0.5.w,
                runSpacing: 1.h,
                alignment: WrapAlignment.center,
                children: provider.sleepList.map((e) {
                  final isSelected = provider.sleep == e;

                  return OptionSelectionWidget(
                    title: e,
                    isSelected: isSelected,
                    func: () {
                      setState(() {
                        provider.sleep = e;
                      });
                      provider.saveFormData();
                    },
                    buttonColor: isSelected
                        ? (e == "Sound sleep / uninterrupted sleep"
                            ? newDashboardGreenButtonColor.withOpacity(0.6)
                            : gsecondaryColor.withOpacity(0.6))
                        : gWhiteColor,
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      );
    });
  }

  /// page2 questions
  qusPage4(ResponsiveHelper responsive, MealPlanProvider provider) {
    return StatefulBuilder(builder: (_, setstate) {
      return Column(
        children: [
          LabelWidget(
            text: "How is your general health today?",
            isRequired: true,
            isAlignCenter: true,
            clr: gBlackColor,
            child: Padding(
              padding: EdgeInsets.only(top: 1.h, bottom: 3.h),
              child: Wrap(
                spacing: 0.5.w,
                runSpacing: 1.h,
                alignment: WrapAlignment.center,
                children: provider.generalHealthList.map((e) {
                  final isSelected = provider.generalHealth == e;

                  return OptionSelectionWidget(
                    title: e,
                    isSelected: isSelected,
                    func: () {
                      setstate(() {
                        provider.generalHealth = e;
                      });
                      provider.saveFormData();
                    },
                    buttonColor: isSelected
                        ? ((e == "Fair" || e == "Poor")
                            ? gsecondaryColor.withOpacity(0.6)
                            : newDashboardGreenButtonColor.withOpacity(0.6))
                        : gWhiteColor,
                  );
                }).toList(),
              ),
            ),
          ),
          LabelWidget(
            text: "How Does this compare to yesterday",
            isRequired: true,
            isAlignCenter: true,
            clr: gBlackColor,
            child: Padding(
              padding: EdgeInsets.only(top: 1.h, bottom: 3.h),
              child: Wrap(
                spacing: 0.5.w,
                runSpacing: 1.h,
                alignment: WrapAlignment.center,
                children: provider.compareToYesterdayList.map((e) {
                  final isSelected = provider.compareToYesterday == e;

                  return OptionSelectionWidget(
                    title: e,
                    isSelected: isSelected,
                    func: () {
                      setstate(() {
                        provider.compareToYesterday = e;
                      });
                      provider.saveFormData();
                    },
                    buttonColor: isSelected
                        ? ((e == "Worse" || e == "Much Worse")
                            ? gsecondaryColor.withOpacity(0.6)
                            : newDashboardGreenButtonColor.withOpacity(0.6))
                        : gWhiteColor,
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      );
    });
  }

  qusPage9(ResponsiveHelper responsive, MealPlanProvider provider) {
    return StatefulBuilder(builder: (_, setstate) {
      return Column(
        children: [
          LabelWidget(
            text:
                "Please do let us know if there are any additional concerns you may have besides the symptoms previously mentioned.",
            isRequired: true,
            isAlignCenter: true,
            clr: gBlackColor,
            child: Padding(
              padding: EdgeInsets.only(
                  top: 1.h,
                  left: responsive.isDesktop ? 10.w : 3.w,
                  right: responsive.isDesktop ? 10.w : 3.w,
                  bottom: 3.h),
              child: CustomTextField(
                controller: provider.additionalConcernsController,
                hintText: "Enter Answer",
                borderType: TextFieldBorderType.full,
                onChanged: (_) {
                  provider.saveFormData();
                },
                maxLength: 3,
                validator: (val) => val!.isEmpty
                    ? "Please Enter any additional concerns"
                    : null,
              ),
            ),
          ),
          LabelWidget(
            text:
                "Have you had a medical exam or taken any medications during the program?",
            isRequired: true,
            isAlignCenter: true,
            clr: gBlackColor,
            child: Padding(
              padding: EdgeInsets.only(top: 1.h, bottom: 3.h),
              child: buildOptions(
                list: provider.yogaList,
                selected: provider.selectedAnyMedicines,
                onSelect: (val) {
                  setstate(() {
                    provider.selectedAnyMedicines = val;
                  });
                  provider.saveFormData();
                },
              ),
            ),
          ),
          if (provider.selectedAnyMedicines == "Yes")
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 3.w),
              child: LabelWidget(
                text:
                    "If you had a medical exam or taken any medications during the program, Please let us know what it is?",
                isRequired: true,
                isAlignCenter: true,
                clr: gBlackColor,
                child: Padding(
                  padding: EdgeInsets.only(
                      top: 1.h,
                      left: responsive.isDesktop ? 10.w : 3.w,
                      right: responsive.isDesktop ? 10.w : 3.w,
                      bottom: 3.h),
                  child: CustomTextField(
                    controller: provider.anyMedicinesController,
                    onChanged: (_) {
                      provider.saveFormData();
                    },
                    hintText: "Enter Answer",
                    borderType: TextFieldBorderType.full,
                    maxLength: 3,
                    validator: (val) =>
                        val!.isEmpty ? "Please Enter any medications" : null,
                  ),
                ),
              ),
            ),
        ],
      );
    });
  }

  prepQusPage(ResponsiveHelper responsive, MealPlanProvider provider) {
    return StatefulBuilder(builder: (_, setstate) {
      return Column(
        children: [
          LabelWidget(
            text:
                "Did you have any symptoms because of stopping tea/coffee/smoke/alcohol.",
            isRequired: true,
            isAlignCenter: true,
            clr: gBlackColor,
            child: Padding(
              padding: EdgeInsets.only(top: 1.h, bottom: 3.h),
              child: buildOptions(
                list: provider.yogaList,
                selected: provider.symptomsStopping,
                onSelect: (val) {
                  setstate(() {
                    provider.symptomsStopping = val;
                  });
                  provider.saveFormData();
                },
              ),
            ),
          ),
        ],
      );
    });
  }

  ///

  ///final page
  showChooserSheet(Function setstate, {bool isMandatory = false}) {
    return showModalBottomSheet(
        backgroundColor: Colors.transparent,
        context: context,
        enableDrag: false,
        builder: (ctx) {
          return Wrap(
            children: [
              Container(
                padding: EdgeInsets.symmetric(vertical: 2.h),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                      topRight: Radius.circular(20),
                      topLeft: Radius.circular(20)),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 2, vertical: 4),
                      child: const Text('Choose File Source'),
                      decoration: const BoxDecoration(
                          border: Border(
                        bottom: BorderSide(
                          color: gHintTextColor,
                          width: 3.0,
                        ),
                      )),
                    ),
                    SizedBox(height: 2.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        TextButton(
                          onPressed: () async {
                            await _pickImage(ImageSource.camera, setstate);

                            if (ctx.mounted) {
                              Navigator.of(ctx).pop();
                            }
                          },
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.camera_alt_outlined, color: gMainColor),
                              Text('Camera'),
                            ],
                          ),
                        ),
                        Container(
                          width: 5,
                          height: 10,
                          decoration: const BoxDecoration(
                              border: Border(
                                right: BorderSide(
                                  color: gHintTextColor,
                                  width: 1,
                                ),
                              )),
                        ),
                        TextButton(
                          onPressed: () async {
                            await _pickImage(ImageSource.gallery, setstate);

                            if (ctx.mounted) {
                              Navigator.of(ctx).pop();
                            }
                          },
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.insert_drive_file, color: gMainColor),
                              Text('File'),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 3.h),
                  ],
                ),
              )
            ],
          );
        });
  }

  Uint8List? croppedImage;
  String? imagePath;
  final ImagePicker _picker = ImagePicker();

  // Pick an image from the gallery
  Future<void> _pickImage(
      ImageSource source,
      Function setstate,
      ) async {
    try {
      debugPrint("IMAGE PICKER STARTED: $source");

      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1600,
        maxHeight: 1600,
      );

      if (pickedFile == null) {
        debugPrint("USER CANCELLED IMAGE PICKER");
        return;
      }

      debugPrint("PICKED IMAGE: ${pickedFile.name}");
      debugPrint("IMAGE PATH: ${pickedFile.path}");

      await _cropImage(pickedFile, setstate);
    } catch (e, s) {
      debugPrint("IMAGE PICKER ERROR: $e");
      debugPrint("$s");

      if (mounted) {
        AppConfig().showSnackbar(
          context,
          "Unable to select image. Please try again.",
          isError: true,
        );
      }
    }
  }

  Future<void> _cropImage(XFile imageFile, Function setstate) async {
    try {
      final CroppedFile? croppedFile = await ImageCropper().cropImage(
        sourcePath: imageFile.path,
        aspectRatio: const CropAspectRatio(ratioX: 40, ratioY: 40),
        uiSettings: [
          WebUiSettings(
            context: context,
            customDialogBuilder: (cropper, initCropper, crop, rotate, scale) {
              return CropperDialog(
                  cropper: cropper,
                  initCropper: initCropper,
                  crop: crop,
                  rotate: rotate,
                  scale: scale);
            },
          ),
        ],
      );

      if (croppedFile == null) return;

      final Uint8List imageBytes = await croppedFile.readAsBytes();

      // ✅ Maximum 2 MB
      const int maxSize = 2 * 1024 * 1024;

      if (imageBytes.lengthInBytes > maxSize) {
        if (mounted) {
          AppConfig().showSnackbar(
              context, "Image size should be less than 2 MB.",
              isError: true);
        }

        setstate(() {
          croppedImage = null;
          imagePath = null;
        });

        return;
      }

      setstate(() {
        croppedImage = imageBytes;
        imagePath = croppedFile.path;
      });

      debugPrint(
        "Image Size: ${(imageBytes.lengthInBytes / 1024 / 1024).toStringAsFixed(2)} MB",
      );
    } catch (e, s) {
      debugPrint("Crop Error: $e");
      debugPrint("$s");
    }
  }

  // Future<void> _cropImage(XFile imageFile, Function setstate) async {
  //   final CroppedFile? croppedFile = await ImageCropper().cropImage(
  //     sourcePath: imageFile.path,
  //     aspectRatio:
  //         const CropAspectRatio(ratioX: 40, ratioY: 40), // Custom aspect ratio
  //     uiSettings: [
  //       WebUiSettings(
  //         context: context,
  //         customDialogBuilder: (cropper, initCropper, crop, rotate, scale) {
  //           return CropperDialog(
  //             cropper: cropper,
  //             initCropper: initCropper,
  //             crop: crop,
  //             rotate: rotate,
  //             scale: scale,
  //           );
  //         },
  //       )
  //     ],
  //   );
  //
  //   print("Image : $croppedFile");
  //   print("Image : $kIsWeb");
  //
  //   if (croppedFile != null) {
  //     // Read the cropped image as bytes
  //     final Uint8List croppedImageBytes =
  //         await getUint8ListFromUrl(croppedFile.path);
  //
  //     print("Compressed Image Size: ${croppedImageBytes.lengthInBytes} bytes");
  //
  //     // Compress the cropped image
  //     // final compressedImage = await compressImageToBelow1MB(croppedImageBytes);
  //
  //     setstate(() {
  //       croppedImage = croppedImageBytes;
  //       imagePath = croppedFile.path;
  //     });
  //     //
  //     print("Compressed Image Size: ${croppedImage?.lengthInBytes} bytes");
  //   }
  // }

  Future<Uint8List> getUint8ListFromUrl(String url) async {
    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        // Return the bytes from the response body
        return response.bodyBytes;
      } else {
        throw Exception('Failed to load image');
      }
    } catch (e) {
      throw Exception('Error fetching image: $e');
    }
  }

  /// checkbox
  Widget buildHealthCheckBox(
    CheckBoxSettings healthCheckBox,
    String from,
    Function setstate,
    MealPlanProvider provider,
  ) {
    return CheckboxListTile(
      visualDensity: const VisualDensity(vertical: -3),
      contentPadding: const EdgeInsets.symmetric(horizontal: 5),
      controlAffinity: ListTileControlAffinity.leading,
      title: Transform.translate(
        offset: const Offset(-10, 0),
        child: Text(
          healthCheckBox.title.toString(),
          style: buildTextStyle(
            color: healthCheckBox.value == true ? gBlackColor : gHintTextColor,
            fontFamily: healthCheckBox.value == true ? kFontMedium : kFontBook,
          ),
        ),
      ),
      dense: true,
      activeColor: gsecondaryColor,
      value: healthCheckBox.value,
      onChanged: (v) {
        if (from == '1') {
          // Nourish Signs
          final lastTitle = provider.nourishSignsCheckBox.last.title;
          if (healthCheckBox.title == lastTitle) {
            setstate(() {
              provider.clearNourishSigns();
              if (v == true) {
                provider.addNourishSign(healthCheckBox.title!);
                healthCheckBox.value = v;
              }
            });
            provider.saveFormData();
          } else {
            if (provider.selectedNourishSigns.contains(lastTitle)) {
              setstate(() {
                provider.removeNourishSign(lastTitle ?? '');
                provider.nourishSignsCheckBox.last.value = false;
              });
            }
            setstate(() {
              if (v == true) {
                provider.addNourishSign(healthCheckBox.title!);
              } else {
                provider.removeNourishSign(healthCheckBox.title!);
              }
              healthCheckBox.value = v;

              provider.saveFormData();
            });
          }
        } else if (from == '2') {
          // Symptoms Part 2
          final lastTitle = provider.symptomsPart2CheckBox.last.title;
          if (healthCheckBox.title == lastTitle) {
            setstate(() {
              provider.clearSymptomsPart2();
              if (v == true) {
                provider.addSymptomsPart2(healthCheckBox.title!);
                healthCheckBox.value = v;
              }
            });
            provider.saveFormData();
          } else {
            if (provider.selectedSymptomsPart2.contains(lastTitle)) {
              setstate(() {
                provider.removeSymptomsPart2(lastTitle ?? '');
                provider.symptomsPart2CheckBox.last.value = false;
              });
            }
            setstate(() {
              if (v == true) {
                provider.addSymptomsPart2(healthCheckBox.title!);
              } else {
                provider.removeSymptomsPart2(healthCheckBox.title!);
              }
              healthCheckBox.value = v;

              provider.saveFormData();
            });
          }
        } else if (from == '3') {
          // Symptoms Part 3
          final lastTitle = provider.symptomsPart3CheckBox.last.title;
          if (healthCheckBox.title == lastTitle) {
            setstate(() {
              provider.clearSymptomsPart3();
              if (v == true) {
                provider.addSymptomsPart3(healthCheckBox.title!);
                healthCheckBox.value = v;
              }
            });
            provider.saveFormData();
          } else {
            if (provider.selectedSymptomsPart3.contains(lastTitle)) {
              setstate(() {
                provider.removeSymptomsPart3(lastTitle ?? '');
                provider.symptomsPart3CheckBox.last.value = false;
              });
            }
            setstate(() {
              if (v == true) {
                provider.addSymptomsPart3(healthCheckBox.title!);
              } else {
                provider.removeSymptomsPart3(healthCheckBox.title!);
              }
              healthCheckBox.value = v;

              provider.saveFormData();
            });
          }
        }
      },
    );
  }

  buildTextFormField(TextEditingController controller, String validText,
      {bool isNum = false}) {
    return Container(
      height: 10.h,
      width: MediaQuery.of(context).size.shortestSide > 600
          ? 50.w
          : double.maxFinite,
      padding: EdgeInsets.symmetric(horizontal: 3.w),
      margin: EdgeInsets.only(left: 0.w, right: 0.w, top: 2.h, bottom: 3.h),
      decoration: BoxDecoration(
        color: gBackgroundColor,
        borderRadius: BorderRadius.circular(10),
        // border: Border.all(color: Colors.grey.withOpacity(0.3), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.5),
            blurRadius: 3,
            offset: const Offset(2, 3),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        cursorColor: gsecondaryColor,
        maxLength: isNum ? 2 : null,
        validator: (value) {
          if (value!.isEmpty) {
            return validText;
          } else {
            return null;
          }
        },
        decoration: InputDecoration(
          hintText: "Your Answer",
          border: InputBorder.none,
          hintStyle: TextStyle(
            fontFamily: kFontBook,
            color: gGreyColor,
            fontSize: 12.dp,
          ),
          counterText: "",
        ),
        textInputAction: TextInputAction.next,
        textAlign: TextAlign.start,
        inputFormatters:
            isNum ? [FilteringTextInputFormatter.digitsOnly] : null,
        keyboardType: isNum ? TextInputType.number : TextInputType.name,
      ),
    );
  }

  Widget buildSymptomBlock({
    required MealPlanProvider provider,
    required String label,
    required List<String> options,
    required String selectedValue,
    required void Function(String) onSelected,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buildLabelTextField(label, fontSize: questionFont),
        Padding(
          padding: EdgeInsets.only(top: 1.h, bottom: 3.h),
          child: Wrap(
            alignment: WrapAlignment.center,
            children: options.map((e) {
              final isSelected = selectedValue == e;
              final isNone = e == "None";

              return OptionSelectionWidget(
                func: () => onSelected(e),
                title: e,
                isSelected: isSelected,
                buttonWidth:
                    MediaQuery.of(context).size.shortestSide < 600 ? 20.w : 8.w,
                buttonColor: isSelected
                    ? (isNone
                        ? newDashboardGreenButtonColor.withOpacity(0.6)
                        : gsecondaryColor.withOpacity(0.6))
                    : gWhiteColor,
                borderColor: isSelected
                    ? Colors.transparent
                    : newDashboardGreenButtonColor,
                textColor: isSelected ? gWhiteColor : gBlackColor,
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  ///submit func
  Map<String, String> buildDataMap(String phase, MealPlanProvider provider) {
    final common = {
      "any_medications": provider.selectedAnyMedicines,
      "medication_used": provider.anyMedicinesController.text,
      "follow_meal_plan": provider.followYourMealPlan,
      "anything_missed_in_meal_plan":
          provider.missedAnythingMealPlanController.text,
      "follow_yoga_modules": provider.yogaModules,
      "missed_anything_in_yoga_plan":
          provider.missedAnythingYogaPlanController.text,
      "sleep": provider.sleep,
      "stool_formation": provider.stoolInfo,
      "dazziness_symptoms": provider.dizziness,
      "vomiting_symptoms": provider.vomiting,
      "loose_motion_symptoms": provider.looseMotion,
      "no_evacuation_symptoms": provider.noEvacuation,
      "extreme_headache_symptoms": provider.headache,
      "anxiety_symptoms": provider.anxiety,
      "previous_symptoms": provider.additionalConcernsController.text,
    };

    if (phase == "1") {
      common["any_symptoms"] = provider.symptomsStopping;
    } else if (phase == "4") {
      common["general_health"] = provider.generalHealth;
      common["compare_yesterday"] = provider.compareToYesterday;
      common["nourish_signs[]"] = provider.selectedNourishSigns.join(",");
    } else {
      common["general_health"] = provider.generalHealth;
      common["compare_yesterday"] = provider.compareToYesterday;
      common["part2_symptoms[]"] = provider.selectedSymptomsPart2.join(",");
      common["part3_symptoms[]"] = provider.selectedSymptomsPart3.join(",");
      common["healing_signs[]"] = provider.selectedNourishSigns.join(",");
    }

    return common;
  }

  SubmitMealPlanTrackerModel buildSubmitModel(
      String phase, MealPlanProvider provider) {
    final base = SubmitMealPlanTrackerModel(
      day: kDebugMode ? "1" : widget.proceedProgramDayModel!.day,
      phase: phase,
      anyMedications: provider.selectedAnyMedicines,
      medicationUsed: provider.anyMedicinesController.text,
      followMealPlan: provider.followYourMealPlan,
      anythingMissedInMealPlan: provider.missedAnythingMealPlanController.text,
      followYogaModules: provider.yogaModules,
      missedAnythingInYogaPlan: provider.missedAnythingYogaPlanController.text,
      sleep: provider.sleep,
      stoolFormation: provider.stoolInfo,
      dazzinessSymptoms: provider.dizziness,
      vomitingSymptoms: provider.vomiting,
      looseMotionSymptoms: provider.looseMotion,
      noEvacuationSymptoms: provider.noEvacuation,
      extremeHeadacheSymptoms: provider.headache,
      anxietySymptoms: provider.anxiety,
      previousSymptoms: provider.additionalConcernsController.text,
    );

    if (phase == "1") {
      base.anySymptoms = provider.symptomsStopping;
    } else if (phase == "4") {
      base.generalHealth = provider.generalHealth;
      base.compareToYesterday = provider.compareToYesterday;
      base.nourishSigns = provider.selectedNourishSigns.join(",");
    } else {
      base.generalHealth = provider.generalHealth;
      base.compareToYesterday = provider.compareToYesterday;
      base.part2Symptoms = provider.selectedSymptomsPart2.join(",");
      base.part3Symptoms = provider.selectedSymptomsPart3.join(",");
      base.healingSigns = provider.selectedNourishSigns.join(",");
      // base.comment = widget.proceedProgramDayModel!.comment;
      // base.patientMealTracking =
      //     widget.proceedProgramDayModel!.patientMealTracking;
    }

    return base;
  }

  Future<void> proceed(SubmitMealPlanTrackerModel model) async {
    final provider = Provider.of<MealPlanProvider>(context, listen: false);

    if (croppedImage == null) {
      AppConfig().showSnackbar(context, "Please choose image", isError: true);
      return;
    }

    try {
      final result =
          await provider.submitMealPlanTrackerApi(model, croppedImage!);

      if (!mounted) return;

      if (result is GetProceedModel) {
        final nextScreen = {
          "1": const DashboardScreen(index: 0),
          "2": const CombinedPrepMealTransScreen(stage: 1),
          "3": const CombinedPrepMealTransScreen(stage: 2),
          "4": const CombinedPrepMealTransScreen(stage: 3),
        }[widget.phases]!;

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => nextScreen),
          (_) => false,
        );
      } else {
        final error = result as ErrorModel;

        AppConfig().showSnackbar(
          context,
          error.message ?? "Something went wrong",
          isError: true,
        );
      }
    } catch (e, s) {
      debugPrint("Submit Error");
      debugPrint(e.toString());
      debugPrint(s.toString());

      if (!mounted) return;

      AppConfig().showSnackbar(
        context,
        "Unexpected error. Please try again.",
        isError: true,
      );
    }
  }
}
