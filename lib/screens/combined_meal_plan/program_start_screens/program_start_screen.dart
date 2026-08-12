import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_customer_web/utils/navigation_helper.dart';
import 'package:gwc_customer_web/utils/opacity_to_alpha.dart';
import 'package:gwc_customer_web/widgets/button_widget.dart';
import 'package:gwc_customer_web/widgets/constants.dart';

import '../../../utils/responsive_helper.dart';
import '../../../widgets/app_bar_widgets/common_app_bar_widget.dart';
import '../combined_meal_screen.dart';
import 'start_dialog.dart';
import 'video_card.dart';

enum ProgramPhaseType { preparatory, detox, healing, transition }

class ProgramStartScreen extends StatefulWidget {
  final String from;
  final String? videoLink;

  /// this is for meal plans
  final bool? isPrepCompleted;
  const ProgramStartScreen(
      {Key? key, required this.from, this.isPrepCompleted, this.videoLink})
      : super(key: key);

  @override
  State<ProgramStartScreen> createState() => _ProgramStartScreenState();
}

class _ProgramStartScreenState extends State<ProgramStartScreen> {
  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return Scaffold(
      backgroundColor: gBgColor,
      appBar: CommonAppBarWidget(
        showLogo: true,
        onBackTap: () => Navigator.pop(context),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
              horizontal: responsive.isDesktop ? 20.w : 2.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.from == ProgramPhaseType.preparatory.name ||
                  widget.from == ProgramPhaseType.transition.name) ...[
                IntroVideoCard(
                  thumbnail:
                      "https://images.unsplash.com/photo-1506126613408-eca07ce68773",
                  videoUrl: widget.videoLink ?? '',
                  title: "WATCH INTRO",
                  phaseName: widget.from == ProgramPhaseType.preparatory.name
                      ? "Preparation Guide"
                      : "Nourish Guide",
                ),
                if (widget.from == ProgramPhaseType.preparatory.name)
                  Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal: responsive.isDesktop ? 15.w : 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: ButtonWidget(
                            color: gBlackColor,
                            text: "View Program",
                            onPressed: () {
                              if (widget.from ==
                                  ProgramPhaseType.preparatory.name) {
                                gotoScreen(
                                  const CombinedPrepMealTransScreen(
                                      stage: 0, fromStartScreen: true),
                                );
                              } else if (widget.from ==
                                  ProgramPhaseType.detox.name) {
                                gotoScreen(
                                  const CombinedPrepMealTransScreen(
                                      stage: 1, fromStartScreen: true),
                                );
                              } else if (widget.from ==
                                  ProgramPhaseType.healing.name) {
                                gotoScreen(
                                  const CombinedPrepMealTransScreen(
                                      stage: 2, fromStartScreen: true),
                                );
                              } else if (widget.from ==
                                  ProgramPhaseType.transition.name) {
                                gotoScreen(
                                  const CombinedPrepMealTransScreen(
                                    stage: 3,
                                    fromStartScreen: true,
                                  ),
                                );
                              }
                            },
                            isLoading: false,
                          ),
                        ),
                        if (widget.from == ProgramPhaseType.preparatory.name)
                          SizedBox(width: 1.5.w),
                        Expanded(child: startButton()),
                      ],
                    ),
                  )
                else
                  Center(
                    child: startButton(),
                  ),
                SizedBox(height: 3.h),
              ] else
                SizedBox(height: 3.h),
              // responsive.isDesktop
              //     ? Row(
              //         crossAxisAlignment: CrossAxisAlignment.start,
              //         children: [
              //           Expanded(
              //             child: Column(
              //               crossAxisAlignment: CrossAxisAlignment.start,
              //               children: _buildLeft(responsive),
              //             ),
              //           ),
              //           SizedBox(width: 1.5.w),
              //           Expanded(
              //             child: Column(
              //               crossAxisAlignment: CrossAxisAlignment.start,
              //               children: _buildRight(),
              //             ),
              //           ),
              //         ],
              //       )
              //     :
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 2.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: _buildLeft(responsive),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildLeft(ResponsiveHelper responsive) {
    // 🔥 OLD TEXT LOGIC (IMPORTANT)
    String description = "";

    if (widget.from == ProgramPhaseType.preparatory.name) {
      description =
          "Our preparatory phase transforms gut health by adapting your diet to your unique gut type, achieving optimal acid and enzyme levels.\n\nSay goodbye to harmful addictions and habits like smoking and drinking, and hello to a new, healthier you. Before receiving our product kit, we encourage you to eat 6-7 meals a day and start breaking those bad habits that may be holding you back.";
    } else if (widget.from == ProgramPhaseType.detox.name) {
      description =
          "Our approach on healing the condition: To cleanse and heal your stomach, we employ integrated Calm, Move, and Nourish modules that are tailored to your gut type. \n\nEvery meal is scheduled based on the Metabolic nature of your gut and its relationship to your biological clock. This implies that each food item at each meal time has a distinct role in resetting your gut's functionality by adjusting to your biological clock. ";
    } else {
      description =
          "Congratulations on completing the Gut Wellness Program! It takes a lot of dedication and hard work to prioritize your health and make positive changes to your gut health. Now that you've worked hard to improve your gut health, it's time to transition back into your normal food habits.\n\n"
          "As you transition back to normal food habits, I want to remind you of the amazing benefits you will continue to experience. You have taken control of your gut health and are now able to enjoy a wider variety of foods without worrying about the discomfort and negative symptoms that once plagued you.\n\n"
          "A healthy gut can improve your mood, energy levels, and even help you sleep better at night.";
    }

    String quoteText =
        "So why wait? Start your journey towards detoxification and repair today with our program, and discover the power of optimal gut health. Your body will thank you! ";

    return [
      // TITLE
      Text(
        "— THE JOURNEY BEGINS",
        style: TextStyle(
          color: gsecondaryColor,
          letterSpacing: 2,
          fontSize: fontSize10,
          fontFamily: fontBook,
        ),
      ),

      SizedBox(height: 1.h),

      Row(
        children: [
          Text(
            "Transform Your",
            style: TextStyle(
              color: gBlackColor,
              fontSize: fontSize22,
              fontFamily: fontBold,
            ),
          ),
          SizedBox(width: 2.w),
          Text(
            "Gut Health Today.",
            style: TextStyle(
              color: gGreyColor,
              fontSize: fontSize22,
              fontFamily: fontBold,
            ),
          ),
        ],
      ),

      SizedBox(height: 1.5.h),

      // 🔥 DYNAMIC DESCRIPTION
      Text(
        description,
        style: TextStyle(
          color: gBlackColor,
          fontSize: fontSize13,
          fontFamily: fontBook,
        ),
      ),

      if (widget.from == ProgramPhaseType.preparatory.name) ...[
        SizedBox(height: 2.h),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: gsecondaryColor.withAlpha(AlphaHelper.fromOpacity(0.1)),
            border: const Border(
              left: BorderSide(color: gsecondaryColor, width: 4),
            ),
            borderRadius: const BorderRadius.only(
              topRight: Radius.circular(12),
              bottomRight: Radius.circular(12),
            ),
          ),
          child: Text(
            quoteText,
            style: TextStyle(
              color: gBlackColor,
              fontSize: fontSize12,
              fontFamily: fontMedium,
            ),
          ),
        ),
      ],
      SizedBox(height: 4.h),

      if (widget.from != ProgramPhaseType.preparatory.name &&
          widget.from != ProgramPhaseType.transition.name)
        Center(
          child: startButton(),
        ),

      SizedBox(height: 2.h),
    ];
  }

  gotoScreen(screenName) {
    NavigationHelper.push(context, screenName);
  }

  startButton() {
    return ButtonWidget(
      text: "Start Program",
      onPressed: () {
        showStartDialog(context);
      },
      isLoading: false,
    );
  }

  void showStartDialog(BuildContext context) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "Start",
      barrierColor: Colors.black.withOpacity(0.5),
      transitionDuration: const Duration(milliseconds: 400),
      pageBuilder: (context, animation, secondaryAnimation) {
        return const SizedBox();
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final scale = Curves.easeOutBack.transform(animation.value);

        return Transform.scale(
          scale: scale,
          child: Opacity(
            opacity: animation.value,
            child: StartDialogUI(from: widget.from),
          ),
        );
      },
    );
  }
}
